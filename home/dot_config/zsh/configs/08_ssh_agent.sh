#!/usr/bin/env bash

# AI Disclaimer: Generated with Claude Opus 5.5 Medium.

# One ssh-agent per login session on a fixed socket, shared by every shell (and tmux).
# A working agent already in $SSH_AUTH_SOCK, e.g. one forwarded over SSH, is kept.
# Keys are loaded on first use by `AddKeysToAgent yes` in ~/.ssh/config.
pio_setup_ssh_agent() {
    local -r sock="${XDG_RUNTIME_DIR:-$HOME/.ssh}/ssh-agent.sock"
    local rc fd

    # `ssh-add -l` exits with 2 only when no agent is reachable.
    rc=0 && ssh-add -l &>/dev/null || rc=$?
    ((rc != 2)) && return 0

    export SSH_AUTH_SOCK="$sock"
    rc=0 && ssh-add -l &>/dev/null || rc=$?
    ((rc != 2)) && return 0

    # Lock, so shells opened at the same moment (e.g. after boot) start only one agent.
    zmodload zsh/system
    { : >>"$sock.lock"; } 2>/dev/null || return 0
    zsystem flock -t 5 -f fd "$sock.lock" || return 0
    rc=0 && ssh-add -l &>/dev/null || rc=$?
    if ((rc == 2)); then
        command rm -f "$sock"
        ssh-agent -a "$sock" -t 4h >/dev/null || print -ru2 -- "❌ Unable to start ssh-agent"
    fi
    zsystem flock -u "$fd"
}

pio_setup_ssh_agent
unset -f pio_setup_ssh_agent
