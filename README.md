# Disk Alerts and Automatic Clean-up for CI Runners and Servers

A DevOps lab project to monitor disk usage, send alerts before filesystems become full, and safely automate cleanup on CI runners and servers.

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

---

## Week 1 – Disk Inventory and Baseline

### Objectives
- Set up the lab environment.
- Identify disk usage on the CI Runner and Nomad Client.
- Inspect directories consuming filesystem space.
- Identify safe cleanup opportunities.

### Implementation
- Prepared the Ubuntu lab VMs.
- Collected filesystem usage information using Linux commands.
- Inspected directory-level disk consumption.
- Documented cleanup opportunities and safety considerations.

### Documentation

See [Week 1 Disk Inventory](docs/disk-inventory.md) for measured disk usage, directory breakdowns and cleanup safety decisions.

---

## Week 2 – Prometheus Monitoring and Disk Alerts

### Objectives
- Monitor filesystem metrics from the CI Runner.
- Configure Prometheus to collect disk metrics.
- Create disk usage and prediction alert rules.
- Test the notification pipeline.

### Implementation
- Installed Node Exporter on the CI Runner VM.
- Configured Prometheus to scrape Node Exporter metrics on port 9100.
- Created Prometheus alert rules for disk usage.
- Configured Alertmanager to route notifications to Mattermost.

### Monitoring Stack

- Prometheus — collects and evaluates metrics.
- Node Exporter — exposes Linux filesystem metrics.
- Alertmanager — handles and routes alerts.
- Mattermost — receives alert notifications.

### Disk Alert Rules

| Alert | Condition |
|---|---|
| DiskSpaceWarning | Disk usage above 80% for 5 minutes |
| DiskSpaceCritical | Disk usage above 90% for 5 minutes |
| DiskSpacePredictedFull | Filesystem predicted to run out of space within 24 hours |

The Prometheus rule file is:

`prometheus/alerts/disk-alerts.yml`

### Validation and Testing
- Validated the alert rules using `promtool check rules`.
- Successfully tested a synthetic notification through Alertmanager.
- Confirmed delivery to the Mattermost `devops-alerts` channel.

**Current limitation:** A real disk threshold-crossing demonstration is still pending. The synthetic notification test does not represent a real disk alert.

---

## Week 3 – Automated Docker Cleanup

### Objectives
- Automate cleanup of unnecessary Docker resources.
- Prevent overlapping cleanup executions.
- Preserve Docker volumes and active workloads.
- Schedule cleanup using systemd.

### Implementation

Created the following files:

- Script: `scripts/ci-docker-cleanup.sh`
- Systemd service: `systemd/ci-docker-cleanup.service`
- Systemd timer: `systemd/ci-docker-cleanup.timer`

### Cleanup Policy

| Setting | Configuration |
|---|---|
| Schedule | Daily at 03:30 |
| Randomized delay | Up to 15 minutes |
| Retention period | 168 hours (7 days) |
| Build cache | Remove cache older than 7 days |
| Docker images | Remove unused images older than 7 days |

### Safety Controls

- Docker volumes are never targeted.
- Active containers and their required images are preserved.
- A file lock prevents overlapping cleanup executions.
- Cleanup output is logged to `/var/log/ci-docker-cleanup.log`.
- The script exits with an error if the Docker daemon is unavailable.
- The script uses targeted Docker prune commands instead of `docker system prune`.

### Deployment on the CI Runner

Install the files at the following locations:

- `scripts/ci-docker-cleanup.sh` → `/usr/local/sbin/ci-docker-cleanup.sh`
- `systemd/ci-docker-cleanup.service` → `/etc/systemd/system/ci-docker-cleanup.service`
- `systemd/ci-docker-cleanup.timer` → `/etc/systemd/system/ci-docker-cleanup.timer`

Run the following commands on the CI Runner VM:

```bash
sudo chmod 750 /usr/local/sbin/ci-docker-cleanup.sh
sudo systemctl daemon-reload
sudo systemctl enable --now ci-docker-cleanup.timer
```

Verify the schedule:

```bash
systemctl list-timers --all | grep ci-docker-cleanup
```

Run a manual test:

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

The test reclaimed **0B** because no eligible old build cache or unused images were available. Disk usage remained at 39%.

---

## Overall Project Progress

| Deliverable | Status |
|---|---|
| Week 1 – Disk inventory | Completed |
| Week 2 – Prometheus monitoring and alert rules | Completed |
| Week 2 – Synthetic Mattermost notification test | Completed |
| Week 3 – Scheduled Docker cleanup | Completed |
| Week 3 – Volume preservation test | Completed |
| Real disk alert break/fix demonstration | Pending |
| Final runbook and reproducible setup instructions | Pending |
| Pull request and final project review | Pending |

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
