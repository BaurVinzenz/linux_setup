# linux_setup

Shell, Git, and Vim setup for Debian-based systems. One script takes a fresh installation to a ready workspace: configuration files, shell functions, interactive Git tools, and essential packages.

---

## Quick Start

```bash
git clone <repo_url>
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

### Private Files

Both `.bashrc` and `.gitconfig` source optional private files so machine- or identity-specific settings stay out of this public repository. Missing files are skipped silently.

| file | included by |
| :--- | :--- |
| `~/.bashrc_private` | `.bashrc` |
| `~/.gitconfig_private` | `.gitconfig` |

---

## File Structure

| path | description |
| :--- | :--- |
| `config/` | configuration templates: `.bashrc`, `.gitconfig`, `.vimrc` |
| `dev_tools/` | `utility_functions.sh`, interactive tools (`git_bm`, `git_sm`), and `load_dev_tools.sh` |
| `install/` | Debian package installation script |
| `update_setup.sh` | main deployment script: links configs, registers the loader, and triggers package setup |

---

## What You Get

### Shell (`config/.bashrc`)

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

### Git (`config/.gitconfig`)

Sets `vim` as editor, `main` as default branch, `histogram` diff algorithm, fast-forward-only pulls (`ff = only`), automatic upstream setup on first push, normalized line endings (`autocrlf = input`), and Git LFS filters.

> **Note:** State-changing commands like `commit`, `push`, and `pull` are intentionally left unaliased so they must be typed out deliberately.

| alias | command | alias | command |
| :--- | :--- | :--- | :--- |
| `git b` | `branch` | `git sms` | `submodule status` |
| `git co` | `checkout` | `git smu` | `submodule update --init` |
| `git cp` | `cherry-pick` | `git smua` | `submodule update --init --recursive` |
| `git d` | `diff` | `git smd` | `submodule deinit -f` |
| `git dt` | `difftool` | `git smr` | `submodule foreach --recursive git reset --hard` |
| `git h` | `rev-parse HEAD` | `git smc` | `submodule foreach --recursive git clean -dfx` |
| `git l` | `log --name-status` | | |
| `git s` | `status` | | |
| `git t` | `describe --tags` | | |

### Vim (`config/.vimrc`)

Relative line numbers (`F12` toggles), dark color scheme for 256-color terminals, column 81 marker, file-type-aware indentation (tabs for Makefiles), mode-dependent cursor shape, search highlighting, no UTF-8 BOM on save, and `.tpp` files treated as C++.

### Interactive Tools (`dev_tools/`)

| name | description |
| :--- | :--- |
| `git_bm` | Git branch manager: switch to and delete local branches via an interactive menu |
| `git_sm` | Git submodule manager: initialize, deinitialize, and update submodules via an interactive menu |

Both tools present interactive menus so you don't have to type branch or submodule names manually. Run `git_bm -h` or `git_sm -h` for CLI flags.

### Utility Functions (`dev_tools/utility_functions.sh`)

| name | description |
| :--- | :--- |
| `inst_deb FILE.deb` | install a local `.deb` package along with its dependencies |
| `mkcd DIR` | create a directory and `cd` into it |
| `remove_bom FILE` | strip the UTF-8 byte order mark (BOM) from a file |
| `rmd DIR...` | remove directories recursively, prompting `[y/N]` for each directory (no `sudo`) |
| `uzd FILE.zip` | extract an archive into a directory matching its filename |
| `check_leaks [BIN]` | run Valgrind with full leak check on `./BIN` (defaults to `./prog`) |

### Packages (`install/install_packages_deb.sh`)

Installs `clang`, `flameshot`, `g++`, `gcc`, `gdb`, `git`, `git-lfs`, `make`, `nnn`, `python3`, `source-highlight`, `tree`, `valgrind`, `vim`, and `xdg-utils` via `apt-get`. It prompts before installing and before upgrading packages, and can also be run standalone:

```bash
./install/install_packages_deb.sh
```

---

## Extending

`dev_tools/load_dev_tools.sh` runs automatically on every interactive shell start:

* Every `*.sh` file in `dev_tools/` is sourced, making its functions immediately available in your shell.
* Extensionless scripts become commands when added to `interactive_tools` inside the loader (`.py` entries are aliased with `python3`).
* Loaded files are automatically marked executable and stripped of UTF-8 BOMs and CRLF line endings.

Keep the short description comments when adding new aliases, functions, or scripts, and update the corresponding table in this README.

