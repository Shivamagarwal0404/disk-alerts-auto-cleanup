# Week 1 — Lab Setup and Disk Usage Inventory

## Project

**Disk Alerts and Automatic Clean-up for CI Runners and Servers**

## Objective

Set up two isolated Linux lab VMs and identify the main disk consumers on each VM. All testing will be performed in a personal lab environment.

## 1. Lab VM Architecture

| VM | Role | Planned configuration |
|---|---|---|
| CI Runner | Docker + GitHub Actions self-hosted runner | Ubuntu, 2 vCPU, 3 GB RAM, 30 GB disk |
| Nomad Client | HashiCorp Nomad client | Ubuntu, 2 vCPU, 2 GB RAM, 30 GB disk |

Both VMs will use VMware NAT networking and dynamically allocated virtual disks.

## 2. CI Runner — Disk Consumer Inventory

| Component | What consumes disk space | Path / location to inspect |
|---|---|---|
| Docker images | Downloaded image layers | Docker data directory |
| Docker build cache | Intermediate build layers | Docker build cache |
| Docker containers | Writable container layers | Docker data directory |
| Container logs | JSON log files | Docker container log directories |
| GitHub Actions workspace | Checked-out repositories and build output | Runner `_work` directory |
| Actions cache | Cached dependencies and build data | Runner and workflow cache locations |
| System logs | Journal and application logs | `/var/log`, systemd journal |
| Package cache | Downloaded package files | `/var/cache/apt` |

## 3. Nomad Client — Disk Consumer Inventory

| Component | What consumes disk space | Path / location to inspect |
|---|---|---|
| Nomad allocations | Task allocation data and files | Nomad client data directory |
| Task logs | Application stdout/stderr logs | Nomad allocation directories |
| Docker images | Container images used by workloads | Docker data directory |
| Docker build/cache data | Downloaded layers and build cache | Docker data directory |
| Application data | Temporary files and task output | Allocation directories |
| System logs | Journal and service logs | `/var/log`, systemd journal |
| Package cache | Downloaded package files | `/var/cache/apt` |

## 4. Week 1 Implementation Checklist

- [ ] Create CI Runner Ubuntu VM.
- [ ] Install Docker Engine.
- [ ] Configure GitHub Actions self-hosted runner.
- [ ] Create Nomad Client Ubuntu VM.
- [ ] Install and configure Nomad client.
- [ ] Record filesystem capacity and utilization on both VMs.
- [ ] Measure Docker image, container, and build-cache usage.
- [ ] Measure GitHub Actions workspace usage.
- [ ] Measure Nomad allocation and task-log usage.
- [ ] Document findings with command outputs.

## 5. Safety Rules

- Perform all experiments only in personal lab VMs.
- Never access or modify company infrastructure or secrets.
- Never automatically prune Docker volumes.
- Use age-based cleanup policies for eligible cache and log data.
- Record disk usage before and after cleanup.

## 6. Week 1 Deliverables

1. Two configured lab VMs.
2. Disk-consumer inventory for each VM.
3. Baseline disk-usage measurements.
4. Setup instructions and inventory documentation in this repository.

**Status:** Planning documented; VM setup and disk inventory are in progress.
