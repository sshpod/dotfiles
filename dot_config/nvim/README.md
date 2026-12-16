# Neovim

Setup:

    pnpm install -g vls
    pnpm install -g neovim

Neovim uses the Python provider from its data directory when available. To install it with the default data directory, run these commands.

    python3 -m venv ~/.local/share/nvim/python
    ~/.local/share/nvim/python/bin/python -m pip install pynvim

