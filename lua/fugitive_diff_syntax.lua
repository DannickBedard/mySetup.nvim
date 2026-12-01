-- Syntax colors for the inline diffs (`=`) in the fugitive status buffer.
-- Each hunk is parsed with the file's Treesitter parser (once for the new side,
-- once for the old side) and the captures are drawn as extmarks, shifted one
-- column to the right to skip the +/-/space prefix. Added / removed lines also
-- get the DiffAdd / DiffDelete line background.
local M = {}

local ns = vim.api.nvim_create_namespace("fugitive_diff_syntax")
local attached = {}
local query_cache = {}

-- Parsers that need an opening tag (e.g. `<?php`) see a bare hunk as plain text;
-- use their tag-less variant instead when it is installed.
local lang_alias = { php = "php_only" }

local function get_lang(path)
  local ft = vim.filetype.match({ filename = path })
  if not ft then
    return nil
  end
  local lang = vim.treesitter.language.get_lang(ft) or ft
  local alias = lang_alias[lang]
  if alias and pcall(vim.treesitter.language.add, alias) and pcall(vim.treesitter.language.inspect, alias) then
    lang = alias
  end
  if query_cache[lang] == nil then
    local ok = pcall(vim.treesitter.language.add, lang)
    local query = ok and pcall(vim.treesitter.language.inspect, lang) and vim.treesitter.query.get(lang, "highlights")
    query_cache[lang] = query or false
  end
  if query_cache[lang] then
    return lang, query_cache[lang]
  end
end

local skip_capture = { spell = true, nospell = true, conceal = true }

local function highlight_block(buf, lang, query, rows, texts)
  local src = table.concat(texts, "\n")
  local ok, parser = pcall(vim.treesitter.get_string_parser, src, lang)
  if not ok then
    return
  end
  local tree = parser:parse()[1]
  if not tree then
    return
  end
  for id, node in query:iter_captures(tree:root(), src, 0, -1) do
    local name = query.captures[id]
    if not name:find("^_") and not skip_capture[name] then
      local hl = "@" .. name .. "." .. lang
      local sr, sc, er, ec = node:range()
      for r = sr, er do
        local row = rows[r + 1]
        if row then
          local s = (r == sr) and sc or 0
          local e = (r == er) and ec or #texts[r + 1]
          if e > s then
            vim.api.nvim_buf_set_extmark(buf, ns, row, s + 1, {
              end_col = e + 1,
              hl_group = hl,
              priority = 110,
              strict = false,
            })
          end
        end
      end
    end
  end
end

local function refresh(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].filetype ~= "fugitive" then
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local lang, query
  local in_hunk = false
  local new_rows, new_txt, old_rows, old_txt = {}, {}, {}, {}

  local function flush()
    if lang and query then
      if #new_rows > 0 then
        highlight_block(buf, lang, query, new_rows, new_txt)
      end
      if #old_rows > 0 then
        highlight_block(buf, lang, query, old_rows, old_txt)
      end
    end
    new_rows, new_txt, old_rows, old_txt = {}, {}, {}, {}
  end

  for i, line in ipairs(lines) do
    local row = i - 1
    local path = line:match("^[MADRCUT?] (.+)$")
    if path then
      flush()
      in_hunk = false
      path = path:match("%-> (.+)$") or path
      lang, query = get_lang(path)
    elseif line:match("^@@") then
      flush()
      in_hunk = true
    elseif in_hunk and line:match("^[ +-]") then
      local c, text = line:sub(1, 1), line:sub(2)
      if c ~= "-" then
        table.insert(new_rows, row)
        table.insert(new_txt, text)
      end
      if c ~= "+" then
        table.insert(old_rows, row)
        table.insert(old_txt, text)
      end
      if c ~= " " then
        vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
          line_hl_group = c == "+" and "DiffAdd" or "DiffDelete",
          priority = 90,
        })
      end
    else
      flush()
      in_hunk = false
      lang, query = nil, nil
    end
  end
  flush()
end

function M.attach(buf)
  if attached[buf] then
    return
  end
  attached[buf] = true
  local pending = false
  local function schedule()
    if pending then
      return
    end
    pending = true
    vim.defer_fn(function()
      pending = false
      refresh(buf)
    end, 20)
  end
  vim.api.nvim_buf_attach(buf, false, {
    on_lines = schedule,
    on_reload = schedule,
    on_detach = function()
      attached[buf] = nil
    end,
  })
  schedule()
end

function M.setup()
  local group = vim.api.nvim_create_augroup("FugitiveDiffSyntax", {})
  vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
    group = group,
    callback = function(args)
      if vim.bo[args.buf].filetype == "fugitive" then
        M.attach(args.buf)
      end
    end,
  })
end

return M
