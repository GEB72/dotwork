# dotwork

## Packages

`flake.nix` Covers everything the configs below need, including Neovim's language servers, except the projects' language toolchains: the JDK (see `JAVA_HOME`) and Go. First run, after installing Nix:

```sh
sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin/master#darwin-rebuild -- switch --flake .#work
```

After that, from the repo root:

```sh
sudo darwin-rebuild switch --flake .#work
```

Alternatively, from anywhere:
```sh
sudo darwin-rebuild switch --flake $FLAKE
```

Flakes only see files git tracks, so `git add` a new file before rebuilding.

## Configs

Each top-level directory is a GNU Stow package. Run stow from the repo root, wherever it is cloned; `.stowrc` targets `~`:

```sh
stow kitty tmux nvim ideavim kanata
```

## Machine setup

Machine- and project-specific values stay out of the repo. Set them as plain `export` lines in `~/.zshenv`, which every zsh reads.

| Variable | Used by | Purpose |
|---|---|---|
| `JAVA_HOME` | jdtls, Maven, Gradle | JDK the projects build with; jdtls registers it as the project runtime |
| `JDTLS_JAVA_HOME` | jdtls | JDK 21+ to run jdtls itself, when `JAVA_HOME` is older |
| `MAVEN_SETTINGS` | jdtls | Maven `settings.xml` for dependency resolution |
| `MAVEN_ARGS` | Maven 3.9+ | Standard Maven variable; e.g. `-s $MAVEN_SETTINGS` so `mvn` and `:make` use the same settings |
| `NVIM_MAVEN_ARGS` / `NVIM_GRADLE_ARGS` | Neovim build shortcuts | Extra arguments, e.g. to skip slow checks |
| `NVIM_BUILD_TOOL` | Neovim build shortcuts | `maven` or `gradle`, only for projects that have both build files |
| `CDPATH` | zsh, Neovim | Directories `cd`/`:tcd` search; Neovim also adds the loaded session's directory |
| `FLAKE` | nix, nixd | UX for rebuilding nix-darwin without typing out the entire path; nixd also completes nix-darwin options from it
