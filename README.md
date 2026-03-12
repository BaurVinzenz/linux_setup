# machine_setup

this repository contains my preferred standard setup for linux machines (currently tested on debian).

setup steps

1. clone repository:
git clone <repo_url>
cd machine_setup

2. make setup script executable if necessary:
chmod u+x update_setup.sh

3. run setup script to copy repository config files to user home directory:
./update_setup.sh

4. reload bash configuration:
source ~/.bashrc

file structure

file/folder | description
---|---
config/ | configuration files such as .bashrc and .vimrc
dev_tools/ | helper scripts and interactive tools (e.g., git_bm)
install/ | installation helpers (package scripts, etc.)
update_setup.sh | main setup script
.gitignore | ignored files
README.md | this file

notes

- update_setup.sh backs up existing setup files to .setup_backup/ before updating.  
- .bashrc loader dynamically includes all scripts from dev_tools/.  
- interactive tools like git_bm are available as aliases after setup.
