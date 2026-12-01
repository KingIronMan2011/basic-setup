# Architecture

## Overview

basic-setup is a modular Linux server provisioning and hardening toolkit written entirely in Bash.

The architecture separates application logic, distribution-specific implementations, system configuration modules, and software installers.

## Components

### Application Entry Point

`basic-setup.sh` is responsible for:

- Application initialization.
- Loading required libraries.
- Command-line argument processing.
- Command dispatching.
- Application lifecycle management.

The entry point should contain minimal business logic.

### Core Libraries

The `lib/` directory contains reusable functionality shared across the application.

Responsibilities include:

- Application constants.
- Logging.
- Input validation.
- Terminal interfaces.
- Configuration parsing.
- Error handling.
- Backup and rollback management.

Libraries must not perform system modifications merely by being loaded.

### System Modules

The `modules/` directory contains individual provisioning and hardening operations.

Planned modules include system updates, user management, SSH configuration, firewall management, automatic updates, kernel hardening, and security auditing.

Each module should be independently executable through the main application.

### Distribution Adapters

The `distros/` directory contains distribution-specific implementations.

Distribution adapters provide a consistent interface for package management, service management, repository configuration, and distribution-specific behavior.

System modules should use distribution adapters rather than directly implementing package-manager-specific operations wherever possible.

### Software Installers

The `installers/` directory contains individual application installation implementations.

Each installer should support dependency validation, installation detection, package installation, and post-installation verification.

### Configuration

The `config/` directory contains application configuration defaults.

User-provided configuration must be parsed as data and validated before use. Configuration files must not be executed as shell scripts.

### Testing

The `tests/` directory contains automated Bats tests.

Unit tests should avoid modifying the host system. Integration tests involving privileged operations must run in disposable environments.

## Terminal User Interface

The terminal user interface is implemented using native Bash and ANSI escape sequences without requiring external TUI libraries.

The TUI library provides:

- Terminal capability detection.
- ANSI styling and color management.
- Keyboard input normalization.
- Single-selection and multi-selection menus.
- Text input with default values.
- Confirmation prompts.
- Cancellation handling.

Interactive operations require an appropriate terminal. Noninteractive commands must not depend on the terminal user interface.

Color output can be disabled through the NO_COLOR environment variable.

## System Detection

System information is collected through standard Linux interfaces and utilities, including os-release, uname, and procfs.

Distribution detection must remain separate from distribution-specific provisioning logic.

System metadata must be treated as data rather than executable shell code.

## Logging

Application logging uses structured messages containing UTC timestamps and severity levels.

Supported severity levels are DEBUG, INFO, SUCCESS, WARN, and ERROR.

Log output is written to stderr to keep stdout available for function results and command output.

Debug logging can be enabled through the BASIC_SETUP_DEBUG environment variable.

Sensitive information must never be included in log messages.

## Engineering Principles

### Idempotency

Repeated execution should not introduce duplicate configuration entries, unnecessary changes, or inconsistent system states.

### Validation

All external inputs must be validated before being used in privileged operations.

Commands must use correctly quoted arguments. Arbitrary command construction using eval should be avoided.

### Privilege Management

Elevated privileges should only be required for operations that actually need them.

### Safe Configuration Changes

Before applying sensitive configuration changes, modules should:

1. Validate the existing system state.
2. Generate the intended configuration.
3. Back up affected configuration files.
4. Validate the proposed configuration.
5. Apply the changes.
6. Verify the resulting system state.
7. Restore the previous configuration if verification fails, where practical.

### SSH Lockout Prevention

SSH configuration changes must preserve a viable administrative access method.

Changes to authentication policies, listening ports, and firewall rules must be coordinated and verified before previous access methods are removed.

### Error Handling

Functions should return meaningful exit codes.

Recoverable errors should be handled explicitly. Unrecoverable errors should stop the affected operation and provide actionable information.

### Logging

Logs should record relevant operations, warnings, failures, and verification results.

Passwords, private keys, access tokens, and other sensitive information must not be written to logs.

### Dry-Run Mode

Dry-run operations must not modify system files, install packages, change services, or otherwise alter the system state.

## Coding Conventions

- Use Bash 4.4 or newer.
- Use four-space indentation.
- Use snake_case for function names and local variables.
- Use uppercase names for global constants.
- Quote variable expansions unless intentionally performing word splitting.
- Prefer arrays over dynamically constructed command strings.
- Use explicit function return values.
- Keep functions focused on a single responsibility.
- Avoid unnecessary external dependencies.
- Use ShellCheck and shfmt consistently.

## Development Workflow

Before submitting changes, run:

    make format
    make check

All quality checks and automated tests should pass before changes are merged.
