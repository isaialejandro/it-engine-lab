# role-sysadmin

> Keeps hosts correct, secure and recoverable, and leaves a manual for every change: Linux, Windows Server, macOS, networking, backups and MicroK8s on a host.

Commands: `/role-sysadmin` (workspace) · `/it-engine-lab:role-sysadmin` (plugin) · Type: role

## What it does

It gives Claude the system administrator's way of working on a server, VM or workstation. It inspects a host before changing it, makes each change reversible, verifies the result and writes the steps down. It covers software installation, users and sudo, firewalls, storage and backups, systemd services, patching, MicroK8s or k3s on a host, and broken packages or boots.

## Why it exists

Hosts drift. A change made by hand and never written down cannot be repeated, audited or undone, and a fix can work once and break at the next rebuild. The role's rule is simple: inspect, plan a rollback, change one thing, verify, record. It follows the harness evidence rule (Constitution Art. I).

## When it runs

- **Automatically** for requests such as "install and configure PostgreSQL on this VM", "the service won't start after the upgrade", or "harden this Ubuntu host".
- **On demand** with `/role-sysadmin`.
- **In the protocol**: outside the phases. A phase 5 task can name it, and the `implementer` loads it then.

Role skills are mostly loaded by the router or passed to the implementer for a task. They can also be invoked directly.

## How it works

1. Inspect first with read-only commands: OS version, services, disk and memory, open ports, package state, recent errors.
2. Plan the change with a rollback: copy each config file with a dated name, snapshot the VM where possible, write down the exact commands.
3. Change one thing at a time and verify after each step (`sshd -t`, `nginx -t`, `visudo -c`, `systemctl is-active`, a port check).
4. Ask before anything with reach beyond the task: production restarts, firewall changes, package upgrades and user changes need confirmation. `sudo` always prompts.
5. Write the procedure as a numbered manual with expected output, a troubleshooting table and a rollback, using the `runbook` skill.
6. When a task has been done by hand twice, move it into code (Ansible or cloud-init) kept in the repository.

The baseline: named users, SSH keys only, root login off, default-deny firewall, unattended security updates, secrets in files readable only by their owner. Windows and macOS follow the same discipline with PowerShell or zsh and Group Policy or MDM.

Verification standard: the service is healthy (`systemctl is-active`, port open, health endpoint), the configuration validates, a restore was tested, and the service survives a reboot.

## What it produces

- Host state before and after each change, and the configuration under version control.
- A tested backup and restore procedure, an installation manual with troubleshooting, and hardening checklist results.

The skill does not set output paths; manuals go where the task says.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | None names it directly. See *When it runs*. |
| Other skills | Cloud resources to `role-sysops`; clusters at scale to `role-sre` or `role-devops`; security findings to `role-devsecops`. `runbook` builds the manuals. |
| Sub-agents | None names it. `implementer` loads it for host tasks. |
| Hooks, rules, templates | `.claude/rules/shell.md` applies to scripts written here (`set -euo pipefail`, shellcheck clean, `bash -n` before running). The critical-action gate asks before production-looking changes. |

## Cost

- **Always loaded:** about 120 tokens (its description).
- **When used:** about 900 tokens for `SKILL.md`, plus `linux-hardening.md` (about 590) for hardening and patching, and `host-operations.md` (about 725) for inspection, services, storage and MicroK8s.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-sysadmin/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-sysadmin/references/linux-hardening.md` | hardening checklist, sshd and sudo baselines, patching, Windows and macOS baselines |
| `.claude/skills/role-sysadmin/references/host-operations.md` | inspection commands, systemd, storage and backups, networking, troubleshooting, MicroK8s notes |

## How to check it works

Ask: "Our Ubuntu VM's nginx fails to start after an apt upgrade. Find out why without losing the config." A good answer starts with read-only checks (`systemctl status`, `journalctl`, `nginx -t`), copies `/etc/nginx` with a dated name before any change, makes one change, verifies with `nginx -t`, `systemctl is-active` and a port check, and ends with a numbered manual and a rollback. No eval in `evals/` exercises this role yet.

## Maintenance

Keep in sync: the hand-off list with `CLAUDE.md`'s role table, and the script rules with `.claude/rules/shell.md`.

Facts that expire: package and service names, distribution tools (ufw, nftables, netplan), sshd and sysctl options, and MicroK8s channel names (`1.xx/stable` is a placeholder). No last-verified date is recorded.
