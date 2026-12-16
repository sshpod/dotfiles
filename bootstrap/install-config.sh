#!/bin/sh
set -eu
umask 077

repo_root=$(CDPATH='' cd -P "$(dirname -- "$0")/.." && pwd -P)
target_home=$1
ssh_dir="$target_home/.ssh"
git_config="$target_home/.gitconfig"
temporary_file=
trap '[ -z "$temporary_file" ] || rm -f "$temporary_file"' 0
trap 'exit 1' HUP INT TERM

require_destination() {
    if [ -L "$1" ] ||
        { [ -e "$1" ] && ! test "$2" "$1"; }; then
        printf 'Refusing unexpected destination: %s\n' "$1" >&2
        exit 1
    fi
}

publish_file() {
    chmod "$2" "$temporary_file"
    require_destination "$1" -f
    mv -f "$temporary_file" "$1"
    temporary_file=
}

copy_file() {
    require_destination "$2" -f
    temporary_file=$(mktemp "$2.XXXXXXXX")
    cat "$1" > "$temporary_file"
    publish_file "$2" "$3"
}

git_setting() {
    key=$1
    if [ "$git_available" = yes ]; then
        git config --file "$temporary_file" --replace-all -- "$key" "$2"
        return
    fi

    section=${key%.*}
    case "$section" in
        *.*) section="${section%%.*} \"${section#*.}\"" ;;
    esac
    {
        printf '[%s] %s = "' "$section" "${key##*.}"
        value=$2
        while [ -n "$value" ]; do
            rest=${value#?}
            char=${value%"$rest"}
            case "$char" in
                \\|'"') printf '\\%s' "$char" ;;
                "$newline") printf '\\n' ;;
                "$tab") printf '\\t' ;;
                "$backspace") printf '\\b' ;;
                *) printf '%s' "$char" ;;
            esac
            value=$rest
        done
        printf '" # Added by sshpod\n'
    } >> "$temporary_file"
}

copy_git_config() {
    if [ ! -f "$git_config" ]; then
        cat "$repo_root/bootstrap/gitconfig"
    elif [ "$git_available" = yes ]; then
        cat "$git_config"
    else
        while IFS= read -r line || [ -n "$line" ]; do
            # Only replace settings previously written here and explicitly supplied again.
            case "$line" in
                '[user] name = '*'" # Added by sshpod')
                    [ -z "${GIT_USER_NAME:-}" ] || continue ;;
                '[user] email = '*'" # Added by sshpod')
                    [ -z "${GIT_USER_EMAIL:-}" ] || continue ;;
                '[user] signingkey = '*'" # Added by sshpod'|\
                '[gpg] format = '*'" # Added by sshpod'|\
                '[commit] gpgsign = '*'" # Added by sshpod'|\
                '[tag] gpgsign = '*'" # Added by sshpod')
                    [ -z "${GIT_SIGNING_KEY:-}" ] || continue ;;
                '[gpg "ssh"] program = '*'" # Added by sshpod')
                    [ -z "${GIT_SIGNING_KEY:-}" ] || [ -z "${GIT_SSH_SIGNING_PROGRAM:-}" ] || continue ;;
            esac
            printf '%s\n' "$line"
        done < "$git_config"
    fi
}

write_git_identity() {
    newline='
'
    tab=$(printf '\t')
    backspace=$(printf '\b')
    if [ -n "${GIT_USER_NAME:-}" ]; then
        git_setting user.name "$GIT_USER_NAME"
    fi
    if [ -n "${GIT_USER_EMAIL:-}" ]; then
        git_setting user.email "$GIT_USER_EMAIL"
    fi
    if [ -n "${GIT_SIGNING_KEY:-}" ]; then
        git_setting user.signingkey "$GIT_SIGNING_KEY"
        git_setting gpg.format ssh
        git_setting commit.gpgsign true
        git_setting tag.gpgsign true
        if [ -n "${GIT_SSH_SIGNING_PROGRAM:-}" ]; then
            git_setting gpg.ssh.program "$GIT_SSH_SIGNING_PROGRAM"
        fi
    fi
}

require_destination "$ssh_dir" -d
require_destination "$ssh_dir/sockets" -d
require_destination "$ssh_dir/config" -f
require_destination "$git_config" -f

mkdir -p "$ssh_dir/sockets"
chmod 700 "$ssh_dir" "$ssh_dir/sockets"
copy_file "$repo_root/bootstrap/ssh_config" "$ssh_dir/config" 600

if [ ! -f "$git_config" ] || [ -n "${GIT_USER_NAME:-}${GIT_USER_EMAIL:-}${GIT_SIGNING_KEY:-}" ]; then
    git_available=no
    if command -v git >/dev/null 2>&1; then
        git_available=yes
    fi
    temporary_file=$(mktemp "$git_config.XXXXXXXX")
    copy_git_config > "$temporary_file"
    write_git_identity
    publish_file "$git_config" 600
fi

if [ "${2:-}" = core ]; then
    copy_file "$repo_root/dot_profile" "$target_home/.profile" 644
    copy_file "$repo_root/dot_gitignore_global" "$target_home/.gitignore_global" 644

    if command -v zsh >/dev/null 2>&1; then
        copy_file "$repo_root/dot_zshrc" "$target_home/.zshrc" 644
        if [ "$(uname -s)" = Linux ]; then
            require_destination "$target_home/.zshrc.d" -d
            mkdir -p "$target_home/.zshrc.d"
            for snippet in "$repo_root"/dot_zshrc.d/*.zsh; do
                copy_file "$snippet" "$target_home/.zshrc.d/${snippet##*/}" 644
            done
        fi
    fi
fi
