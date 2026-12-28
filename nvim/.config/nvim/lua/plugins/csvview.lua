-- Columnar view for CSV/TSV files (virtual-text alignment, file is not modified)
return {
  -- https://github.com/hat0uma/csvview.nvim
  'hat0uma/csvview.nvim',
  ft = { 'csv', 'tsv' },
  cmd = { 'CsvViewEnable', 'CsvViewDisable', 'CsvViewToggle' },
  opts = {
    view = { display_mode = 'border' },
    keymaps = {
      -- Text objects for a single field/cell (e.g. `cif` to change a cell)
      textobject_field_inner = { 'if', mode = { 'o', 'x' } },
      textobject_field_outer = { 'af', mode = { 'o', 'x' } },
      -- Navigate between fields and rows
      jump_next_field_end = { '<Tab>', mode = { 'n', 'v' } },
      jump_prev_field_end = { '<S-Tab>', mode = { 'n', 'v' } },
      jump_next_row = { '<Enter>', mode = { 'n', 'v' } },
      jump_prev_row = { '<S-Enter>', mode = { 'n', 'v' } },
    },
  },
  config = function(_, opts)
    local csvview = require('csvview')
    csvview.setup(opts)
    local function enable(buf)
      -- Wrapping is on globally (core/options.lua); keep wide rows on one
      -- screen line so columns stay aligned. Scroll sideways with zl/zh, zL/zH.
      vim.opt_local.wrap = false
      if not csvview.is_enabled(buf) then
        csvview.enable(buf)
      end
    end
    -- Enable the aligned view automatically for CSV/TSV buffers
    vim.api.nvim_create_autocmd('FileType', {
      pattern = { 'csv', 'tsv' },
      callback = function(args)
        enable(args.buf)
      end,
    })
    -- The plugin is lazy-loaded on `ft`, so the FileType event that triggered
    -- loading has already fired; enable it for the current buffer as well.
    local ft = vim.bo.filetype
    if ft == 'csv' or ft == 'tsv' then
      enable(vim.api.nvim_get_current_buf())
    end
  end,
}
