#!/bin/bash

set -euo pipefail

# Ensure that a runtime password has been provided.
: "${NPA_PASSWORD:?NPA_PASSWORD is required}"

# Configure the non-personal account.
printf '%s:%s\n' "ssh_npa" "$NPA_PASSWORD" | chpasswd

# Prepare the SSH runtime directory.
mkdir -p /run/sshd

# Generate unique SSH host keys.
ssh-keygen -A

# Validate the SSH server configuration.
 /usr/sbin/sshd -t

echo "Starting SSH server on $(hostname)"

# Run the SSH daemon in the foreground.
exec /usr/sbin/sshd -D -e