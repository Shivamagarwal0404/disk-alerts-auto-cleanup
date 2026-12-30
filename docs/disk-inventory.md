# Week 1 — Lab Disk Inventory

## Objective

Measure disk usage on the CI Runner and Nomad Client VMs.
Identify major disk consumers and determine safe cleanup targets.

## 1. CI Runner VM

- Host: ci-runner-ubuntu
- OS: Ubuntu 26.04
- Root disk: 30 GB
- Used: 11 GB
- Available: 18 GB
- Usage: 39%

### Directory breakdown

| Path | Size |
|---|---:|
| /var | 2.1 GB |
| /var/lib | 1.9 GB |
| /var/lib/snapd | 1.6 GB |
| /var/lib/apt | 180 MB |
| /var/log | 61 MB |
| /var/cache | 181 MB |
| /home/ci-runner-ubuntu | 938 MB |
| GitHub Actions runner | 901 MB |
| Runner externals | 601 MB |
| Runner bin | 82 MB |
| Runner workspace (_work) | 36 KB |
| /var/lib/docker | 312 KB |

### Docker and logs

- Docker is installed and available.
- One hello-world image was present.
- Docker build cache: 0 B reclaimable.
- Docker volumes: 0.
- Journal usage: approximately 49.9 MB.

### Findings

Snap packages are the largest measured component under /var/lib.
The GitHub Actions runner installation occupies approximately 901 MB.
Docker currently has almost no reclaimable storage.

## 2. Nomad Client VM

- Host: nomad-client-ubuntu
- OS: Ubuntu 26.04.1
- Root disk: 30 GB
- Used: 9.4 GB
- Available: 19 GB
- Usage: 34%

### Directory breakdown

| Path | Size |
|---|---:|
| /var | 2.0 GB |
| /var/lib | 1.8 GB |
| /var/lib/snapd | 1.6 GB |
| /var/lib/apt | 182 MB |
| /var/lib/dpkg | 63 MB |
| /var/log | 29 MB |
| /var/cache | 158 MB |
| /home | 17 MB |
| /opt/nomad | 56 KB |
| Nomad data directory | 48 KB |

### Snap package findings

The 1.6 GB Snap seed directory contains installed package archives.

Largest packages:

| Package | Size |
|---|---:|
| gnome-46-2404 | 607 MB |
| mesa-2404 | 395 MB |
| firefox | 274 MB |
| gtk-common-themes | 92 MB |
| core24 | 67 MB |
| snapd | 50 MB |

Other Snap packages account for the remaining space.

### Findings

Snap seed packages account for most of the measured /var/lib/snapd usage.
Nomad data currently occupies very little space.
Docker is not installed on this VM, so Docker cleanup does not apply here.
Journal usage is approximately 24 MB.

## 3. Cleanup scope and safety

Planned cleanup targets on the CI Runner:

- Docker build cache older than the configured retention period.
- Unused Docker images older than the configured retention period.

Safety restrictions:

- Never prune Docker volumes.
- Never delete GitHub Actions runner binaries or dependencies.
- Never manually delete Snap seed package files.
- Do not remove active or required application data.
- Inspect reclaimable storage before cleanup.

## 4. Monitoring baseline

Prometheus Node Exporter is installed on the CI Runner.
The main monitoring VM scrapes the CI Runner metrics.

Configured alert thresholds:

- Warning: filesystem usage above 80%.
- Critical: filesystem usage above 90%.
- Predicted full: filesystem availability forecast to reach zero within 24 hours.

The Prometheus rule file has passed promtool validation.
A synthetic test notification has been received in the Mattermost devops-alerts channel.

## 5. Current status

- [x] CI Runner disk inventory collected.
- [x] Nomad Client disk inventory collected.
- [x] Major disk consumers identified.
- [x] Prometheus disk alert rules added and validated.
- [x] Mattermost notification pipeline tested.
- [ ] Scheduled cleanup implementation.
- [ ] Cleanup safety test proving volumes are preserved.
- [ ] Disk alert break/fix demonstration.
- [ ] Final runbook and reproducible setup instructions.
