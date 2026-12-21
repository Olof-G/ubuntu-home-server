## Notes relevant to the monitoring stack

### Ports
| Host port | Container port | Service    | Purpose |
|-----------|----------------|------------|---------|
|   9090    |      9090      | Prometheus | Web UI / query API |
|   3000    |      3000      | Grafana    | Web dashboard |
|   9100    |  (host network)| node-exporter     | Host metrics, scraped by Prometheus |
|   9115    |  (host network)| blackbox-exporter | Connectivity probes, scraped by Prometheus |

Only Prometheus and Grafana are published to the host. node-exporter (9100) and cAdvisor (8080) are reachable only inside the docker compose network, where Prometheus scrapes them by service name (`node-exporter:9100`, `cadvisor:8080`). cAdvisor's internal 8080 therefore doesn't conflict with Nextcloud on the host.



# Server crash investigation (Oct - Dec 2026)

## Symptom
Server stayed powered on but stopped answering (ping/SSH and all services) and a restart fixed it. No errors shown before the stop so simply a silent crash.

## Hardware / software
- HP ProDesk 400 G4 DM, Intel Core i3-8100T, NVMe BC501 HFM256GDJTNG-8310A
- BIOS Q23 02.15.00 (2020-12-28). HP's newest is 02.31.00 **but is not installed**
- Ubuntu 26.04, kernel 7.0.0-42, intel-microcode current (0xf6)

## Evidence
- Grafana "Server freeze diagnosis" timeline: every row (server, NIC link, router/internet probes, localhost service ports) stopped together -> whole machine hung, not a network-only failure.
- No precursors: CPU ~5%, memory steady, no OOM, temperatures normal, no pressure stalls.
- NVMe SMART clean (no media errors, 0 error log entries, 9% used).
- Boot history: ~18-day uptimes until Oct 6 (kernel 7.0.0-38 installed); then crashes on Oct 11, 12, 18, Nov 1, 4, 7 and 8.

## Changes made and results
| Date       | Change       | Result        |
| 2026-11-09 | Added `intel_idle.max_cstate=1` and `nvme_core.default_ps_max_latency_us=0` (GRUB), hardware watchdog | No crash for 3 weeks |
| 2026-11-30 | Removed `intel_idle.max_cstate=1` (NVMe setting kept) | No crash for 3 more weeks (to 2026-12-21) |

Conclusion: deep CPU C-states were not the cause. The NVMe low-power-state (APST) setting is the most likely fix. So, keep `nvme_core.default_ps_max_latency_us=0`.

## Server-side settings NOT in the git repo
- `/etc/default/grub`: `GRUB_CMDLINE_LINUX_DEFAULT` contains `nvme_core.default_ps_max_latency_us=0` (then `sudo update-grub`)
- `/etc/modules-load.d/iTCO_wdt.conf`: `iTCO_wdt` (Ubuntu blacklists the module, so it must be loaded by name)
- `/etc/systemd/system.conf.d/watchdog.conf`: `RuntimeWatchdogSec=60s`, `RebootWatchdogSec=5min`
- `/opt/docker/monitoring/prometheus/targets/gateway.yml`: router IP (gitignored; copy from `gateway.yml.example`)

## If it crashes again
Collect: dashboard timeline screenshot, `journalctl --list-boots | tail -3`, `journalctl -b -1 -e --no-pager | tail -50`, whether the watchdog rebooted it by itself, current `/proc/cmdline`.

## Optional follow-up
- BIOS update to 02.31.00