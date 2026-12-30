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

The actual disk alerts remain inactive while disk usage is below the configured thresholds. A real disk threshold-crossing demonstration is still pending.

## Automated Docker Cleanup

The cleanup automation runs on the CI Runner VM.

- Script: `scripts/ci-docker-cleanup.sh`
- Systemd service: `systemd/ci-docker-cleanup.service`
- Systemd timer: `systemd/ci-docker-cleanup.timer`
- Schedule: Daily at 03:30, with up to 15 minutes randomized delay.
- Retention: 168 hours (7 days).

The script removes:
- Docker build cache older than 7 days.
- Unused Docker images older than 7 days.

Safety controls:
- Docker volumes are never targeted.
- Active containers and their required images are preserved.
- A file lock prevents overlapping cleanup executions.
- Cleanup output is logged to `/var/log/ci-docker-cleanup.log`.
- The script exits with an error if the Docker daemon is unavailable.

### Deployment on the CI Runner

Install the files at the following locations:

- `scripts/ci-docker-cleanup.sh` → `/usr/local/sbin/ci-docker-cleanup.sh`
- `systemd/ci-docker-cleanup.service` → `/etc/systemd/system/ci-docker-cleanup.service`
- `systemd/ci-docker-cleanup.timer` → `/etc/systemd/system/ci-docker-cleanup.timer`

Then run:

```bash
sudo chmod 750 /usr/local/sbin/ci-docker-cleanup.sh
sudo systemctl daemon-reload
sudo systemctl enable --now ci-docker-cleanup.timer

```

Verify the schedule:

```bash
systemctl list-timers --all | grep ci-docker-cleanup
```

Run a manual test on the CI Runner VM:

```bash
sudo systemctl start ci-docker-cleanup.service
sudo systemctl status ci-docker-cleanup.service --no-pager
sudo tail -40 /var/log/ci-docker-cleanup.log
```

### Cleanup Safety Test Evidence

The cleanup script was executed manually and through the systemd service on the CI Runner VM.

| Test | Result |
|---|---|
| Script syntax validation | Passed |
| Docker daemon availability | Passed |
| Manual cleanup execution | Passed |
| Systemd service execution | Passed |
| Daily timer enabled and active | Passed |
| Test volume preservation | Passed |
| Cleanup log verification | Passed |

A Docker volume named `cleanup-safety-test` was created before running the cleanup service. It remained present after cleanup.

The test reclaimed 0B because no eligible old build cache or unused images were available. Disk usage remained at 39%.

## Project Progress

- [x] Lab VM setup.
- [x] CI Runner Node Exporter installation.
- [x] Prometheus scraping of CI Runner metrics.
- [x] 80% warning, 90% critical and 24-hour prediction rules.
- [x] Prometheus rule validation.
- [x] Mattermost notification pipeline test.
- [x] Week 1 disk inventory for both VMs.
- [x] Scheduled Docker cleanup implementation.
- [x] Cleanup test proving volumes are preserved.
- [ ] Disk alert break/fix demonstration.
- [ ] Final runbook and reproducible setup instructions.
- [ ] Pull request and final project review.

## Repository Structure

```text
disk-alerts-auto-cleanup/
├── docs/
│   └── disk-inventory.md
├── prometheus/
│   └── alerts/
│       └── disk-alerts.yml
├── scripts/
│   └── ci-docker-cleanup.sh
├── systemd/
│   ├── ci-docker-cleanup.service
│   └── ci-docker-cleanup.timer
├── README.md
└── WEEK1-PLAN.md
```
