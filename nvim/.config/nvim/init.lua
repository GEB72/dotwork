-- Leader Bind
vim.g.mapleader = ' '
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>')

-- General Options
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true

vim.opt.splitbelow = true
vim.opt.splitright = true

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.scrolloff = 10
vim.opt.wrap = false
vim.opt.sidescrolloff = 10
vim.opt.laststatus = 3
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 500

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.timeoutlen = 750

-- Search
vim.opt.path = { '.', '**' }
vim.opt.wildignore:append({ '*/target/*', '*/build/*', '*/node_modules/*', '*/.git/*', '*.class' })
vim.opt.wildoptions:append('fuzzy')
if vim.fn.executable('rg') == 1 then
  local rg_excludes = { '.git', '.venv', '.idea', 'Session.vim' }
  local rg_scope = '--hidden ' .. table.concat(vim.tbl_map(function(glob) return "--glob '!" .. glob .. "'" end, rg_excludes), ' ')
  vim.opt.grepprg = 'rg --vimgrep --smart-case ' .. rg_scope

  function _G.RgFind(arg, _)
    local files = vim.fn.systemlist('rg --files --color=never ' .. rg_scope)
    if arg == '' then return files end
    local key = arg:find('/', 1, true) and function(f) return f end or vim.fs.basename
    return vim.fn.matchfuzzy(files, arg, { text_cb = key })
  end
  vim.o.findfunc = 'v:lua.RgFind'
end

vim.opt.completeopt = { 'menuone', 'noselect', 'popup', 'fuzzy' }
vim.opt.autocomplete = true
vim.opt.pumheight = 10

vim.cmd.colorscheme('github_dark')

-- Keybinds
vim.keymap.set({ 'n', 'v' }, '<leader>p', '"+p')
vim.keymap.set({ 'n', 'v' }, '<leader>y', '"+y')
vim.keymap.set({ 'n', 'v' }, '<leader>d', '"+d')

vim.keymap.set('n', '<leader>q', ':q<CR>')
vim.keymap.set('n', '<leader>Q', ':q!<CR>')
vim.keymap.set('n', '<leader><Esc>', ':qa')

vim.keymap.set('n', '<leader>w', ':w<CR>')
vim.keymap.set('n', '<leader>W', ':wa<CR>')

vim.keymap.set('i', 'jk', '<Esc>')

-- Plugin

vim.pack.add({ 'https://github.com/christoomey/vim-tmux-navigator' })
vim.cmd.packadd('cfilter')

-- Diagnostics
vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  jump = {
    on_jump = function(_, bufnr) vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false }) end,
  },
})

-- Build
local build_tools = {
  maven = {
    files = { 'pom.xml' },
    args = 'NVIM_MAVEN_ARGS',
    compiler = function() vim.cmd('compiler! maven') end,
    test = function(module, class)
      return (module and '-pl ' .. module .. ' ' or '') .. 'test' .. (class and ' -Dtest=' .. class or '')
    end,
    build = 'install -DskipTests',
  },
  gradle = {
    files = { 'build.gradle', 'build.gradle.kts', 'settings.gradle', 'settings.gradle.kts' },
    root_files = { 'settings.gradle', 'settings.gradle.kts' },
    args = 'NVIM_GRADLE_ARGS',
    compiler = function(root)
      local wrapper = root .. '/gradlew'
      vim.o.makeprg = (vim.uv.fs_stat(wrapper) and vim.fn.shellescape(wrapper) or 'gradle') .. ' --console=plain'
      vim.o.errorformat = '%E%f:%l: error: %m,%W%f:%l: warning: %m,%-Z%p^,%Ee: file://%f:%l:%c %m,%Ww: file://%f:%l:%c %m'
    end,
    test = function(module, class)
      return (module and ':' .. (module:gsub('/', ':')) .. ':' or '') .. 'test' .. (class and ' --tests ' .. class or '')
    end,
    build = 'build -x test',
  },
}

local function has_any(dir, files)
  return vim.iter(files):any(function(file) return vim.uv.fs_stat(dir .. '/' .. file) ~= nil end)
end

local function up(start)
  local dirs, dir = {}, start
  repeat
    table.insert(dirs, dir)
    local parent = vim.fs.dirname(dir)
    dir = parent ~= dir and parent or nil
  until not dir
  return dirs
end

local function build_project(start)
  local dirs = up(start)
  local forced = vim.env.NVIM_BUILD_TOOL
  for i, dir in ipairs(dirs) do
    for name, tool in pairs(build_tools) do
      if (not forced or forced == name) and has_any(dir, tool.files) then
        local root = dir
        if tool.root_files then
          root = vim.iter(dirs):skip(i - 1):find(function(d) return has_any(d, tool.root_files) end) or dir
        else
          for j = i + 1, #dirs do
            if not has_any(dirs[j], tool.files) then break end
            root = dirs[j]
          end
        end
        return tool, root, dir
      end
    end
  end
end

local function set_compiler()
  local tool, root = build_project(vim.fn.getcwd())
  if tool then return tool.compiler(root) end
  vim.o.makeprg = vim.api.nvim_get_option_info2('makeprg', {}).default
  vim.o.errorformat = vim.api.nvim_get_option_info2('errorformat', {}).default
end

vim.api.nvim_create_autocmd({ 'VimEnter', 'DirChanged', 'TabEnter', 'SessionLoadPost' }, { callback = set_compiler })

local function build_cmd(command)
  return function()
    local file = vim.api.nvim_buf_get_name(0)
    local tool, root, module = build_project(file ~= '' and vim.fs.dirname(file) or vim.fn.getcwd())
    if not tool then
      vim.schedule(function() vim.notify('No Maven or Gradle project above this file', vim.log.levels.WARN) end)
      return ''
    end
    local extra = vim.env[tool.args] and ' ' .. vim.env[tool.args] or ''
    local make = 'make! ' .. command(tool, module ~= root and vim.fs.relpath(root, module) or nil) .. extra
    local cwd = vim.fn.getcwd()
    if cwd == root then return ':' .. make end
    return ':tcd ' .. vim.fn.fnamemodify(root, ':~') .. ' | ' .. make .. ' | tcd ' .. vim.fn.fnamemodify(cwd, ':~')
  end
end

local function test_class()
  local name = vim.fn.expand('%:t:r')
  return name:match('Test$') and name or name .. 'Test'
end

vim.keymap.set('n', '<leader><leader>t', function()
  if not vim.tbl_contains({ 'java', 'kotlin' }, vim.bo.filetype) then
    vim.schedule(function() vim.notify('Not a Java or Kotlin file', vim.log.levels.WARN) end)
    return ''
  end
  return build_cmd(function(tool, module) return tool.test(module, test_class()) end)()
end, { expr = true })
vim.keymap.set('n', '<leader><leader>T', build_cmd(function(tool) return tool.test() end), { expr = true })
vim.keymap.set('n', '<leader><leader>b', build_cmd(function(tool) return tool.build end), { expr = true })

-- LSP
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
    vim.keymap.set('n', 'gd', '<C-]>', { buffer = args.buf })
    vim.keymap.set('n', 'gs', function() vim.lsp.buf.typehierarchy('supertypes') end, { buffer = args.buf })
    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
      vim.bo[args.buf].complete = 'o'
    end
  end,
})
vim.lsp.enable({ 'jdtls', 'gopls', 'pyright', 'nixd' })

-- Highlighted Yank
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function() vim.hl.on_yank({ timeout = 200 }) end,
})

-- Quickfix
vim.api.nvim_create_autocmd('BufWinEnter', {
  callback = function()
    if vim.bo.buftype == 'quickfix' and vim.api.nvim_win_get_height(0) == 10 then
      vim.api.nvim_win_set_height(0, 40)
    end
  end,
})

-- Sessions
vim.api.nvim_create_autocmd('SessionLoadPost', {
  callback = function()
    local dir = vim.fn.fnamemodify(vim.v.this_session, ':h')
    if not vim.tbl_contains(vim.opt.cdpath:get(), dir) then vim.opt.cdpath:append(dir) end
  end,
})
vim.api.nvim_create_autocmd('VimLeavePre', {
  callback = function()
    if vim.v.this_session ~= '' then vim.cmd.mksession({ vim.v.this_session, bang = true }) end
  end,
})
