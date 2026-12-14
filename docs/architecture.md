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
- Remaining infrastructure: Planned