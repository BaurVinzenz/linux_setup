# linux_setup

Shell, Git, and Vim setup for Linux systems. **Currently only Debian-based distros are supported**, with others potentially added in the future. One script takes a fresh installation to a ready workspace: configuration files, shell functions, interactive Git tools, and essential packages.

---

## quick start

```bash
git clone git@github.com:BaurVinzenz/linux_setup.git
cd linux_setup
./update_setup.sh
source ~/.bashrc
```

`update_setup.sh` prompts before modifying anything:

1. Replaces `~/.bashrc`, `~/.gitconfig`, and `~/.vimrc` with the templates in `config/` (offering to back up existing files to `.backup/` first).
2. Appends the `dev_tools/load_dev_tools.sh` loader to `~/.bashrc` (once).
3. Offers to run `install/install_packages_deb.sh`.

Prompts display their default option as `[Y/n]` or `[y/N]`. Pressing Enter selects the capitalized option; EOF (`Ctrl+D`) counts as no.

Shell startup is silent by default. To inspect which tools and functions are loaded:

```bash
DEV_DEBUG=true source ~/.bashrc
```

---

## file structure

| path | description |
| :--- | :--- |
| `config/` | configuration templates: `.bashrc`, `.gitconfig`, `.vimrc` |
| `dev_tools/` | `utility_functions.sh`, interactive tools (`git_bm`, `git_sm`), and `load_dev_tools.sh` |
| `install/` | Debian package installation script |
| `update_setup.sh` | main deployment script: links configs, registers the loader, and triggers package setup |

---

## private files

Both `.bashrc` and `.gitconfig` source optional private files so machine- or identity-specific settings stay out of this public repository. Missing files are skipped silently.

| file | included by |
| :--- | :--- |
| `~/.bashrc_private` | `.bashrc` |
| `~/.gitconfig_private` | `.gitconfig` |

---

## what you get

### shell (`config/.bashrc`)

Configures `autocd`, `cdspell`, `vim` as default editor, `less` with `source-highlight` syntax coloring, timestamped history, a two-line prompt (user, host, directory, and current Git branch), colored GCC diagnostics, and custom `ls` colors for source files.

| name | type | description |
| :--- | :--- | :--- |
| `ls` | alias | list with colors |
| `la` | alias | list all entries |
| `ld` | alias | list directories, one per line |
| `lf` | alias | list files, one per line |
| `lh` | alias | list hidden entries, one per line |
| `ll` | alias | list all entries in long format with human-readable sizes |
| `grep` | alias | grep with colors |
| `gi` | alias | grep ignoring case |
| `t` | alias | tree, 2 levels, excluding `.git` |
| `ta` | alias | tree, 3 levels, including hidden files |
| `fm` | function | terminal file manager `nnn`, changes to the last directory on exit (`Ctrl+G`) |
| `fe` | function | default graphical file explorer via `xdg-open` in the background, `fe [PATH]` |
| `fs` | function | `flameshot` screenshot GUI in the background |
| `vsc` | function | VS Code in the background, `vsc [PATH]` |

`fm`, `fe`, `fs`, and `vsc` print an install hint if the underlying tool is missing. `fe` and `vsc` default to the current directory when called without arguments.

### git (`config/.gitconfig`)

Sets `vim` as editor, `main` as default branch, `histogram` diff algorithm, fast-forward-only pulls (`ff = only`), automatic upstream setup on first push, normalized line endings (`autocrlf = input`), and Git LFS filters.

> **Note:** State-changing commands like `commit`, `push`, and `pull` are intentionally left unaliased so they must be typed out deliberately.

| alias | command |
| :--- | :--- |
| `git b` | `branch` |
| `git co` | `checkout` |
| `git cp` | `cherry-pick` |
| `git d` | `diff` |
| `git dt` | `difftool` |
| `git h` | `rev-parse HEAD` |
| `git l` | `log --name-status` |
| `git s` | `status` |
| `git t` | `describe --tags` |

#### submodule aliases

| alias | command |
| :--- | :--- |
| `git sms` | `submodule status` |
| `git smua` | `submodule update --init --recursive` |
| `git smr` | `submodule foreach --recursive git reset --hard` |
| `git smc` | `submodule foreach --recursive git clean -dfx` |

### vim (`config/.vimrc`)

Relative line numbers (`F12` toggles), dark color scheme for 256-color terminals, column 81 marker, file-type-aware indentation (tabs for Makefiles), mode-dependent cursor shape, search highlighting, no UTF-8 BOM on save, and `.tpp` files treated as C++.

### interactive tools (`dev_tools/`)

| name | description |
| :--- | :--- |
| `git_bm` | Git branch manager: switch to and delete local branches via an interactive menu |
| `git_sm` | Git submodule manager: initialize, deinitialize, and update submodules via an interactive menu |

Both tools present interactive menus so you don't have to type branch or submodule names manually. Run `git_bm -h` or `git_sm -h` for CLI flags.

### utility functions (`dev_tools/utility_functions.sh`)

| name | description |
| :--- | :--- |
| `mkcd DIR` | create a directory and `cd` into it |
| `rm_bom FILE` | strip the UTF-8 byte order mark (BOM) from a file |
| `rmd DIR...` | remove directories recursively, prompting `[y/N]` for each directory (no `sudo`) |
| `uzd FILE.zip` | extract an archive into a directory matching its filename |
| `check_leaks [BIN]` | run Valgrind with full leak check on `./BIN` (defaults to `./prog`) |

### packages (`install/install_packages_deb.sh`)

Installs `clang`, `flameshot`, `g++`, `gcc`, `gdb`, `git`, `git-lfs`, `make`, `nnn`, `python3`, `source-highlight`, `tree`, `valgrind`, `vim`, and `xdg-utils` via `apt-get`. It prompts before installing and before upgrading packages, and can also be run standalone:

```bash
./install/install_packages_deb.sh
```

---

## extending

`dev_tools/load_dev_tools.sh` runs automatically on every interactive shell start:

* Every `*.sh` file in `dev_tools/` is sourced, making its functions available in the shell.
* Extensionless or `.py` scripts become commands when added to `interactive_tools` inside the loader.

Keep the short description comments when adding new aliases, functions, or scripts, and update the corresponding table in this README.

---

## development conventions

* Two blank lines separate top-level functions, and a `# --- main ---` divider
  marks where a one-shot script's execution begins (see `update_setup.sh`,
  `install/install_packages_deb.sh`).
* A tool meant to be both sourced (for its functions) and run directly (e.g.
  `git_bm`, `git_sm`) wraps its logic in `main()` and guards it with
  `if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then main "$@"; fi`.
* A script meant to be sourced only (e.g. `load_dev_tools.sh`,
  `utility_functions.sh`) runs its logic directly — no `main()`/guard needed.

---

## license

[MIT](LICENSE)
