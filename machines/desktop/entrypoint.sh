#!/bin/bash

set -euo pipefail

# Validate runtime credentials.
: "${NPA_PASSWORD:?NPA_PASSWORD is required}"

# Configure the non-personal account.
printf '%s:%s\n' "rdp_npa" "$NPA_PASSWORD" | chpasswd

unset NPA_PASSWORD

# Prepare XRDP runtime directories.
mkdir -p /run/xrdp
mkdir -p /run/xrdp/sockdir

chmod 3777 /run/xrdp/sockdir

# Prepare the D-Bus system service.
mkdir -p /run/dbus

rm -f /run/dbus/pid /run/dbus/system_bus_socket

if [ ! -s /etc/machine-id ]; then
    dbus-uuidgen > /etc/machine-id
fi

dbus-daemon --system --fork

# Prepare the desktop user's runtime directory.
install -d -m 0700 \
    -o rdp_npa \
    -g rdp_npa \
    "/run/user/$(id -u rdp_npa)"

# Generate a local TLS certificate if required.
if [ ! -s /etc/xrdp/cert.pem ] || \
   [ ! -s /etc/xrdp/key.pem ]; then

    openssl req -x509 \
        -newkey rsa:2048 \
        -nodes \
        -days 365 \
        -subj "/CN=$(hostname)" \
        -keyout /etc/xrdp/key.pem \
        -out /etc/xrdp/cert.pem

fi

chown root:ssl-cert /etc/xrdp/key.pem
chmod 640 /etc/xrdp/key.pem
chmod 644 /etc/xrdp/cert.pem

# Configure the graphical user session.
cat > /home/rdp_npa/.xsession <<'EOF'
#!/bin/sh

unset DBUS_SESSION_BUS_ADDRESS

export XDG_RUNTIME_DIR="/run/user/$(id -u)"

exec dbus-run-session -- startxfce4
EOF

chown rdp_npa:rdp_npa /home/rdp_npa/.xsession
chmod 700 /home/rdp_npa/.xsession

# Start the XRDP session manager.
echo "Starting XRDP session manager"

/usr/sbin/xrdp-sesman --nodaemon &
sesman_pid=$!

# Start the RDP server.
echo "Starting XRDP server on $(hostname)"

/usr/sbin/xrdp --nodaemon &
xrdp_pid=$!

# Terminate both services during container shutdown.
trap 'kill "$sesman_pid" "$xrdp_pid" 2>/dev/null || true' TERM INT EXIT

# Keep the container running while both services operate.
wait -n "$sesman_pid" "$xrdp_pid"