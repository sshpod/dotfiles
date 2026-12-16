#!/bin/sh
set -eu

repo_root=$(CDPATH='' cd -P "$(dirname -- "$0")" && pwd -P)
user_bin_dir="${HOME:?}/.local/bin"
export PATH="$user_bin_dir${PATH:+:$PATH}"

if ! command -v chezmoi >/dev/null 2>&1 && command -v curl >/dev/null 2>&1; then
    if mkdir -p "$user_bin_dir" &&
        installer=$(curl -fsSL --connect-timeout 10 --max-time 30 https://get.chezmoi.io) &&
        [ -n "$installer" ] &&
        /bin/sh -c "$installer" -- -b "$user_bin_dir" &&
        [ -x "$user_bin_dir/chezmoi" ]; then
        :
    else
        printf '%s\n' 'Could not install chezmoi. Applying the portable dotfiles.' >&2
        exec /bin/sh "$repo_root/bootstrap/install-config.sh" "$HOME" core
    fi
fi

if command -v chezmoi >/dev/null 2>&1; then
    # sshpod has already cloned this repository. Use that checkout on every run.
    exec chezmoi --source "$repo_root" init --apply --force "$repo_root"
fi

exec /bin/sh "$repo_root/bootstrap/install-config.sh" "$HOME" core
