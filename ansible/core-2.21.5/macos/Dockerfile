# Ubuntu-based DevContainer for Python/Ansible Development
# Optimized for security, performance, and VS Code compatibility

FROM mcr.microsoft.com/devcontainers/base:ubuntu26.04 AS builder

COPY --from=ghcr.io/astral-sh/uv:0.13.6 /uv /uvx /usr/local/bin/

# Compilers stay in this stage. The final image only receives /opt/venv.
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        libonig-dev \
        python3.14 \
        python3.14-dev \
        python3.14-venv \
    && rm -rf /var/lib/apt/lists/* \
    && python3.14 -m venv --without-pip /opt/venv \
    && uv pip install --python /opt/venv/bin/python --no-cache \
        ansible-core==2.21.5 \
        ansible-lint==26.10.1 \
        ansible-navigator==26.10.0 \
    && cp -a /usr/local/bin/uv /usr/local/bin/uvx /opt/venv/bin/

FROM mcr.microsoft.com/devcontainers/base:ubuntu26.04

ENV PATH="/opt/venv/bin:${PATH}" \
    GIT_DISCOVERY_ACROSS_FILESYSTEM=1

COPY --from=builder /opt/venv /opt/venv
COPY . /home/vscode/

# macOS host ids, so bind-mounted files stay writable
ARG USERNAME=vscode
ARG USER_UID=501
ARG USER_GID=20

RUN apt-get update && apt-get install -y --no-install-recommends \
        python3.14 \
        libonig5 \
        git-crypt \
        sshpass \
    && rm -rf /var/lib/apt/lists/* \
    && usermod -u ${USER_UID} ${USERNAME} \
    && usermod -g ${USER_GID} ${USERNAME} \
    && usermod -aG ${USER_GID} ${USERNAME} \
    && chown -R ${USER_UID}:${USER_GID} /home/${USERNAME} \
    && printf '%s\n' 'vscode ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/nopasswd \
    && chmod 0440 /etc/sudoers.d/nopasswd \
    && chmod +x /home/vscode/ansible-ctx.sh /home/vscode/aliases.sh /home/vscode/cdp.sh /home/vscode/ssa.sh \
    && printf '%s\n' \
        'source /home/vscode/ansible-ctx.sh' \
        'source /home/vscode/aliases.sh' \
        'source /home/vscode/cdp.sh' \
        'source /home/vscode/ssa.sh' \
        | tee -a /home/${USERNAME}/.bashrc /home/${USERNAME}/.zshrc > /dev/null \
    && runuser -u ${USERNAME} -- git config --global --add safe.directory /workspace

USER ${USERNAME}

CMD ["/bin/zsh"]
