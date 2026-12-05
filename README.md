# mac-terminal

My Linux terminal setup, ported to macOS: kitty, zsh with oh-my-zsh and powerlevel10k, fzf-tab,
autosuggestions, syntax highlighting, fastfetch, and my aliases.

## Install

```sh
git clone https://github.com/notsuperganang/mac-terminal.git ~/mac-terminal
~/mac-terminal/install.sh
```

The script installs Homebrew (if missing), the packages, oh-my-zsh, powerlevel10k and the plugins,
then symlinks the config files from this repo into place. Anything it replaces is moved to
`~/.mac-terminal-backup/<timestamp>/` first. It is safe to run again; it also updates the plugins.

Skip kitty if you only want Terminal.app: `SKIP_KITTY=1 ~/mac-terminal/install.sh`.

## Files

| Repo file | Linked to |
|---|---|
| `zshrc` | `~/.zshrc` |
| `p10k.zsh` | `~/.p10k.zsh` |
| `kitty/kitty.conf` | `~/.config/kitty/kitty.conf` |
| `kitty/current-theme.conf` | `~/.config/kitty/current-theme.conf` |
| `fastfetch/config.jsonc` | `~/.config/fastfetch/config.jsonc` |

Because these are symlinks, editing `~/.zshrc` edits the repo. Put machine-specific PATHs and
secrets in `~/.zshrc.local` instead; it is sourced at the end and stays out of git.

## Terminal.app

Everything in zsh works there too (prompt, plugins, aliases, fastfetch). kitty-only features don't:
the cursor trail, background blur and the color theme. To get close:

1. Settings > Profiles > Text > Font: **JetBrainsMono Nerd Font**, 14 pt.
2. Settings > Profiles > Keyboard: tick **Use Option as Meta key** (needed for Alt+Left/Right in `dirhistory`).
3. Settings > Profiles > Window > Background: color `#1B1A1B`, opacity about 85%, blur on.
4. Text color `#CCDBD5`, cursor `#CCDBD5`. The 16 ANSI colors are in `kitty/current-theme.conf`.
