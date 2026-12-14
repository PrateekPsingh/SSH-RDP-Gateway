FROM ubuntu:24.04

# Install the SSH server and supporting utilities.
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    openssh-server \
    openssh-client \
    ca-certificates \
    nano \
    iproute2 \
    procps \
    && rm -rf /var/lib/apt/lists/*

# Create a restricted non-personal account.
RUN useradd -m -s /bin/bash ssh_npa && \
    mkdir -p /run/sshd && \
    rm -f /etc/ssh/ssh_host_*

# Configure SSH security restrictions.
RUN printf '%s\n' \
    'PasswordAuthentication yes' \
    'KbdInteractiveAuthentication no' \
    'PermitRootLogin no' \
    'AllowUsers ssh_npa' \
    'DisableForwarding yes' \
    > /etc/ssh/sshd_config.d/00-gateway.conf

# Copy the container startup script.
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

EXPOSE 22

ENTRYPOINT ["/entrypoint.sh"]