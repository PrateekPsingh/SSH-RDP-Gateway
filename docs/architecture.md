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

## Implementation Status

- Repository configuration: Completed
- Credential management: Completed
- Linux SSH Server 1: Implemented
- Linux SSH Server 2: Implemented
- Linux RDP Desktop: Planned
- LDAP authentication: Planned
- PostgreSQL and RBAC: Planned
- Apache Guacamole: Planned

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