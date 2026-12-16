# sshpod dotfiles

Add this to your sshpod `config.yaml` to apply the dotfiles when a workspace
is created. sshpod runs `install.sh` by default.

```yaml
dotfiles:
  repository: https://github.com/sshpod/dotfiles.git
```

With chezmoi already installed, you can apply the full configuration directly.

```sh
chezmoi init --apply --force https://github.com/sshpod/dotfiles.git
```

To install manually from a checkout, run `./install.sh`. The installer uses
the checkout as the chezmoi source. If chezmoi is missing and `curl` is
available, it tries to install chezmoi into `~/.local/bin`. Chezmoi also
applies the editor and terminal configuration and runs the optional Mise and
Zinit setup hooks when their tools are available.

If the chezmoi download fails or neither tool is available, the installer uses
`/bin/sh` and standard container utilities to apply the portable profile,
Git and SSH settings, and zsh configuration when zsh is installed.

The login profile adds `~/.local/bin` and any existing Mise shims to `PATH`.
Interactive shells that start in `/` or `$HOME` enter
`$SSHPOD_WORKSPACE_FOLDER` when it is set and exists.

The installer creates a default `~/.gitconfig` if one is missing. Use
`sshpod ssh WORKSPACE --git-identity` to supply missing Git identity for a
session. Set `GIT_USER_NAME`, `GIT_USER_EMAIL`, or `GIT_SIGNING_KEY` when
installing to configure those values explicitly. When setting a signing key,
you can also set `GIT_SSH_SIGNING_PROGRAM`.

The installer sets `~/.ssh` and its socket directory to mode `0700` and
`~/.ssh/config` to `0600`. It refuses symlinks at those destinations and at
`~/.gitconfig`.
