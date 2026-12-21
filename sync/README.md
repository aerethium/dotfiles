# sync

This is only a way for me to automate copying my files from my machine into this repo.

## Setup

`cd` into the root of the repo you want to sync, then paste this, replacing `REPONAME`:

```bash
chmod +x sync/dotfiles_sync
mkdir -p ~/.local/bin
ln -sf "$PWD/sync/dotfiles_sync" ~/.local/bin/REPONAME_sync
rehash
```

For this repo the name is `dotfiles_sync`.

## Use

```bash
REPONAME_sync --dry-run   # only list the differences
REPONAME_sync             # copy, after asking
```

Edit `sync/sync.jsonc` to choose what gets copied.

## Another repo

Copy this `sync/` folder into it, edit its `sync.jsonc`, then run the setup from that repo's root. Requires `jq`.
