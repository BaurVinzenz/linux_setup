# linux_setup

Shell, git and vim setup for Debian-based systems. One script takes a fresh installation to a ready workspace: configuration files, shell functions, two small git tools and the basic packages.

---

## Quick Start

```bash
git clone <repo_url>
cd linux_setup
./update_setup.sh
source ~/.bashrc
```

`update_setup.sh` asks before it changes anything:

1. It replaces `~/.bashrc`, `~/.gitconfig` and `~/.vimrc` with the files in `config/`. The existing ones can be backed up to `.backup/` in the current directory first.
2. It adds the loader `dev_tools/load_dev_tools.sh` to `~/.bashrc`, once.
3. It offers to run `install/install_packages_deb.sh`.

A prompt shows its default as `[Y/n]` or `[y/N]`. Enter selects the capital letter, and the end of the input counts as no.

The shell startup is silent. To see which tools and functions are loaded:

```bash
DEV_DEBUG=true source ~/.bashrc
```

### Private Files

The shell and git configuration include optional private files, so machine or identity specific settings stay out of this public repository. A missing file is skipped.

| file | included by |
| :--- | :--- |
| `~/.bashrc_private` | `.bashrc` |
| `~/.gitconfig_private` | `.gitconfig` |

---

## What You Get

### Shell (`config/.bashrc`)

Shell options and prompt: `autocd`, `cdspell`, vi mode on the command line, `vim` as editor, history with timestamps, a prompt with user, host, directory and the current git branch, colored gcc diagnostics and `ls` colors for source files.

| name | type | description |
| :--- | :--- | :--- |
| `ls` | alias | list with colors |
| `la` | alias | list all entries |
| `ld` | alias | list directories, one per line |
| `lf` | alias | list files, one per line |
| `lh` | alias | list hidden entries, one per line |
| `ll` | alias | list all entries in long format, human readable sizes |
| `grep` | alias | grep with colors |
| `gi` | alias | grep ignoring case |
| `t` | alias | tree, 2 levels, without `.git` |
| `ta` | alias | tree, 3 levels, including hidden files |
| `fm` | function | file manager nnn, changes to the last directory on exit (quit with `Ctrl+G`) |
| `fe` | function | file explorer thunar in the background, `fe [PATH]` |
| `fs` | function | flameshot screenshot gui in the background |
| `vsc` | function | vscode in the background, `vsc [PATH]` |

`fm`, `fe`, `fs` and `vsc` print an install hint if the program is missing. `fe` and `vsc` open the current directory without a path.

### Utility Functions (`dev_tools/utility_functions.sh`)

| name | description |
| :--- | :--- |
| `inst_deb FILE.deb` | install a local `.deb` file including its dependencies |
| `mkcd DIR` | create a directory and enter it |
| `remove_bom FILE` | remove the UTF-8 byte order mark of a file |
| `rmd DIR...` | remove directories recursively, asks `[y/N]` for every directory (no `sudo`) |
| `uzd FILE.zip` | unzip into a directory named like the archive |
| `check_leaks [BIN]` | run valgrind with a full leak check on `./BIN`, default `./prog` |

### Git (`config/.gitconfig`)

The configuration sets vim as editor, converts line endings on commit, enables long paths and sets up the upstream automatically on the first push. Git LFS is configured as well.

| alias | command | alias | command |
| :--- | :--- | :--- | :--- |
| `git b` | `branch` | `git ss` | `submodule status` |
| `git c` | `commit` | `git su` | `submodule update --init` |
| `git co` | `checkout` | `git sua` | `submodule update --init --recursive` |
| `git cp` | `cherry-pick` | `git sd` | `submodule deinit -f` |
| `git d` | `diff` | `git sr` | `submodule foreach --recursive git reset --hard` |
| `git dt` | `difftool` | `git sc` | `submodule foreach --recursive git clean -dfx` |
| `git l` | `log --name-status` | `git t` | `describe --tags` |
| `git p` | `push` | `git h` | `rev-parse HEAD` |
| `git s` | `status` | | |

### Tools (`dev_tools/`)

| name | description |
| :--- | :--- |
| `git_bm` | git branch manager: switch to and delete local branches by menu |
| `git_sm` | git submodule manager: initialize, deinitialize and update submodules by menu |

Both tools list their entries in a menu and can be used without typing names. `git_bm -h` and `git_sm -h` show all options.

### Vim (`config/.vimrc`)

Relative line numbers (`F12` toggles them), dark colors for 256 color terminals, a marker at column 81, indentation per file type (tabs for makefiles), a different cursor shape in insert mode, search highlighting, no byte order mark on save and `.tpp` files as C++.

### Packages (`install/install_packages_deb.sh`)

Installs clang, flameshot, g++, gcc, gdb, git, make, nnn, python3, tree, valgrind and vim with `apt-get`. It asks before it installs and before it upgrades the installed packages, and can also be run on its own with `bash install/install_packages_deb.sh`.

---

## File Structure

| path | description |
| :--- | :--- |
| `config/` | configuration templates: `.bashrc`, `.gitconfig`, `.vimrc` |
| `dev_tools/` | `utility_functions.sh`, the tools `git_bm` and `git_sm` and the loader `load_dev_tools.sh` |
| `install/` | package installation script |
| `update_setup.sh` | main script: deploys the configuration, adds the loader to `~/.bashrc` and offers the package installation |

---

## Extending

The loader `dev_tools/load_dev_tools.sh` runs at every shell start:

* Every `*.sh` file in `dev_tools/` is sourced, so the functions in it are available in the shell.
* A script without extension becomes a command by adding its name to `interactive_tools` in the loader. A `.py` entry is aliased with `python3`.
* Sourced files are made executable and cleaned of a byte order mark and CRLF line endings.

Every alias, function and script has a short description comment. Keep this when adding new ones, and add the new entry to the tables above.
