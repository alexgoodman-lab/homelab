# Backups and monitoring

## What gets copied

| What | When | Where |
|---|---|---|
| Immich database | 2:00 AM | 8 TB drive |
| Proxmox's own settings and scripts, with [`host-config-backup`](../proxmox/scripts/host-config-backup) | 8:45 PM | 8 TB drive, last 30 copies |
| All four containers, with Proxmox's built-in backup job | 9:00 PM | 8 TB drive, last 7 nights |
| Photos and container backups | Every 12 hours | My Windows PC, with Kopia |
| The whole Kopia repository, encrypted | Every 12 hours | OneDrive |

Movies and shows aren't backed up, since they can be replaced.

## What checks it

| Check | How often | What it looks at |
|---|---|---|
| Uptime Kuma | Every minute | Jellyfin, Immich, Proxmox, Pi-hole, file shares, Tailscale |
| Server check-in | Every 5 minutes | Whether the whole server or the internet is down |
| [`ssd-check`](../proxmox/scripts/ssd-check) | Every hour | Container disks and the SSD, with a warning at 80% |
| [`backup-check`](../proxmox/scripts/backup-check) | 11:00 PM | Whether each backup is recent and undamaged, and the 8 TB drive's health |
| [`kopia-check.ps1`](../windows/kopia-check.ps1) | Every 2 hours | Whether the second copy is recent and complete |
| [`offsite-mirror.ps1`](../windows/offsite-mirror.ps1) | Every 12 hours | Makes the OneDrive copy, and reports if it fails or uploads get stuck |

**Two kinds of monitoring:** Uptime Kuma runs on the server and asks "are you there?" Healthchecks.io works the other way around: the server checks in, and I get a message when it goes quiet. That still works when the whole server is down. Both send their alerts to Discord.

## Testing the restores

- **Container:** restored Pi-hole as a second, temporary container with its own address, checked that it answered DNS and blocked ads, then removed it
- **Photo:** restored one from Kopia and opened it
- **Not tested yet:** restoring from OneDrive, and a full Immich restore
