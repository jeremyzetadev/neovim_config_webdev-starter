-- Show the current function/class/method (breadcrumbs) using LSP document symbols.
-- Works with any LSP that supports documentSymbol (clangd, ts_ls, csharp_ls, lua_ls, ...).
return {
  'SmiteshP/nvim-navic',
  dependencies = { 'neovim/nvim-lspconfig' },
  opts = {
    lsp = { auto_attach = true }, -- attach automatically on LspAttach
    highlight = false,
    separator = ' > ',
    depth_limit = 4,
    depth_limit_indicator = '..',
    lazy_update_context = false, -- update on CursorMoved (not just CursorHold)
  },
  config = function(_, opts)
    local navic = require 'nvim-navic'
    navic.setup(opts)

    -- csharp-ls wraps every document in a top-level "File" symbol (kind 1) with a
    -- zero-length range, so navic never descends into it and shows nothing.
    -- Unwrap such File symbols before navic parses them. (Patches a navic internal;
    -- harmless if navic changes, it just falls back to the original behaviour.)
    local ok, lib = pcall(require, 'nvim-navic.lib')
    if ok and type(lib.update_data) == 'function' then
      local update_data = lib.update_data
      lib.update_data = function(buf, symbols)
        local out = {}
        for _, s in ipairs(symbols or {}) do
          if s.kind == 1 and s.children then
            vim.list_extend(out, s.children)
          else
            table.insert(out, s)
          end
        end
        return update_data(buf, out)
      end
    end

    -- navic requests symbols once on attach, then only after the buffer is edited.
    -- Slow servers (csharp-ls loading a project) answer that first request with
    -- nothing, leaving the breadcrumb empty until you type. While a buffer has
    -- no symbols yet, re-attach on CursorHold (at most every 3s) to ask again.
    local last_retry = {}
    vim.api.nvim_create_autocmd('CursorHold', {
      group = vim.api.nvim_create_augroup('navic-retry', { clear = true }),
      callback = function(ev)
        local client_id = vim.b[ev.buf].navic_client_id
        if not client_id or #(navic.get_data(ev.buf) or {}) > 0 then return end
        local now = vim.uv.now()
        if now - (last_retry[ev.buf] or 0) < 3000 then return end
        last_retry[ev.buf] = now
        local client = vim.lsp.get_client_by_id(client_id)
        if client then navic.attach(client, ev.buf) end
      end,
    })
  end,
}
