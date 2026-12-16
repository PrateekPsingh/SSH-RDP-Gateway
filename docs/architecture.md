# System Architecture

## Overview

The SSH-RDP Gateway is a containerized remote access
solution designed to provide centralized browser-based
access to Linux target machines.

The intended architecture uses Apache Guacamole,
OpenLDAP, PostgreSQL and Docker Compose.

## Architecture Diagram

```mermaid
flowchart TD
    User["Web Browser"] --> Guacamole
    Guacamole --> LDAP["OpenLDAP"]
    Guacamole --> DB["PostgreSQL"]
    Guacamole --> Guacd["guacd"]
    Guacd -->|SSH| SSH1["Linux Server 1"]
    Guacd -->|SSH| SSH2["Linux Server 2"]
    Guacd -->|RDP| Desktop["Linux Desktop"]
```

## Linux SSH Target

The SSH target is built using Ubuntu 24.04 and OpenSSH.

### Design Decisions

- Reusable Docker image for multiple SSH targets.
- Dedicated non-personal Linux account.
- Runtime credential injection.
- Unique SSH host keys generated during initialization.
- Root SSH login disabled.
- SSH forwarding disabled.
- Private Docker network.
- No externally published SSH ports.


## Multi-Target SSH Architecture

Both SSH target containers are provisioned from a
shared Ubuntu 24.04 image containing OpenSSH.

Each container maintains an independent:

- Hostname
- Runtime credential
- SSH host key pair
- Writable filesystem
- Network namespace
- Docker bridge network

### Image Reusability

A single Dockerfile is maintained for both SSH
targets to reduce code duplication and simplify
dependency maintenance.

### Network Segmentation

Each target is attached to a separate internal
Docker network.

This limits unnecessary connectivity between
target machines and reduces lateral movement risk.

The future guacd service will connect to both
networks to provide centralized SSH access.

### Credential Isolation

Both targets use the local ssh_npa account with
independently generated runtime passwords.

## Linux RDP Desktop

The graphical desktop target is provisioned using
Ubuntu 24.04, XFCE, XRDP and Xorg.

### Design Decisions

- XFCE provides a lightweight graphical environment.
- XRDP enables remote graphical access over TCP 3389.
- PAM provides local Linux authentication.
- D-Bus supports inter-process communication.
- A restricted non-personal account (rdp_npa)
  provides target-machine access.
- Credentials are injected at container startup.
- Direct root login through RDP is disabled.
- TLS certificates are generated at runtime.
- The desktop is attached to a dedicated internal
  Docker network.

### Development Verification

The desktop was successfully accessed using Windows
Remote Desktop through a temporary localhost-only
port mapping.

The temporary mapping is removed after verification
to preserve gateway-based access isolation.

### Limitations

The local lab uses a self-signed TLS certificate
and an ephemeral container filesystem.
Production deployments should use managed certificates,
persistent storage where required and secure secret
management.

## Centralized Identity Management

OpenLDAP provides centralized user authentication
and group membership management.

The service uses a prebuilt OpenLDAP Docker image
to reduce custom implementation and maintenance.

Base DN: dc=gateway,dc=local

### Users

- Bob: uid=bob
- Alice: uid=alice

### Groups

- SSH Users: Bob
- Desktop Users: Alice

Directory entries are defined using LDIF.

Employee passwords are configured using LDAP
password management utilities.

LDAP data and configuration are persisted using
Docker named volumes.

The LDAP service is connected to an internal
Docker network without published host ports.

### Limitations

This is a local demonstration environment using
an older OpenLDAP image and unencrypted internal
LDAP communication.

Production deployments require a maintained image,
verified TLS, stronger secret management and
appropriate directory access controls.

## PostgreSQL Database

PostgreSQL provides persistent application storage
for Apache Guacamole.

### Implementation

- Official PostgreSQL 17 Alpine Docker image.
- Dedicated PostgreSQL container for the gateway.
- Guacamole database schema generated using the
  official Guacamole initialization utility.
- Dedicated guacamole_user application account.
- Restricted database permissions.
- Persistent Docker named volume.
- Isolated internal database network.
- No published database port.

### Responsibilities

- Remote connection configurations.
- Connection parameters.
- User and group permissions.
- Authentication and connection history.

LDAP remains responsible for centralized employee
authentication and group membership management.

## Apache Guacamole Web Application

Apache Guacamole provides browser-based access
to remote SSH and RDP machines.

### Implementation

- Official guacamole/guacamole:1.6.0 image.
- LDAP-based employee authentication.
- PostgreSQL-backed application storage.
- Automatic application account creation.
- LDAP group membership integration.
- Internal communication with guacd.
- Localhost-only web portal exposure.
- Separate frontend and backend networks.

### Responsibilities

- Employee authentication.
- Application authorization.
- Remote connection management.
- Browser-based remote session access.
- Authentication and connection auditing.

The Guacamole web application does not require
direct access to the target machine networks.
Remote protocol communication is handled by guacd.