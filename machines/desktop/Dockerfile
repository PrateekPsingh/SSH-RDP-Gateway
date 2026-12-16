FROM ubuntu:24.04

# Install desktop environment and remote access components.
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    xfce4 \
    xfce4-terminal \
    xrdp \
    xorgxrdp \
    xserver-xorg-core \
    dbus \
    dbus-x11 \
    xauth \
    openssl \
    ssl-cert \
    fonts-dejavu \
    iproute2 \
    procps \
    nano \
    && rm -rf /var/lib/apt/lists/*

# Create the restricted desktop account.
RUN groupadd rdpusers && \
    useradd -m -s /bin/bash -G rdpusers rdp_npa && \
    usermod -aG ssl-cert xrdp

# Restrict RDP authentication.
RUN sed -i \
    -e 's/^AllowRootLogin=.*/AllowRootLogin=false/' \
    -e 's/^TerminalServerUsers=.*/TerminalServerUsers=rdpusers/' \
    -e 's/^AlwaysGroupCheck=.*/AlwaysGroupCheck=true/' \
    /etc/xrdp/sesman.ini

# Require TLS transport.
RUN sed -i \
    's/^security_layer=.*/security_layer=tls/' \
    /etc/xrdp/xrdp.ini

# Adapt PAM session initialization to a container.
RUN sed -i \
    's/^session[[:space:]]\+required[[:space:]]\+pam_loginuid.so/session optional pam_loginuid.so/' \
    /etc/pam.d/xrdp-sesman

# Remove default certificate links.
RUN rm -f /etc/xrdp/cert.pem /etc/xrdp/key.pem

# Copy the startup script.
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

EXPOSE 3389

ENTRYPOINT ["/entrypoint.sh"]