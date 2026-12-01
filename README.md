# basic-setup

**A simple, interactive Linux server provisioning and hardening toolkit written entirely in Bash.**

![License](https://img.shields.io/badge/license-MIT-blue)
![Language](https://img.shields.io/badge/language-Bash-4EAA25?logo=gnubash&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Linux-FCC624?logo=linux&logoColor=black)
![Status](https://img.shields.io/badge/status-in%20development-orange)

## Overview

`basic-setup` aims to simplify the initial configuration of newly installed Linux servers by automating repetitive administration, software installation, and security hardening tasks through a single interactive command-line interface.

Instead of manually updating packages, configuring SSH, managing firewall rules, and installing commonly used software, `basic-setup` brings these tasks together into one modular, configurable toolkit.

The goal is to make server provisioning faster, safer, and more consistent without taking control away from the system administrator.

> [!IMPORTANT]
> This project is currently under active development. The features described below represent the planned functionality and may not yet be implemented. Do not use unfinished versions on production systems.

## Planned Features

### System Configuration

- Automatic Linux distribution and architecture detection.
- System package updates and upgrades.
- Installation of essential administration utilities.
- Hostname, timezone, locale, and time synchronization configuration.
- Optional creation of a non-root administrator account.
- Automatic security updates.
- Detection of unnecessary services.

### SSH Configuration

- Custom SSH port configuration.
- Configurable root login policies:
  - Allow root login.
  - Allow root login using public keys only.
  - Disable root login entirely.
- Configurable password authentication.
- Public key authentication.
- Configurable authentication attempts and login grace periods.
- Configurable SSH forwarding options.
- SSH configuration validation before applying changes.
- SSH lockout prevention and configuration recovery.

SSH public keys can be imported through:

- Direct text input.
- An HTTPS URL.
- A GitHub username.
- Existing authorized keys.

### Security Hardening

- Interactive firewall configuration.
- Default-deny incoming traffic policies.
- Configurable allowed ports and services.
- Fail2ban installation and configuration.
- Conservative kernel security hardening.
- AppArmor and SELinux status verification.
- Sensitive file permission auditing.
- Network and listening port auditing.
- Optional system auditing.
- Security configuration reports.

Security measures are designed to remain configurable rather than enforcing a single policy on every server.

### Software Installer

An interactive, categorized software installer for commonly used Linux server applications.

| Category | Planned software |
| --- | --- |
| Containers | Docker, Docker Compose, Podman, Portainer |
| Web Servers | Nginx, Apache, Caddy, Traefik |
| Databases | PostgreSQL, MariaDB, Redis, Valkey, MongoDB |
| Networking | WireGuard, Tailscale, Cloudflared |
| Monitoring | Grafana, Prometheus, Netdata |
| Security | Fail2ban, CrowdSec, Lynis, Auditd |
| Development | Git, Node.js, Bun, Python, Rust, Go |
| Administration | htop, btop, tmux, Neovim, ncdu, rsync |
| Backups | Restic |

Software availability will depend on the selected Linux distribution and its supported package repositories.

### Advanced Functionality

- Interactive terminal user interface.
- Individual, independently executable modules.
- Idempotent configuration changes.
- Dry-run mode.
- Unattended provisioning.
- Reusable configuration profiles.
- Configuration backups and rollback.
- Interrupted installation recovery.
- Detailed execution logs.
- Post-installation verification.
- Security auditing.

## Supported Distributions

The initial development focus is on Debian-based Linux distributions. Additional distributions are planned for future releases.

| Distribution | Package Manager | Status |
| --- | --- | --- |
| Debian | APT | Initial target |
| Ubuntu | APT | Initial target |
| Fedora | DNF | Planned |
| Rocky Linux | DNF | Planned |
| AlmaLinux | DNF | Planned |
| Arch Linux | Pacman | Planned |
| Alpine Linux | APK | Planned |

Specific supported distribution versions will be documented once implementation and compatibility testing are complete.

## Installation

Installation instructions will be provided once the first usable version is released.

The project is intended to support both standalone execution and installation as a globally accessible command-line utility.

## Planned CLI

The following commands illustrate the intended command-line interface. They are not yet guaranteed to be available.

| Command | Description |
| --- | --- |
| `basic-setup` | Open the interactive main menu |
| `basic-setup setup` | Start the complete setup wizard |
| `basic-setup update` | Update system packages |
| `basic-setup ssh` | Configure and harden SSH |
| `basic-setup firewall` | Configure the system firewall |
| `basic-setup harden` | Apply system security configurations |
| `basic-setup install` | Open the software installer |
| `basic-setup install docker nginx` | Install selected applications |
| `basic-setup audit` | Perform a system security audit |
| `basic-setup rollback` | Restore backed-up configurations |
| `basic-setup setup --dry-run` | Preview provisioning changes |
| `basic-setup setup --config server.conf` | Run using a configuration file |
| `basic-setup --help` | Display available commands |

## Design Principles

- **Security by default:** Provide sensible security defaults without unnecessarily restricting administrators.
- **User control:** Allow administrators to customize or skip potentially disruptive changes.
- **Idempotency:** Repeated executions should not introduce duplicate configurations or unintended changes.
- **Reliability:** Validate configurations before applying them and verify changes afterward.
- **Transparency:** Clearly communicate which packages, services, and system settings are being modified.
- **Recoverability:** Preserve previous configurations wherever practical and provide recovery mechanisms.
- **Minimal dependencies:** Prefer native Bash and standard Linux utilities.
- **Modularity:** Keep functionality separated into maintainable and independently testable components.

## Development Roadmap

- [x] Phase 0 — Project foundation and development tooling
- [x] Phase 1 — Core engine and interactive terminal interface
- [ ] Phase 2 — System provisioning and package management
- [ ] Phase 3 — SSH configuration and hardening
- [ ] Phase 4 — Firewall and system security
- [ ] Phase 5 — Interactive software installer
- [ ] Phase 6 — Configuration profiles and unattended provisioning
- [ ] Phase 7 — Security auditing, backups, rollback, and recovery
- [ ] Phase 8 — Integration testing, documentation, and stable release
- [ ] Phase 9 — Extended Linux distribution support

## Development

`basic-setup` is designed to be implemented entirely in Bash, with a modular architecture and minimal external dependencies.

The planned development toolchain includes:

- **Bash** — Core implementation.
- **ShellCheck** — Static analysis.
- **shfmt** — Consistent shell script formatting.
- **Bats** — Automated testing.
- **GitHub Actions** — Continuous integration.
- **Virtual machines** — Distribution compatibility and integration testing.

## Security

`basic-setup` is intended to modify sensitive system configurations and will require elevated privileges for most provisioning operations.

Before running the toolkit:

- Review the source code and intended configuration changes.
- Ensure you have a backup or snapshot of the server.
- Ensure you have an alternative method of accessing the server.
- Test new releases in a disposable environment before production use.

While `basic-setup` aims to improve server security, it cannot guarantee protection against all vulnerabilities, attacks, or configuration errors. It is not a replacement for ongoing system maintenance and proper security practices.

If you discover a security vulnerability, please report it privately through GitHub rather than publicly disclosing exploitable details.

## Contributing

Contributions, suggestions, and bug reports are welcome.

If you would like to contribute:

1. Fork the repository.
2. Create a branch for your changes.
3. Implement and test your changes.
4. Ensure your scripts follow the project's formatting and linting standards.
5. Submit a pull request.

For larger architectural changes or new features, please open an issue before beginning implementation.

## Hack Club

This project was created as part of [Bashed](https://bashed.hackclub.com/), a [Hack Club](https://hackclub.com/) program focused on building projects using shell scripting.

`basic-setup` is intended to remain an independent, open-source project with practical applications beyond the program.

## License

This project is licensed under the [MIT License](LICENSE).

---

**Built with Bash. Designed for Linux. Made for system administrators.**
