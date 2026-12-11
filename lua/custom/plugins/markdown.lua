-- Markdown rendering in the editor and live previews in the browser.
local group = vim.api.nvim_create_augroup('markdown-preview-plugins', { clear = true })

-- Install the preview server after installation and updates. Use its Yarn
-- lockfile: newer unlocked dependencies omit a module the server needs.
vim.api.nvim_create_autocmd('PackChanged', {
  group = group,
  callback = function(event)
    local data = event.data
    if data.spec.name ~= 'markdown-preview.nvim' then return end
    if data.kind ~= 'install' and data.kind ~= 'update' then return end

    local result = vim.system({ 'npx', '--yes', 'yarn@1.22.22', 'install', '--frozen-lockfile', '--non-interactive', '--production' }, {
      cwd = vim.fs.joinpath(data.path, 'app'),
      text = true,
    }):wait()
    if result.code ~= 0 then
      vim.notify('Markdown preview dependency installation failed:\n' .. (result.stderr or result.stdout or ''), vim.log.levels.ERROR)
    end
  end,
})

-- Start only on request, and keep the preview server restricted to localhost.
vim.g.mkdp_auto_start = 0
vim.g.mkdp_open_to_the_world = 0

vim.pack.add {
  'https://github.com/MeanderingProgrammer/render-markdown.nvim',
  'https://github.com/iamcco/markdown-preview.nvim',
}

-- Markdown parsers and icon providers are already configured in init.lua.
require('render-markdown').setup {}

vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = 'markdown',
  callback = function(event)
    vim.keymap.set('n', '<leader>mp', '<cmd>MarkdownPreviewToggle<CR>', {
      buffer = event.buf,
      desc = 'Markdown browser preview',
    })
    vim.keymap.set('n', '<leader>mr', '<cmd>RenderMarkdown buf_toggle<CR>', {
      buffer = event.buf,
      desc = 'Markdown rendering toggle',
    })
  end,
})
