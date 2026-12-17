# SSH-RDP Gateway

![Docker](https://img.shields.io/badge/Docker-Containerized-2496ED?logo=docker&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04-E95420?logo=ubuntu&logoColor=white)
![Apache Guacamole](https://img.shields.io/badge/Apache%20Guacamole-1.6.0-blue)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-4169E1?logo=postgresql&logoColor=white)
![LDAP](https://img.shields.io/badge/Authentication-OpenLDAP-green)
![RBAC](https://img.shields.io/badge/Authorization-RBAC-orange)

A containerized remote access gateway providing centralized,
browser-based access to SSH servers and Linux desktops using
Apache Guacamole, OpenLDAP, PostgreSQL and Docker Compose.

The project demonstrates centralized authentication,
role-based access control, Non-Personal Account (NPA)
integration, network isolation and session-level auditing
within a self-contained infrastructure.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Problem Statement](#problem-statement)
- [Key Features](#key-features)
- [System Architecture](#system-architecture)
- [Technology Stack](#technology-stack)
- [Repository Structure](#repository-structure)
- [Component Overview](#component-overview)
- [Authentication and Authorization](#authentication-and-authorization)
- [Network Architecture](#network-architecture)
- [Getting Started](#getting-started)
- [Connection History and Auditing](#connection-history-and-auditing)
- [Security Implementation](#security-implementation)
- [Verification](#verification)
- [Design Decisions](#design-decisions)
- [Project Limitations](#project-limitations)
- [Documentation](#documentation)

---

## Project Overview

SSH-RDP Gateway provides a single web-based entry point
for accessing multiple remote Linux machines.

Instead of connecting directly to individual machines
using separate SSH or RDP clients, employees authenticate
through a centralized Apache Guacamole gateway.

OpenLDAP manages employee identities and group memberships,
while PostgreSQL stores connection configurations,
authorization policies and connection history.

The infrastructure consists of seven Docker containers:

- Two Ubuntu-based SSH servers.
- One Ubuntu-based graphical desktop with XFCE and XRDP.
- One OpenLDAP directory server.
- One PostgreSQL database.
- One Guacd protocol proxy.
- One Apache Guacamole web gateway.

The complete infrastructure runs locally using Docker
Compose without requiring external Linux servers or
virtual machines.

---

## Problem Statement

Managing remote access across multiple machines can
introduce several operational and security challenges:

- Managing individual credentials across multiple servers.
- Providing different access permissions to employees.
- Exposing remote access services directly to users.
- Tracking employee activity when shared accounts are used.
- Managing access changes across multiple systems.

This project addresses these challenges through a centralized
remote access gateway that separates employee authentication
from target machine authentication.

Employees receive access based on their LDAP group
memberships, while the gateway establishes remote
connections using predefined Non-Personal Accounts.

---

## Key Features

| Feature | Description |
|---|---|
| Browser-Based Remote Access | Access SSH and RDP resources through a web browser. |
| Centralized Authentication | Authenticate employees using OpenLDAP. |
| Role-Based Access Control | Restrict remote connections based on LDAP group memberships. |
| NPA Integration | Use predefined target accounts for remote connections. |
| Dynamic Authorization | Reflect LDAP membership changes upon fresh authentication. |
| Network Isolation | Separate target machines and backend services using Docker networks. |
| Session-Level Auditing | Track employee connection history through PostgreSQL. |
| Credential Separation | Maintain independent credentials for each target machine. |
| Persistent Storage | Preserve LDAP configuration and PostgreSQL data across container recreation. |
| Containerized Infrastructure | Deploy all infrastructure components using Docker Compose. |

---

## System Architecture

```mermaid
flowchart TD
    B["Bob - SSH User"]
    A["Alice - Desktop User"]

    B --> WEB
    A --> WEB

    WEB["Apache Guacamole<br/>Web Gateway - 8080"]

    LDAP["OpenLDAP<br/>Authentication and Groups"]
    DB["PostgreSQL<br/>Permissions and Audit History"]
    GUACD["Guacd<br/>Protocol Proxy"]

    WEB <-->|LDAP Authentication| LDAP
    WEB <-->|Configuration and Authorization| DB
    WEB -->|Guacamole Protocol| GUACD

    GUACD -->|SSH - Port 22| SSH1
    GUACD -->|SSH - Port 22| SSH2
    GUACD -->|RDP - Port 3389| RDP

    SSH1["Ubuntu SSH Server 1<br/>ssh_npa"]
    SSH2["Ubuntu SSH Server 2<br/>ssh_npa"]
    RDP["Ubuntu XFCE Desktop<br/>rdp_npa"]
```

### Request Flow

1. An employee accesses the Guacamole web interface.
2. Guacamole authenticates the employee against OpenLDAP.
3. LDAP group memberships are retrieved.
4. PostgreSQL-backed connection permissions determine
   the employee's authorized resources.
5. The employee selects an available remote connection.
6. Guacd establishes the SSH or RDP connection using
   the configured NPA credentials.
7. Guacamole maintains connection history associated
   with the authenticated employee.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Docker | Containerization of infrastructure components. |
| Docker Compose | Multi-container orchestration and networking. |
| Ubuntu 24.04 LTS | Base operating system for remote target machines. |
| Apache Guacamole 1.6.0 | Browser-based remote access gateway. |
| Guacd 1.6.0 | SSH and RDP protocol proxy. |
| OpenLDAP | Centralized directory-based authentication. |
| PostgreSQL 17 | Connection configuration, permissions and audit storage. |
| OpenSSH | Secure terminal-based remote access. |
| XRDP | Remote desktop protocol server. |
| XFCE | Lightweight Linux graphical desktop environment. |
| Bash | Container initialization and service startup. |
| LDIF | LDAP directory structure and group definitions. |
| Git | Source control and incremental development. |

---

## Repository Structure

```text
SSH-RDP-Gateway/
│
├── docker-compose.yml
├── .env.example
├── .gitignore
├── .gitattributes
├── README.md
│
├── ldap/
│   └── groups.ldif
│
├── postgres/
│   └── 01-init.sql
│
├── machines/
│   ├── ssh-server/
│   │   ├── Dockerfile
│   │   └── entrypoint.sh
│   │
│   └── desktop/
│       ├── Dockerfile
│       └── entrypoint.sh
│
└── docs/
    └── architecture.md
```

### File Responsibilities

| File | Responsibility |
|---|---|
| `docker-compose.yml` | Defines services, networks, persistent volumes, environment variables and service dependencies. |
| `.env.example` | Provides the required environment variable template without exposing actual credentials. |
| `.gitignore` | Prevents sensitive environment files and unnecessary local files from entering version control. |
| `.gitattributes` | Maintains consistent line endings across Windows and Linux environments. |
| `README.md` | Provides project overview, architecture and deployment information. |
| `ldap/groups.ldif` | Defines LDAP organizational units, employee identities and authorization groups. |
| `postgres/01-init.sql` | Initializes the official Apache Guacamole PostgreSQL database schema. |
| `machines/ssh-server/Dockerfile` | Builds the reusable Ubuntu-based SSH server image. |
| `machines/ssh-server/entrypoint.sh` | Initializes NPA credentials, generates SSH host keys and starts the SSH service. |
| `machines/desktop/Dockerfile` | Builds the Ubuntu desktop image with XFCE, XRDP and security configuration. |
| `machines/desktop/entrypoint.sh` | Initializes desktop credentials, D-Bus, TLS certificates and XRDP services. |
| `docs/architecture.md` | Contains detailed architecture, component design and implementation decisions. |

The actual `.env` file is maintained locally and is
intentionally excluded from version control.

---

## Component Overview

### 1. Apache Guacamole

Apache Guacamole acts as the centralized web-based
remote access gateway.

It provides:

- Browser-based SSH and RDP access.
- LDAP authentication integration.
- PostgreSQL-backed connection management.
- Group-based authorization.
- Administrative connection management.
- Connection history and session monitoring.

Employees do not need dedicated SSH or RDP client
applications to access the configured resources.

### 2. Guacd

Guacd is the remote protocol proxy used by Apache Guacamole.

It establishes remote connections to target machines
and translates SSH and RDP communication into the
Guacamole protocol.

Guacd has access to the isolated target networks but
does not require direct access to LDAP or PostgreSQL.

### 3. OpenLDAP

OpenLDAP provides centralized employee identity
management and group membership information.

The directory contains two employee accounts and
two authorization groups.

```text
dc=gateway,dc=local
│
├── ou=users
│   ├── uid=bob
│   └── uid=alice
│
└── ou=groups
    ├── cn=SSH Users
    │   └── Member: Bob
    │
    └── cn=Desktop Users
        └── Member: Alice
```

The LDAP directory separates employee identities
from target machine accounts.

### 4. PostgreSQL

PostgreSQL provides persistent storage for Apache
Guacamole.

It stores:

- Gateway user and group records.
- Remote connection definitions.
- Connection parameters.
- User and group permissions.
- Connection history.
- User authentication history.

The database is initialized using the official
Guacamole PostgreSQL schema.

A dedicated database application account is used
instead of connecting Guacamole through the
PostgreSQL administrator account.

### 5. Ubuntu SSH Servers

Two independent SSH servers are created using a
single reusable Docker image.

| Property | SSH Server 1 | SSH Server 2 |
|---|---|---|
| Service Name | linux-server-1 | linux-server-2 |
| Operating System | Ubuntu 24.04 | Ubuntu 24.04 |
| Protocol | SSH | SSH |
| Internal Port | 22 | 22 |
| Target Account | ssh_npa | ssh_npa |
| Network | ssh1-network | ssh2-network |
| Credentials | Independent | Independent |

Both servers share the same image but maintain
independent container filesystems, runtime
credentials and network configurations.

SSH host keys are generated during container
initialization rather than embedded in the image.

### 6. Ubuntu RDP Desktop

The graphical desktop provides browser-based
remote desktop access through Guacamole.

| Property | Configuration |
|---|---|
| Service Name | linux-desktop |
| Operating System | Ubuntu 24.04 |
| Desktop Environment | XFCE |
| Remote Desktop Server | XRDP |
| Display Server | Xorg |
| Internal Port | 3389 |
| Target Account | rdp_npa |
| Network | rdp-network |
| Transport Security | TLS |

XFCE was selected because it provides a lightweight
graphical environment suitable for containerized
remote desktop access.

---

## Authentication and Authorization

### Centralized Authentication

Employees authenticate using their individual
LDAP credentials.

Guacamole delegates employee authentication to
OpenLDAP and retrieves the corresponding group
membership information.

### Role-Based Access Control

LDAP groups are mapped to corresponding
PostgreSQL-backed Guacamole user groups.

Connection permissions are assigned at the group
level rather than individually to each employee.

| Employee | LDAP Group | SSH Server 1 | SSH Server 2 | RDP Desktop |
|---|---|---|---|---|
| Bob | SSH Users | Allowed | Allowed | Denied |
| Alice | Desktop Users | Denied | Denied | Allowed |

Employees can access only the connections
authorized for their group memberships.

### Non-Personal Account Integration

Employee identities and target machine identities
are intentionally separated.

| Gateway Identity | Target Resource | Target Account |
|---|---|---|
| Bob | Linux SSH Server 1 | ssh_npa |
| Bob | Linux SSH Server 2 | ssh_npa |
| Alice | Linux RDP Desktop | rdp_npa |

Employees authenticate to the gateway using their
personal LDAP accounts.

Guacamole establishes remote connections using
preconfigured NPA credentials.

Employees are not required to manually enter
target machine passwords when initiating their
configured connections.

Each target machine maintains independent
credentials, even when the same account name
is used.

### Dynamic Authorization

Employee access can be modified centrally through
LDAP group membership changes.

Adding or removing a user from an authorization
group updates their available Guacamole connections
upon fresh authentication.

This behavior was verified by temporarily granting
Bob desktop access through LDAP and subsequently
revoking it.

No individual Guacamole permission changes or
service restarts were required.

---

## Network Architecture

The infrastructure uses dedicated Docker bridge
networks to separate application components and
remote target machines.

```mermaid
flowchart LR
    USER["Employee Browser"]
    WEB["Guacamole"]
    LDAP["OpenLDAP"]
    DB["PostgreSQL"]
    PROXY["Guacd"]
    S1["SSH Server 1"]
    S2["SSH Server 2"]
    RDP["RDP Desktop"]

    USER -->|localhost:8080| WEB
    WEB <-->|ldap-network| LDAP
    WEB <-->|db-network| DB
    WEB <-->|guac-network| PROXY
    PROXY -->|ssh1-network| S1
    PROXY -->|ssh2-network| S2
    PROXY -->|rdp-network| RDP
```

### Network Segmentation

| Network | Connected Components | Type |
|---|---|---|
| frontend-network | Guacamole | Bridge |
| ldap-network | Guacamole, OpenLDAP | Internal |
| db-network | Guacamole, PostgreSQL | Internal |
| guac-network | Guacamole, Guacd | Internal |
| ssh1-network | Guacd, SSH Server 1 | Internal |
| ssh2-network | Guacd, SSH Server 2 | Internal |
| rdp-network | Guacd, RDP Desktop | Internal |

### Port Configuration

| Service | Internal Port | Host Exposure |
|---|---|---|
| Apache Guacamole | 8080 | 127.0.0.1:8080 |
| Guacd | 4822 | Not Published |
| OpenLDAP | 389 | Not Published |
| PostgreSQL | 5432 | Not Published |
| SSH Server 1 | 22 | Not Published |
| SSH Server 2 | 22 | Not Published |
| RDP Desktop | 3389 | Not Published |

Only the Guacamole web interface is published
to the host.

Remote target machines and backend services are
not directly exposed through published host ports.

This design reduces unnecessary network exposure
and restricts direct communication between target
machines.

---

## Getting Started

### Prerequisites

- Docker Desktop or Docker Engine.
- Docker Compose V2.
- Git.
- A modern web browser.
- Sufficient system resources to run seven containers.

The project was developed and verified using
Docker Desktop on Windows with a Linux container
environment.

### 1. Clone the Repository

```bash
git clone https://github.com/PrateekPsingh/SSH-RDP-Gateway.git
cd SSH-RDP-Gateway
```

### 2. Configure Environment Variables

For Windows PowerShell:

```powershell
Copy-Item .env.example .env
```

For Linux:

```bash
cp .env.example .env
```

Populate the `.env` file with strong, independent
passwords.

| Variable | Purpose |
|---|---|
| LDAP_ADMIN_PASSWORD | OpenLDAP administrator credentials. |
| BOB_PASSWORD | Bob's LDAP account password. |
| ALICE_PASSWORD | Alice's LDAP account password. |
| DB_ADMIN_PASSWORD | PostgreSQL administrator password. |
| GUAC_DB_PASSWORD | Guacamole database application password. |
| SSH1_NPA_PASSWORD | SSH Server 1 NPA password. |
| SSH2_NPA_PASSWORD | SSH Server 2 NPA password. |
| RDP_NPA_PASSWORD | RDP Desktop NPA password. |

Never commit the populated `.env` file to Git.

### 3. Validate Docker Compose Configuration

```bash
docker compose config -q
```

### 4. Start the Infrastructure

```bash
docker compose up -d --build
```

Verify container status:

```bash
docker compose ps
```

View service logs when required:

```bash
docker compose logs --tail=50
```

### 5. Initial Application Configuration

Docker Compose provisions the infrastructure
components and initializes the database schema.

The initial application configuration is performed
manually using LDAP utilities, PostgreSQL and the
Guacamole administration interface.

The initial provisioning includes:

- Importing LDAP users and groups from
  `ldap/groups.ldif`.
- Configuring employee passwords and LDAP
  group discovery permissions.
- Creating the restricted PostgreSQL application
  account and granting database permissions.
- Configuring the three remote connections
  in Apache Guacamole.
- Creating corresponding Guacamole authorization
  groups and assigning connection permissions.

The `.env` file provides the credential values
used during provisioning. LDAP employee passwords
and the PostgreSQL application account require
initial manual configuration.

Persistent volumes retain LDAP and PostgreSQL
configuration after provisioning.

### 6. Access Apache Guacamole

Open the following URL in a web browser:

```text
http://localhost:8080/guacamole/
```

For a newly initialized Guacamole database, the
default administrator credentials are:

```text
Username: guacadmin
Password: guacadmin
```

Change the default administrator password
immediately after the first login.

### Remote Connection Configuration

| Connection Name | Protocol | Hostname | Port | Username |
|---|---|---|---|---|
| Linux SSH Server 1 | SSH | linux-server-1 | 22 | ssh_npa |
| Linux SSH Server 2 | SSH | linux-server-2 | 22 | ssh_npa |
| Linux RDP Desktop | RDP | linux-desktop | 3389 | rdp_npa |

Each connection uses its corresponding NPA
password from the local environment configuration.

### Stop the Infrastructure

```bash
docker compose down
```

Restart the infrastructure:

```bash
docker compose up -d
```

The named volumes preserve LDAP directory data,
LDAP configuration and PostgreSQL data.

Avoid using `docker compose down -v` unless
intentionally resetting the persistent
infrastructure state.

---

## Connection History and Auditing

Apache Guacamole provides centralized
session-level auditing through PostgreSQL.

Although remote sessions use shared NPA accounts,
connection records are associated with the
individual authenticated gateway user.

Recorded information includes:

- Employee username.
- Remote connection name.
- Client address recorded by Guacamole.
- Session start timestamp.
- Session end timestamp.
- Session duration.

Administrators can review connection history
through the Guacamole administration interface.

### Database Verification

Connection history is stored in the
`guacamole_connection_history` table.

Example query:

```sql
SELECT
    username,
    connection_name,
    start_date,
    end_date,
    end_date - start_date AS duration
FROM guacamole_connection_history
ORDER BY start_date DESC;
```

Historical connection records remain available
after LDAP group membership changes and
permission revocation.

This provides individual session-level
accountability despite the use of shared
target machine accounts.

---

## Security Implementation

### Network Security

- Dedicated internal Docker networks.
- Separate networks for remote target machines.
- No published SSH, RDP, LDAP or database ports.
- Guacamole web access restricted to localhost.
- Reduced unnecessary communication between
  infrastructure components.

### Authentication and Authorization

- Centralized LDAP authentication.
- Group-based connection permissions.
- Separation of personal and target identities.
- Independent target machine credentials.
- Restricted PostgreSQL application account.

### SSH Security

- Direct root SSH login disabled.
- SSH authentication restricted to the NPA account.
- SSH forwarding disabled.
- Runtime generation of SSH host keys.
- Independent credentials for each SSH target.

### RDP Security

- Root login disabled.
- RDP access restricted to the designated
  local user group.
- TLS-based RDP communication.
- Restricted non-personal account.
- Runtime generation of TLS certificates.

### Credential Management

- Credentials separated from source code.
- Runtime environment variable configuration.
- Actual `.env` file excluded from Git.
- No hardcoded target passwords in Dockerfiles.
- Independent credentials across services.

### Auditing

- Employee-specific connection history.
- Session start and end timestamps.
- Persistent PostgreSQL audit records.
- Administrator-accessible connection history.

---

## Verification

The infrastructure was verified through
individual component testing and end-to-end
integration testing.

| Verification | Result |
|---|---|
| Infrastructure deployment | Successful |
| SSH Server 1 connectivity | Successful |
| SSH Server 2 connectivity | Successful |
| XFCE remote desktop connectivity | Successful |
| LDAP employee authentication | Successful |
| LDAP group discovery | Successful |
| Bob's SSH-only authorization | Successful |
| Alice's RDP-only authorization | Successful |
| NPA-based remote connections | Successful |
| Dynamic LDAP access provisioning | Successful |
| Dynamic LDAP access revocation | Successful |
| Connection history verification | Successful |
| PostgreSQL audit record verification | Successful |
| Target network isolation checks | Successful |
| Credential exclusion from Git | Successful |

---

## Design Decisions

| Decision | Rationale |
|---|---|
| Containerized infrastructure | Provides a self-contained environment without external servers. |
| Reusable SSH image | Avoids duplicate image definitions and simplifies maintenance. |
| Apache Guacamole | Provides SSH and RDP access through a single browser-based interface. |
| OpenLDAP | Centralizes employee identities and group memberships. |
| PostgreSQL | Provides persistent connection, permission and audit storage. |
| Non-Personal Accounts | Separates employee authentication from target authentication. |
| Dedicated target networks | Reduces lateral movement and unnecessary service communication. |
| XFCE desktop | Provides a lightweight graphical environment. |
| Environment-based credentials | Separates sensitive configuration from source code. |
| Built-in connection auditing | Avoids unnecessary custom logging infrastructure. |

---

## Project Limitations

This project is designed as a functional local
proof of concept rather than a production-ready
privileged access management platform.

The following considerations would need to be
addressed before production deployment:

- Trusted HTTPS certificates for the web gateway.
- Encrypted LDAP communication.
- A maintained and supported OpenLDAP image.
- Trusted RDP certificate validation.
- SSH host key verification in Guacamole.
- Production-grade secrets management.
- Automated initial identity and connection
  provisioning.
- Protected external audit storage.
- Immediate active-session revocation policies.
- Command-level and graphical session recording,
  where required.

The current implementation provides session-level
auditing rather than complete activity recording.

Credentials are maintained locally through
environment configuration and stored connection
parameters. This is suitable for the demonstration
environment but requires stronger protection
in production.

---

## Documentation

Detailed infrastructure design, authentication
flow, network architecture and component
implementation are available in:

[Architecture Documentation](docs/architecture.md)

---

## Author

**Prateek Pratap Singh**

GitHub: [PrateekPsingh](https://github.com/PrateekPsingh)