# DOTFILES (Ubuntu)

This repo holds dotfiles for two machines: `macos/` (the Mac) and `ubuntu/` (this Ubuntu 24.04 machine).
nvim, tmux, lazygit and the Claude Code setup follow `macos/`; see [`../macos/README.md`](../macos/README.md)
for the reference and [`../UBUNTU-SYNC.md`](../UBUNTU-SYNC.md) for how this side was brought in line.

## GNU stow

```bash
sudo apt install stow
cd ~/dotfiles
stow -n -v -t ~ ubuntu     # dry run: shows links and conflicts
stow -t ~ ubuntu           # symlink everything in ubuntu/ into ~
stow -D -t ~ ubuntu        # remove those symlinks
```

`README.md` is never linked (stow ignores it by default).

## Tools

```bash
sudo apt install git gcc make python3 php ripgrep fd-find fzf jq xclip git-lfs tmux stow
mkdir -p ~/.local/bin && ln -sf "$(command -v fdfind)" ~/.local/bin/fd   # telescope calls "fd"
git lfs install
# apt versions are old or missing: install with cargo (rustup: https://rustup.rs)
cargo install git-delta difftastic tree-sitter-cli
```

- neovim 0.12+ lives in `/opt/nvim` (see `.bashrc`); [install](https://github.com/neovim/neovim/blob/master/INSTALL.md)
- lazygit: [release binary](https://github.com/jesseduffield/lazygit#installation) in `/usr/local/bin`
- JetBrainsMono Nerd Font ([nerd fonts](https://www.nerdfonts.com/font-downloads)), used by codesnap and the terminal

## .bashrc

- [oh-my-posh](https://ohmyposh.dev/) with `.ohmybash.omp.json` (still the original colors, not Catppuccin)

```bash
# INSTALL into /usr/local/bin , use sudo su
curl -s https://ohmyposh.dev/install.sh | bash -s
#.bashrc
eval "$(oh-my-posh init bash --config ~/.ohmybash.omp.json)"
#customize themes
oh-my-posh config export --output ~/<yourCustomTheme>
```

Private files (not in this repo): `~/.githubtoken` (GitHub token), `~/.ssh/config`.

## Claude Code (`.claude/`)

Stow links these files into the existing `~/.claude/` folder; everything else there is runtime data.

| File | Holds |
|---|---|
| `.claude/settings.json` | Theme, status line, and the tmux agent-status hooks (`claude-status.sh`) |
| `.claude/statusline-command.sh` | Status line, mirroring the oh-my-posh segments (same script as macOS) |

- **Per machine on purpose:** this is Ubuntu's own `settings.json`, not a copy of the macOS one (no Sigmund
  radar hook or Postman plugin here).
- **Check the link now and then:** `ls -l ~/.claude/settings.json` must show `-> ../dotfiles/ubuntu/.claude/…`.
  If an app replaces the file instead of editing it, copy it back over `ubuntu/.claude/settings.json`, delete it,
  and run `stow -t ~ ubuntu` again.
- After changing hooks, restart running Claude sessions (or run `/hooks` once).

## .tmux.conf

- [tmux](https://github.com/tmux/tmux/wiki/Installing) 3.3+ and [tpm](https://github.com/tmux-plugins/tpm)

```bash
sudo apt install tmux
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux attach
```

Prefix is `C-x`. tpm: `prefix I` install, `prefix U` update, `prefix alt-u` clean plugins.

| Keys | Action |
|---|---|
| `prefix \|` / `prefix -` / `prefix c` | Split right / below / new window, in the current folder |
| `prefix 1..9`, `prefix tab` | Go to window N / previous window |
| `ctrl h/j/k/l` | Move between panes and nvim splits (vim-tmux-navigator) |
| `prefix H/J/K/L` (repeat), `prefix m` | Resize pane / zoom pane (alt + arrows stay free for Claude Code and nvim) |
| `prefix g` | lazygit popup in the current folder |
| `prefix s` | Session and window picker |
| `prefix [` then `v`, `C-v`, `y` | Copy mode (vi keys): select, rectangle, copy to clipboard |
| `prefix r` | Reload config (then save with `prefix C-s`) |
| `prefix C` | New Claude task window (asks for a name) in session `agents` |
| `prefix o` | Open a repo window in session `repos` (fuzzy picker) |
| `prefix a` / `prefix A` | Jump to the next waiting Claude agent / pick any agent window |
| `prefix h` | Workspace manual ([`.config/.tmux/WORKSPACE.md`](.config/.tmux/WORKSPACE.md)) |

Ubuntu paths: `prefix C` starts Claude in `~/programming/projects`; `prefix o` lists git repos up to two levels
inside `~/programming/projects` and `~/programming/daps`, plus `~/dotfiles`. Change them in
`.config/.tmux/agent-new.sh` and `.config/.tmux/repo-open.sh`.

#### Claude agent status

The hooks in `.claude/settings.json` call `.config/.tmux/claude-status.sh`, which marks each tmux window
running Claude:

| Tab | Meaning |
|---|---|
| `⚙ name` | working |
| `● name` (peach, bell) | waiting for your approval or input |
| `✓ name` (green) | finished its turn, ready for review |

The status bar shows `● N waiting` while any agent needs you.

Theme: `.config/.tmux/.tmux.catppuccin.conf` (plain styles, no plugin). Unlike macOS, the
"Transparency overrides" block at the bottom of `.tmux.conf` is **on** here (transparent status bar and panes).

**Testing tmux changes:** never start a test server with the real `~/.tmux.conf` (tmux-continuum restores and
re-saves your sessions). Use a plugin-free copy on its own socket:
`sed -E '/@plugin|@continuum|@resurrect|tpm\/tpm/d' ~/.tmux.conf > /tmp/t.conf && tmux -L test -f /tmp/t.conf`.

## .config

### GHOSTTY

- [ghostty](https://ghostty.org/docs/install/binary) 1.3+, config in `.config/ghostty/config.ghostty`
- Same base as macOS (Catppuccin Mocha, JetBrainsMono Nerd Font Mono, `shift+enter` newline) but sized like the
  Ubuntu WezTerm: font 9 (macOS: 12), no padding, `background-opacity = 0.83`
- Validate with `ghostty +validate-config`, reload with `ctrl+shift+,`

### WEZTERM

- [wezterm](https://wezfurlong.org/wezterm/index.html), color scheme `mirage`, `shift+enter` sends a newline

```bash
curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
echo 'deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *' | sudo tee /etc/apt/sources.list.d/wezterm.list
sudo apt update
sudo apt install wezterm
```

### NVIM

Same config as macOS (Catppuccin Mocha, native `vim.lsp.config`, lazy-loaded plugins, empty startup ~25 ms), plus
two Ubuntu-only plugins: `obsidian.lua` (vault in `~/Documents/Obsidian Vault`) and `remote-nvim.lua`
(`SurturTawers/remote_nvim`, from `~/programming/projects/nvim_plugins/remote_nvim`).

- LSP servers, formatters, linters and debug adapters install through Mason (`lua/surt/plugins/lsp/lsp-config.lua`);
  needs mason-lspconfig v2+
- nvim-treesitter runs on its `main` branch (pinned in `lazy-lock.json`)
- debug adapters for nvim-dap live in `~/programming/daps`
- format on save is **on** here (off on macOS); `<leader>mp` formats manually

Keys: see "Code review keys" and "Code screenshots" in [`../macos/README.md`](../macos/README.md#code-review-keys),
or press `<leader>g?` inside nvim for [`.config/nvim/GIT-REVIEW.md`](.config/nvim/GIT-REVIEW.md).
Codesnap saves to `~/Documents/code_screenshots/`.

### LAZYGIT

- Config in `.config/lazygit/config.yml` (Linux default path, no `LG_CONFIG_FILE`)
- Written for lazygit 0.56 (`git.pagers`); macOS runs a newer lazygit that calls it `git.diffRenderers`.
  Switch the format if lazygit is upgraded here.
- `|` cycles delta / delta side-by-side / difftastic; `e` from nvim's `<leader>lg` opens the file in that nvim
- `.gitconfig` enables the git-lfs filter, so git-lfs must be installed

### ZED

`.config/zed/` (theme `Duskfox - blurred`).

## THEME

| Tool | Theme |
|---|---|
| nvim | Catppuccin Mocha (`colorschemes.lua`) |
| tmux | Catppuccin Mocha (`.tmux.catppuccin.conf`), transparent |
| oh-my-posh | original colors (macOS uses a Catppuccin palette) |
| Ghostty | Catppuccin Mocha, translucent |
| WezTerm | `mirage` |
| Zed | Duskfox |

## .vimrc

```bash
sudo apt install vim
```

## .ideavimrc

- for JetBrains products (in development)
