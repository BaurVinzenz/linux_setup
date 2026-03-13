# machine_setup

This repository contains a modular, robust, and lightweight standard setup for Linux machines (optimized for **Debian/Ubuntu**). It automates the deployment of configuration files and provides a dynamic loader for development tools.

---

## Key Features

* **Modular Loader:** Automatically sources all `.sh` scripts and aliases `.py` tools from the `dev_tools/` directory.
* **Idempotent Setup:** Safe to run multiple times - it detects existing configurations and avoids duplicate entries.
* **Debug Mode:** Integrated `DEV_DEBUG` option for transparent troubleshooting of the shell startup process.
* **Safety First:** Automatic backup of existing configs and integrated BOM/CRLF cleaning for cross-platform compatibility.

---

## File Structure

| dir | description |
| :--- | :--- |
| `config/` | Core configuration files (e.g., `.bashrc`, `.vimrc`). |
| `dev_tools/` | Development helpers: utility functions, git tools, and general dev tools (e.g., makefile generator). |
| `install/` | Automated package installation scripts for fresh Debian-based systems. |
| `update_setup.sh` | Main script: handles deployment, file sanitization, distribution, and `.bashrc` patching. |

---

## Installation & Usage

### 1. Deployment
```bash
git clone <repo_url>
cd machine_setup
chmod +x update_setup.sh
./update_setup.sh
```

### 2. Activate Configuration
After the script finishes, apply the changes to your current session via:
```bash
source ~/.bashrc
```

### 3. Debugging Feature
The `DEV_DEBUG` option offers full transparency. It is enabled by default during update_setup.sh and disabled by default for regular shell sessions. To force a debug-trace during sourcing, run:
```bash
DEV_DEBUG=true source ~/.bashrc
```

---

## Maintenance & Extension

### Adding New Tools
Simply drop any `.sh` or `.py` file into the `dev_tools/` directory:
* **Shell scripts (`*.sh`):** Automatically sourced (ideal for functions like `mkcd`).
* **Python scripts (`*.py`): ** Automatically aliased (e.g., `makefile_gen.py` becomes available as `makefile_gen`).
* **Interactive tools: ** Specifically handled tools (like `git_bm`) are also aliased automatically.

### Utility Functions
The setup includes `utility_functions.sh` by default. It is the perfect place for your daily helper functions and custom shell logic.

---

*This setup is designed to be "silent" by default. Output only appears during the `update_setup.sh` execution or when `DEV_DEBUG` is explicitly enabled.*
