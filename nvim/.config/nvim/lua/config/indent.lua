-- Tree-sitter indentexpr with a bracket-aware fallback.
--
-- While you type, the buffer is often syntactically incomplete. E.g. after
-- autopairs splits `return (|)` on <CR> the tree contains an ERROR node, and
-- nvim-treesitter's queries mark ERROR as `@indent.auto` ("copy the previous
-- line"). The new line then isn't indented, and everything typed below it is
-- off by one level. This wrapper keeps tree-sitter's answer when it's sane and
-- falls back to the VS Code rule when it clearly isn't:
--   previous line ends with an opener ( [ { or an unclosed JSX/HTML tag
--     → one level deeper than that line
--   current line starts with the matching closer → same level as that line
local M = {}

local openers = { ["("] = ")", ["["] = "]", ["{"] = "}" }
local markup = { javascriptreact = true, typescriptreact = true, html = true, vue = true, svelte = true, xml = true }

-- Last non-blank line above lnum, ignoring trailing whitespace.
local function prev_nonblank(lnum)
  local p = vim.fn.prevnonblank(lnum - 1)
  if p == 0 then return nil end
  return p, vim.fn.getline(p):gsub("%s+$", "")
end

-- `<Foo bar="x">` opened on this line and not closed on it (not `/>`, `</`).
local function ends_with_open_tag(line)
  if not line:match(">$") or line:match("/>$") or line:match("=>$") then return false end
  local tag = line:match("<([%w%.%-_:]+)[^<>]*>$")
  if not tag then return false end
  return not line:find("</" .. vim.pesc(tag) .. "%s*>", 1)
end

function M.expr()
  local lnum = vim.v.lnum
  local ok, ts = pcall(function() return require("nvim-treesitter").indentexpr() end)
  local indent = ok and ts or -1

  local p, prev = prev_nonblank(lnum)
  if not p then return indent end
  local sw = vim.fn.shiftwidth()
  local base = vim.fn.indent(p)
  local cur = vim.fn.getline(lnum):match("^%s*(.-)%s*$")
  local last = prev:sub(-1)

  if openers[last] then
    -- `foo(` / `= {` / `[` : the line right after is one level in, unless it
    -- starts with the closer (`)`/`}`/`]`), which lines up with the opener line.
    if cur:sub(1, 1) == openers[last] then return base end
    if indent <= base then return base + sw end
  elseif markup[vim.bo.filetype] and ends_with_open_tag(prev) then
    -- `<div>` → children one level in, `</div>` back at the tag's level
    if cur:match("^</") then return base end
    if indent <= base then return base + sw end
  end
  return indent
end

-- Use tree-sitter indent only for languages that ship an indents query;
-- everything else keeps its own runtime indent (or plain autoindent).
function M.attach(buf, lang)
  local ok, q = pcall(vim.treesitter.query.get, lang, "indents")
  if ok and q then
    vim.bo[buf].indentexpr = "v:lua.require'config.indent'.expr()"
  end
end

return M
