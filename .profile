#!/usr/bin/sh

# Set our umask
umask 022

appendenv () {
    local var_name="$1"
    local value="$(eval "echo \${$var_name}")"

    if [ ! -z "$value" ]; then
        eval "$(printf '%q' "$1"="$value:$2")"
    else
        eval "$(printf '%q' "$1"="$2")"
    fi
}

prependenv () {
    local var_name="$1"
    local value="$(eval "echo \${$var_name}")"

    if [ ! -z "$value" ]; then
        eval "$(printf '%q' "$1"="$2:$value")"
    else
        eval "$(printf '%q' "$1"="$2")"
    fi
}

# Append our default paths
# @param {string} path: The path to append
# @param {0|1} strict: Only append if the path exists
appendpath () {
    if [ "$2" -eq 1 ]; then
        # Don't proceed if the path doesn't exist
        [ ! -d "$1" ] && return
    fi
    case ":$PATH:" in
        *:"$1":*)
            ;;
        *)
            PATH="${PATH:+$PATH:}$(realpath -sm "$1")"
    esac
}

# @param {string} path: The path to prepend
# @param {0|1} strict: Only prepend if the path exists
prependpath () {
    if [ "$2" -eq 1 ]; then
        # Don't proceed if the path doesn't exist
        [ ! -d "$1" ] && return
    fi
    case ":$PATH:" in
        *:"$1":*)
            ;;
        *)
            PATH="$(realpath -sm "$1")${PATH:+:$PATH}"
    esac
}

export XDG_CONFIG_HOME="$HOME/.config"
export VISUAL=nvim
export EDITOR=nvim
export TERMINAL=kitty
export GREP_COLORS='ms=01;33:mc=01;31:sl=:cx=:fn=35:ln=32:bn=32:se=36'
export npm_config_prefix="$HOME/.local"
export DOCKER_HOST=unix://$XDG_RUNTIME_DIR/docker.sock

if command -v firefox-beta; then
    export BROWSER="$(which firefox-beta)"
elif command -v firefox; then
    export BROWSER="$(which firefox)"
fi

prependpath "$HOME/.local/sbin"
prependpath "$HOME/.local/bin"
prependpath "$HOME/.config/scripts"
appendpath '/usr/local/sbin'
appendpath '/usr/local/bin'
appendpath '/usr/bin'
appendpath "$HOME/.config/emacs/bin" 1
command -v ruby &>/dev/null && appendpath "$(ruby -e 'puts Gem.user_dir')/bin" 1
appendpath "$HOME/.cargo/bin" 1
appendpath "$HOME/go/bin" 1
appendpath "$HOME/.local/share/pnpm/bin" 1
appendpath "$HOME/.lmstudio/bin" 1

export PATH

appendenv XCURSOR_PATH "$(realpath -m /usr/share/icons)"
appendenv XCURSOR_PATH "$(realpath -m ~/.local/share/icons)"
export XCURSOR_PATH

command -v luarocks &>/dev/null && eval "$(luarocks path)"

unset appendenv prependenv appendpath prependpath

export LD_LIBRARY_PATH="$HOME/.local/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

export XCURSOR_THEME="Vimix-cursors"

# Load profiles from /etc/profile.d
if test -d /etc/profile.d/; then
    for profile in /etc/profile.d/*.sh; do
        test -r "$profile" && . "$profile"
    done
    unset profile
fi

# Source global bash config
if test "$PS1" && test "$BASH" && test -z ${POSIXLY_CORRECT+x} && test -r /etc/bash.bashrc; then
    . /etc/bash.bashrc
fi

# Termcap is outdated, old, and crusty, kill it.
unset TERMCAP

# Man is much better than us at figuring this out
unset MANPATH

eval `dircolors "$HOME/.dir_colors"`

if command -v ssh-agent &>/dev/null && [ -z "$SSH_AUTH_SOCK" ] ; then
  eval `ssh-agent -s` 1>/dev/null
fi

if [ -e "$HOME/.profile_extra" ]; then
  source "$HOME/.profile_extra"
fi

export DOT_PROFILE_LOADED=1
