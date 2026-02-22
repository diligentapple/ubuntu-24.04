#!/usr/bin/env bash
set -euo pipefail

SSH_USER="${SSH_USER:-ubuntu}"
SSH_PASSWORD="${SSH_PASSWORD:-ubuntu!23}"

if ! id -u "$SSH_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$SSH_USER"
fi

echo "$SSH_USER:$SSH_PASSWORD" | chpasswd

if [[ "$SSH_USER" != "root" ]]; then
  usermod -aG sudo "$SSH_USER"
fi

# Ensure host keys exist when container starts
ssh-keygen -A

exec "$@"
