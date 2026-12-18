# AGENTS.md

Personal Neovim configuration (`~/.config/nvim`) using lazy.nvim and pure Lua. No build, test, or lint toolchain exists; verify changes by launching `nvim` and checking `:checkhealth`, `:Lazy`, `:Mason`, `:ConformInfo`, and `:messages`. Code relies on `vim.lsp.config` / `vim.lsp.enable` (Neovim 0.11+), despite the README's older 0.10+ claim.

## Load flow and layout

- `init.lua` only calls `require("config.lazy")`.
- `lua/config/lazy.lua` bootstraps lazy.nvim, sets leader keys (`<Space>`, localleader `\`), configures OSC52 clipboard, then loads `config.options` -> `config.keymaps` -> `config.autocmds` before `require("lazy").setup()`.
- `lua/plugins/` is auto-imported (`{ import = "plugins" }`): every `.lua` file there returns a lazy.nvim spec and needs no registration elsewhere.
- `lua/config/keymaps.lua` holds global keymaps and LSP `LspAttach` keymaps; plugin-specific keymaps live in each spec's `keys`. Plugin keymaps are applied after `config.keymaps` and override duplicates (e.g. `<leader>,` is mapped to a terminal in `keymaps.lua` but to Telescope's buffer picker in `plugins/telescope.lua`). Check both places before changing a binding.
- `lua/config/options.lua` owns editor options, diagnostics, and the global rounded-border override on `vim.lsp.util.open_floating_preview`. Keep UI border behavior there rather than duplicating it in plugins.

## Plugin and tooling conventions

- Use current plugin org names: `mason-org/*` (not `williamboman/*`) and `nvim-mini/*` (not `echasnovski/*`).
- Pin plugin specs with `version = "^X.Y"`; the exception is neo-tree, which tracks `branch = "v3.x"`. Stated project rule (README/copilot): no external build dependencies (no Make/Rust/Node/Go builds); prefer pure Lua.
- Use `vtsls` for TypeScript (not `ts_ls`/`tsserver`). LSP server entries use lspconfig names (`lua_ls`, `pyright`, `bashls`, etc.).
- Mason installs servers and tools. When adding an LSP server, update `ensure_installed` in `lua/plugins/lsp.lua` (mason-lspconfig); when adding a formatter/linter, update both its config table (`formatters_by_ft` / `linters_by_ft`) and Mason's `ensure_installed` in `mason-tool-installer`.
- Formatting runs on save via conform.nvim (500ms timeout, LSP fallback): prettier for JS/TS/JSX/TSX/JSON/HTML/CSS/markdown, shfmt with `-i 4` for bash/sh. Linting runs on `BufWritePost`, `BufEnter`, and `InsertLeave`: eslint_d, shellcheck, and statix/deadnix for Nix when available.
- Nix integration is conditional on executables: `nil_ls` is configured and enabled only when `nil` is on `PATH`, and `nixfmt`/`statix`/`deadnix` are only registered if installed. Preserve these `vim.fn.executable(...)` guards.
- nvim-cmp expands snippets with Neovim's built-in `vim.snippet.expand`, not LuaSnip. Do not assume a snippet engine is installed.

## Working-tree cautions

- Untracked `lua/vim_motions.lua`, `lua/vim-motions-snippets/`, and `nvim-pack-lock.json` come from the Vim Motions plugin and are not loaded by `init.lua`. `vim_motions.lua` is generated (edit configuration instead of that file) and, if required, sets `mapleader = '\\'`, sets `textwidth = 80`, and reconfigures/remaps nvim-surround, yanky, flash, luasnip, and mini.operators. Do not delete, edit, or wire these into `init.lua` unless asked; they conflict with the current leader/keymap setup.
- `lazy-lock.json` is a lockfile and may carry unrelated local updates; avoid reverting changes you did not make.
- `README.md` and `.github/copilot-instructions.md` contain stale details (e.g. empty autocmds, no snippet engine, every plugin pinned to `^X.0`). Treat the Lua files as the source of truth.
