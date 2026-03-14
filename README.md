# linux_setup

This repository provides a **streamlined development environment for low-level engineering on Debian-based systems**.
It automates the transition from a fresh OS installation to a fully configured development workspace by handling package management, core configuration deployment, and dynamic tool loading - integrating everything from simple utility functions to complex development helpers.

---

## Key Features

* **Complete System Onboarding:** Streamlines the entire process from installing essential packages (gcc, make, nnn, etc.) to deploying a ready-to-use shell environment.
* **Smart Configuration Deployment:** A safe, non-destructive update process that handles core configs like .bashrc, .vimrc, and .gitconfig. It automatically creates backups if desired and prevents duplicate entries.
* **Hybrid Tool Loader:** A dynamic system for the dev_tools/ directory that eliminates manual alias management:
    * Shell Logic: .sh files are automatically sourced.
    * Python Automation: .py tools are automatically aliased (e.g., makefile_gen.py becomes makefile_gen).
* **Integrated Dev-Stack:** Comes with pre-configured high-level tools, including a Git Branch Manager (git_bm) and an automated Makefile Generator.
* **Robust Portability:** Features integrated file sanitization (BOM/CRLF removal) and a transparent Debug Mode (DEV_DEBUG=true) to troubleshoot the update and shell startup process.

---

## File Structure

| dir | description |
| :--- | :--- |
| `config/` | Core configuration templates (e.g., .bashrc, .vimrc, .gitconfig). |
| `dev_tools/` | Development tools: simple utility functions, git tools, and general dev tools (e.g., makefile generator for simple C/C++ examples). |
| `install/` | System-level preparation and package installation scripts. |
| `update_setup.sh` | Main script: handles deployment, file sanitization and `.bashrc` patching. |

---

## Installation & Usage

### 1. Deployment
```bash
git clone <repo_url>
cd linux_setup
chmod +x update_setup.sh
./update_setup.sh
```

### 2. Activate Configuration
After the script finishes, apply the changes to your current session via:
```bash
source ~/.bashrc
```

### 3. Debugging Feature
For setup update, debug log is enabled by default. If you want to verify which tools and functions are being loaded during shell startup, you can trigger the debug trace by setting `DEV_DEBUG` explicitly:
```bash
DEV_DEBUG=true source ~/.bashrc
```

---

*This setup is designed to be "silent" by default. Output only appears during the `update_setup.sh` execution or when `DEV_DEBUG` is explicitly enabled.*
