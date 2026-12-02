vim.cmd.highlight('clear')
if vim.g.syntax_on then vim.cmd.syntax('reset') end
vim.o.background = 'dark'
vim.g.colors_name = 'github_dark'

local c = {
  bg = '#0d1117', bg_alt = '#161b22', bg_hl = '#21262d', border = '#30363d',
  fg = '#e6edf3', muted = '#8b949e', subtle = '#6e7681',
  red = '#ff7b72', orange = '#ffa657', purple = '#d2a8ff',
  blue = '#79c0ff', light_blue = '#a5d6ff', green = '#7ee787', accent = '#58a6ff',
  danger = '#f85149', warning = '#d29922', success = '#3fb950',
  selection = '#1e3a5f',
}

local groups = {
  -- Editor UI
  Normal = { fg = c.fg, bg = c.bg },
  NormalFloat = { fg = c.fg, bg = c.bg_alt },
  FloatBorder = { fg = c.border, bg = c.bg_alt },
  CursorLine = { bg = c.bg_alt },
  CursorLineNr = { fg = c.fg, bold = true },
  LineNr = { fg = c.subtle },
  SignColumn = { bg = c.bg },
  Visual = { bg = c.selection },
  Search = { fg = c.bg, bg = c.warning },
  CurSearch = { fg = c.bg, bg = c.orange, bold = true },
  IncSearch = { link = 'CurSearch' },
  MatchParen = { bg = c.border, bold = true },
  Pmenu = { fg = c.fg, bg = c.bg_alt },
  PmenuSel = { bg = c.selection, bold = true },
  PmenuSbar = { bg = c.bg_hl },
  PmenuThumb = { bg = c.border },
  StatusLine = { fg = c.fg, bg = c.bg_hl },
  StatusLineNC = { fg = c.muted, bg = c.bg_alt },
  WinSeparator = { fg = c.border },
  Folded = { fg = c.muted, bg = c.bg_alt },
  NonText = { fg = c.border },
  EndOfBuffer = { fg = c.bg },
  Whitespace = { fg = c.border },
  Directory = { fg = c.accent },
  Title = { fg = c.accent, bold = true },
  QuickFixLine = { bg = c.selection },
  ColorColumn = { bg = c.bg_alt },
  ErrorMsg = { fg = c.danger },
  WarningMsg = { fg = c.warning },
  MoreMsg = { fg = c.success },
  Question = { fg = c.accent },
  DiffAdd = { bg = '#12261e' },
  DiffDelete = { fg = c.danger, bg = '#25171c' },
  DiffChange = { bg = '#1c2b41' },
  DiffText = { bg = '#2a4a7a' },
  Added = { fg = c.success },
  Changed = { fg = c.accent },
  Removed = { fg = c.danger },
  SpellBad = { undercurl = true, sp = c.danger },
  SpellCap = { undercurl = true, sp = c.warning },

  -- Syntax
  Comment = { fg = c.muted, italic = true },
  Constant = { fg = c.blue },
  String = { fg = c.light_blue },
  Character = { link = 'String' },
  Identifier = { fg = c.fg },
  Function = { fg = c.purple },
  Statement = { fg = c.red },
  Operator = { fg = c.red },
  PreProc = { fg = c.red },
  Type = { fg = c.orange },
  StorageClass = { fg = c.red },
  Special = { fg = c.blue },
  Delimiter = { fg = c.fg },
  Tag = { fg = c.green },
  Underlined = { fg = c.accent, underline = true },
  Todo = { fg = c.bg, bg = c.warning, bold = true },
  Error = { fg = c.danger },

  -- Java
  javaAnnotation = { fg = c.purple },

  -- Diagnostics
  DiagnosticError = { fg = c.danger },
  DiagnosticWarn = { fg = c.warning },
  DiagnosticInfo = { fg = c.accent },
  DiagnosticHint = { fg = c.muted },
  DiagnosticOk = { fg = c.success },
  DiagnosticUnderlineError = { undercurl = true, sp = c.danger },
  DiagnosticUnderlineWarn = { undercurl = true, sp = c.warning },
  DiagnosticUnderlineInfo = { undercurl = true, sp = c.accent },
  DiagnosticUnderlineHint = { undercurl = true, sp = c.muted },

  -- LSP
  LspReferenceText = { bg = c.bg_hl },
  LspReferenceRead = { bg = c.bg_hl },
  LspReferenceWrite = { bg = c.bg_hl, underline = true },
  ['@lsp.type.annotation'] = { link = 'javaAnnotation' },
}

for name, spec in pairs(groups) do
  vim.api.nvim_set_hl(0, name, spec)
end
