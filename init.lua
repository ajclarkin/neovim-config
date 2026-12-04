----------------------------------------------------------------------
--- CORE OPTIONS
----------------------------------------------------------------------

vim.g.mapleader = " "

-- Line numbers
vim.o.number = true
vim.o.relativenumber = true


-- Edit Area
vim.o.cursorline = true -- Highlight the line where the cursor is on.
vim.o.scrolloff = 10 -- Keep this many screen lines above/below the cursor.
vim.o.list = true -- Show <tab> and trailing spaces.
vim.g.have_nerd_font = true



-- Indentation: 4 spaces per level, tabs expanded to spaces
vim.o.expandtab = true -- Pressing Tab inserts spaces instead of a literal tab character.
vim.o.shiftwidth = 3 -- Size of one indent level: used by >>, <<, = and auto-indent.
vim.o.tabstop = 4 -- Display width of an existing tab character in a file.
vim.o.softtabstop = -1 -- How far Tab and Backspace move in insert mode. -1 means "use shiftwidth".



-- Wrapping
vim.o.wrap = true -- true is default; will wrap without inserted EOL
vim.o.linebreak = true -- wrap at word boundaries with wrap turned on
vim.o.breakindent = true -- indent wrapped lines if previous line indented



-- Configure how new splits should be opened
vim.o.splitright = true
vim.o.splitbelow = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true


-- Folding: activated later by treesitter so this sets everything to unfolded on opening
vim.o.foldlevelstart = 99

vim.o.confirm = true    -- Ask if you want to save changes


-- Completion: Use a menu, even if only 1 option, and don't insert if nothing selected
-- vim.o.complete = '.,o' -- use buffer and omnifunc
-- vim.o.complete = 'o' -- use omnifunc
vim.o.completeopt = 'menu,menuone,noinsert,popup'
-- vim.o.autocomplete = true
-- vim.o.autocompletedelay = 500
-- vim.o.pumheight = 7
-- vim.o.pumborder = 'rounded'


-- Diagnostic settings (needs LSP)
vim.o.signcolumn = 'no'

vim.diagnostic.config {
   update_in_insert = false,
   severity_sort = true,
   float = { border = 'rounded', source = 'if_many' },
   underline = { severity = { min = vim.diagnostic.severity.WARN } },

   -- Can switch between these as you prefer
   virtual_text = true, -- Text shows up at the end of the line
   -- virtual_lines = false, -- Text shows up underneath the line, with virtual lines

   -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
   jump = {
      on_jump = function(_, bufnr)
         vim.diagnostic.open_float {
            bufnr = bufnr,
            scope = 'cursor',
            focus = false,
         }
      end,
   },
}

----------------------------------------------------------------------
--- AUTOCOMMANDS (EVENT HANDLERS)
----------------------------------------------------------------------

-- See `:h lua-guide-autocommands`, `:h autocmd`, `:h nvim_create_autocmd()`

-- Highlight when yanking (copying) text.
-- Try it with `yap` in normal mode. See `:h vim.hl.hl_op()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  callback = function()
    vim.hl.on_yank()
    -- this needs to be vim.hl.hl_op in 0.13
  end,
})


-- See `:h nvim_create_user_command()` and `:h user-commands`

-- Create a command `:GitBlameLine` that print the git blame for the current line
vim.api.nvim_create_user_command('GitBlameLine', function()
  local line_number = vim.fn.line('.') -- Get the current line number. See `:h line()`
  local filename = vim.api.nvim_buf_get_name(0)
  print(vim.system({ 'git', 'blame', '-L', line_number .. ',+1', filename }):wait().stdout)
end, { desc = 'Print the git blame for the current line' })



----------------------------------------------------------------------
--- PLUGINS
-- See `:h :packadd`, `:h vim.pack`
-- https://echasnovski.com/blog/2026-03-13-a-guide-to-vim-pack
----------------------------------------------------------------------

-- This needs to run before vim.pack.add and creates the hooks required. As per blog linked above.
vim.api.nvim_create_autocmd('PackChanged', { callback = function(ev)
  local name, kind = ev.data.spec.name, ev.data.kind
  if name == 'nvim-treesitter' and kind == 'update' then
    if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
    vim.cmd('TSUpdate')
  end
end })


-- Install the plugins.
vim.pack.add({
   'https://github.com/catppuccin/nvim',
   'https://github.com/nvim-lualine/lualine.nvim',
   'https://github.com/akinsho/toggleterm.nvim',
   'https://github.com/ibhagwan/fzf-lua',
   'https://github.com/nvim-treesitter/nvim-treesitter',
   'https://github.com/neovim/nvim-lspconfig',
   'https://github.com/nvim-mini/mini.completion',
   'https://github.com/nvim-mini/mini.pairs',
   'https://github.com/kawre/neotab.nvim',
})




require('catppuccin').setup({ flavour = 'mocha' }) -- Only needed if want to change settings
vim.cmd.colorscheme "catppuccin-nvim"

require('lualine').setup()

require('toggleterm').setup(
	vim.keymap.set("n", "tt", "<cmd>1ToggleTerm direction=float <CR>", { desc = "Toggle floating terminal" }),
	vim.keymap.set("t", "<Esc><Esc>", "<cmd>ToggleTerm<CR>", { desc = "Term: close with Esc Esc" }),
	-- vim.keymap.set("t", "<C-x>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
    vim.keymap.set("n", "tp", function()
       vim.cmd.write()
       -- Use a dedicated terminal number for running files, e.g. 2
       vim.cmd("2TermExec size=20 direction=float go_back=0 cmd='python %'")
    end,
    { desc = "Save and run current file in python (term 2)" }
    )
)

require('fzf-lua').setup()

-- Install the parsers I might need
require('nvim-treesitter').install {'lua', 'python', 'bash', 'sql', 'yaml', 'json', 'markdown', 'markdown_inline', 'r'}

-- Autostart treesitter for the installed parsers
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match)
    if lang and vim.treesitter.language.add(lang) then
      vim.treesitter.start(args.buf, lang)
      -- The next two lines add folding and fold everything; foldlevel 99 set above to override
      vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
      vim.wo[0][0].foldmethod = 'expr'
    end
  end,
})



-- LSP needs a root marker to know it's in a python file. I don't tend to use these.
-- Override: look for the root markers ty normally uses, or use the root directory.
-- This will work for python files anywhere.
vim.lsp.config('ty', {
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, {
      'ty.toml', 'pyproject.toml', 'setup.py', 'setup.cfg',
      'requirements.txt', '.git',
    })
    on_dir(root or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
  end,
})

vim.lsp.config('ruff', {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
})

-- LSPs are lazy and only enable with the correct filetype, so can just list all installed here.
vim.lsp.enable({'ty', 'ruff'})

require('mini.completion').setup ({
   window = {
      info = {border = 'rounded'},
      signature = {border = 'rounded'}
   }
})
require('mini.pairs').setup()
require('neotab').setup()




----------------------------------------------------------------------
--- KEYMAPS
--- Plugins need to be imported before mappings can be created for them.
----------------------------------------------------------------------

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')


-- Map Alt-hjkl to navigate in various modes. Neovim examples use alt rather than ctrl.
vim.keymap.set({ 't', 'i' }, '<A-h>', '<C-\\><C-n><C-w>h')
vim.keymap.set({ 't', 'i' }, '<A-j>', '<C-\\><C-n><C-w>j')
vim.keymap.set({ 't', 'i' }, '<A-k>', '<C-\\><C-n><C-w>k')
vim.keymap.set({ 't', 'i' }, '<A-l>', '<C-\\><C-n><C-w>l')
vim.keymap.set({ 'n' }, '<A-h>', '<C-w>h')
vim.keymap.set({ 'n' }, '<A-j>', '<C-w>j')
vim.keymap.set({ 'n' }, '<A-k>', '<C-w>k')
vim.keymap.set({ 'n' }, '<A-l>', '<C-w>l')


-- Disable arrow keys in normal mode
vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')


-- Pickers from fzf-lua 
vim.keymap.set('n', '<leader>ff', require('fzf-lua').files, {desc = 'Find files'})
vim.keymap.set('n', '<leader>fg', require('fzf-lua').live_grep, {desc = 'Live grep'})
vim.keymap.set('n', '<leader>fb', require('fzf-lua').buffers, {desc = 'Buffers'})
vim.keymap.set('n', '<leader>fr', require('fzf-lua').oldfiles, {desc = 'Recent files'})
vim.keymap.set('n', '<leader>fk', require('fzf-lua').keymaps, {desc = 'Keymaps'})
vim.keymap.set('n', '<leader>fw', require('fzf-lua').grep_cword, {desc = 'Grep word under cursor'})
vim.keymap.set('n', "<leader>fn", function()
  require('fzf-lua').files({ cwd = vim.fn.stdpath('config') })
end, { desc = 'Neovim config files' })


