return {
  cmd = { 'pyright-langserver', '--stdio' },
  filetypes = { 'python' },
  root_markers = { 'pyproject.toml', 'setup.py', 'setup.cfg', 'requirements.txt', 'Pipfile', 'pyrightconfig.json', '.git' },
  settings = {
    python = {
      analysis = { autoSearchPaths = true, useLibraryCodeForTypes = true, diagnosticMode = 'openFilesOnly' },
    },
  },
  before_init = function(_, config)
    local python = config.root_dir and config.root_dir .. '/.venv/bin/python'
    if python and vim.uv.fs_stat(python) then config.settings.python.pythonPath = python end
  end,
}
