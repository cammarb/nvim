vim.g.mapleader = " "
vim.g.maplocleader = "\\"
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.swapfile = false
vim.opt.winborder = "rounded"
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Style
vim.cmd.colorscheme("default")
for _, group in ipairs({ 'Normal', 'NormalFloat' }) do
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  hl.bg = nil
  vim.api.nvim_set_hl(0, group, hl --[[@as vim.api.keyset.highlight]])
end

-- Plugins
local gh = function(x) return 'https://github.com/' .. x end
vim.pack.add({
  { src = gh('neovim/nvim-lspconfig') },
  { src = gh('nvim-treesitter/nvim-treesitter') },
  { src = gh('ibhagwan/fzf-lua') }
})

-- fzf
local fzf = require('fzf-lua')
vim.keymap.set('n', '<leader>ff', function() fzf.files() end)
vim.keymap.set('n', '<leader>fg', function() fzf.live_grep() end)
vim.keymap.set('n', '<leader>fb', function() fzf.buffers() end)
vim.keymap.set('n', '<leader>fgit', function() fzf.git_status() end)

-- LSP
vim.filetype.add({
  pattern = {
    [".*/%.github/workflows/.*%.ya?ml"] = "yaml.ghactions",
    ['.*/docker%-compose[^/]*%.ya?ml'] = 'yaml.docker-compose',
    ['.*/compose%.ya?ml'] = 'yaml.docker-compose',
    ['.*/compose%.[^/]*%.ya?ml'] = 'yaml.docker-compose',
  },
})
vim.lsp.config('yamlls', {
  filetypes = { 'yaml' },
})


vim.lsp.enable('lua_ls')
vim.lsp.enable('kotlin_lsp')
vim.lsp.enable('lemminx')
vim.lsp.enable('yamlls')
vim.lsp.enable('actionsls')
vim.lsp.enable('docker_language_server')
vim.lsp.enable('jsonls')
vim.lsp.enable('ts_ls')
vim.lsp.enable('rust_analyzer')
vim.lsp.enable('terraformls')
vim.lsp.enable('bashls')
-- vim.lsp.enable('texlab')

-- Diagnostics
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float)

-- Syntax Highlighting
vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
})

-- Completion, formatting
vim.o.autocomplete = true
vim.opt.complete:prepend('o')
vim.opt.completeopt = { 'menuone', 'noselect', 'popup' }
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    -- Auto-format on save.
    if not client:supports_method('textDocument/willSaveWaitUntil')
        and client:supports_method('textDocument/formatting') then
      vim.api.nvim_create_autocmd('BufWritePre', {
        group = vim.api.nvim_create_augroup('my.lsp', { clear = false }),
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 1000 })
        end,
      })
    end
  end,
})
