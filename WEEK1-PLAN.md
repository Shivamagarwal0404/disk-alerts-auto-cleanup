# Week 1 — Disk Inventory and Baseline

## Objective

Measure disk usage on both lab VMs, identify major disk consumers, and establish a baseline for disk monitoring and cleanup.

## Completed work

- Collected root filesystem usage on the CI Runner.
- Collected root filesystem usage on the Nomad Client.
- Inspected major directories under /var, /opt, and /home.
- Identified Snap packages as a major storage consumer on both VMs.
- Inspected Docker storage on the CI Runner.
- Confirmed Docker is not installed on the Nomad Client.
- Identified safe cleanup targets and documented protected data.

## Measured baseline

| VM | Disk size | Used | Available | Usage |
|---|---:|---:|---:|---:|
| CI Runner | 30 GB | 11 GB | 18 GB | 39% |
| Nomad Client | 30 GB | 9.4 GB | 19 GB | 34% |

## Detailed evidence

See [docs/disk-inventory.md](docs/disk-inventory.md) for directory-level measurements, Snap package breakdown, Docker findings, and cleanup safety restrictions.

## Outcome

The baseline inventory is collected. The CI Runner is the target for Docker cache and old-image cleanup automation. Snap seed packages are treated as system storage and are excluded from cleanup.

## Next steps

1. Complete and validate Prometheus disk alerts.
2. Verify alert delivery to Mattermost.
3. Implement scheduled cleanup on the CI Runner.
4. Test cleanup while proving Docker volumes are preserved.
