# Disk Alerts and Automatic Clean-up for CI Runners and Servers

A DevOps lab project to monitor disk usage, send alerts before filesystems become full, and safely automate cleanup on CI runners.

## Project Objectives

- Monitor Linux filesystem usage using Prometheus and Node Exporter.
- Trigger warning alerts above 80% disk usage.
- Trigger critical alerts above 90% disk usage.
- Predict filesystem exhaustion within 24 hours using Prometheus `predict_linear()`.
- Send notifications to Mattermost through Alertmanager.
- Automate safe cleanup of old Docker build cache and unused images.

## Lab Architecture

| Machine | Role | IP |
|---|---|---|
| Main Ubuntu VM | Prometheus, Alertmanager and monitoring stack | 192.168.222.129 |
| CI Runner VM | Docker, GitHub Actions runner and Node Exporter | 192.168.222.132 |
| Nomad Client VM | Nomad client and disk inventory | 192.168.222.133 |

All machines are personal VMware lab VMs.

## Monitoring Stack

- Prometheus — collects and evaluates metrics.
- Node Exporter — exposes Linux filesystem metrics.
- Alertmanager — handles and routes alerts.
- Mattermost — receives alert notifications.

## Disk Alert Rules

| Alert | Condition |
|---|---|
| DiskSpaceWarning | Disk usage above 80% for 5 minutes |
| DiskSpaceCritical | Disk usage above 90% for 5 minutes |
| DiskSpacePredictedFull | Filesystem predicted to run out of space within 24 hours |

The Prometheus rule file is:

`prometheus/alerts/disk-alerts.yml`

Rules have been validated using `promtool check rules`.

## Disk Inventory

Week 1 inventory covers both the CI Runner and Nomad Client.

See [Week 1 Disk Inventory](docs/disk-inventory.md) for measured disk usage, directory breakdowns and cleanup safety decisions.

## Alert Notification Test

A synthetic test notification was successfully delivered to the Mattermost `devops-alerts` channel through Alertmanager.

The actual disk alerts remain inactive while disk usage is below the configured thresholds.

## Cleanup Safety

Planned cleanup targets:

- Old Docker build cache.
- Unused Docker images older than the configured retention period.

Protected data:

- Docker volumes must never be pruned.
- Active containers and required images must be preserved.
- GitHub Actions runner binaries and dependencies must not be deleted.
- Snap seed packages must not be manually removed.

## Project Progress

- [x] Lab VM setup.
- [x] CI Runner Node Exporter installation.
- [x] Prometheus scraping of CI Runner metrics.
- [x] 80% warning, 90% critical and 24-hour prediction rules.
- [x] Prometheus rule validation.
- [x] Mattermost notification pipeline test.
- [x] Week 1 disk inventory for both VMs.
- [ ] Scheduled Docker cleanup implementation.
- [ ] Cleanup test proving volumes are preserved.
- [ ] Disk alert break/fix demonstration.
- [ ] Final runbook and reproducible setup instructions.

## Repository Structure

```text
disk-alerts-auto-cleanup/
├── docs/
│   └── disk-inventory.md
├── prometheus/
│   └── alerts/
│       └── disk-alerts.yml
├── README.md
└── WEEK1-PLAN.md
```
