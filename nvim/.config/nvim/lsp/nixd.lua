local flake, name = (vim.env.FLAKE or ''):match('^(.-)#(.+)$')
local system = flake and ('(builtins.getFlake "%s")'):format(vim.fs.normalize(flake))

return {
  cmd = { 'nixd' },
  filetypes = { 'nix' },
  root_markers = { 'flake.nix', '.git' },
  settings = {
    nixd = system and {
      nixpkgs = { expr = ('import %s.inputs.nixpkgs { }'):format(system) },
      options = {
        ['nix-darwin'] = { expr = ('%s.darwinConfigurations.%s.options'):format(system, name) },
      },
    } or {},
  },
}
