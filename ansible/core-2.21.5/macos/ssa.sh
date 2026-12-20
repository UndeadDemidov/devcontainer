# ssh-agent for Ansible keys in ~/.ssh
_ssa_agent_env="/tmp/ssh-agent-vscode.env"
_ssa_agent_sock="/tmp/ssh-agent-vscode.sock"

_ssa_agent_alive() {
    local rc
    [ -n "${SSH_AUTH_SOCK:-}" ] && [ -S "${SSH_AUTH_SOCK}" ] || return 1
    ssh-add -l >/dev/null 2>&1
    rc=$?
    [ "${rc}" -eq 0 ] || [ "${rc}" -eq 1 ]
}

_ssa_load_agent_env() {
    if [ -f "${_ssa_agent_env}" ]; then
        # shellcheck disable=SC1090
        . "${_ssa_agent_env}" >/dev/null
    fi
}

ssa() {
    local key_name="ansible"
    local key_path

    while [ $# -gt 0 ]; do
        case "$1" in
            -k)
                if [ -z "${2:-}" ]; then
                    echo "ssa: specify a key name after -k" >&2
                    return 1
                fi
                key_name="$2"
                shift 2
                ;;
            *)
                echo "Usage: ssa [-k key_name]" >&2
                return 1
                ;;
        esac
    done

    key_path="${HOME}/.ssh/${key_name}"
    if [ ! -f "${key_path}" ]; then
        echo "ssa: key not found: ${key_path}" >&2
        return 1
    fi

    _ssa_load_agent_env
    if ! _ssa_agent_alive; then
        rm -f "${_ssa_agent_sock}"
        if ! ssh-agent -a "${_ssa_agent_sock}" -s > "${_ssa_agent_env}"; then
            echo "ssa: failed to start ssh-agent" >&2
            return 1
        fi
        _ssa_load_agent_env
    fi

    ssh-add "${key_path}" || return 1
    ssh-add -l
}

_ssa_load_agent_env
