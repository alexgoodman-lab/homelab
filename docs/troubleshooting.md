# Troubleshooting

I work from the bottom up: power and cable, then the host, then the container, then the app's port, then its log. Before that, I ask **what changed last**.

| Problem | Cause | Fix |
|---|---|---|
| `mkdir: Permission denied` inside a container | The folder belonged to the host's `root`, which shows up as user `65534` inside | Made the folder on the host and gave it to user `101000` |
| Radarr: `Name does not resolve (jellyfin:8096)` | Jellyfin isn't on the same Docker network, so its name doesn't exist there | Used the server's address instead |
| Sonarr: download folder `does not appear to exist` | The two apps saw the same folder under different paths | Matched the paths and the import method |
| Files landed on the SSD instead of the 8 TB drive | `./media` in a compose file means "this app's own folder" | Used the full path, `/data/media` |
| The Docker container's disk grew 14 GB in about an hour | Temporary playback files and extracted subtitles | [Full story](stories/keeping-the-ssd-free.md) |
| Windows said there wasn't enough space on the server | A network shortcut reports the wrong size | Mapped the share as a drive letter |
| Pi-hole slowed down during a big photo import | Immich was using the processor | Gave Pi-hole a higher CPU priority |
| A Jellyfin settings page wouldn't save | The browser had autofilled a username into the certificate field | Cleared the field |

## Commands I use most

```bash
pct list                       # Proxmox containers
pct config 101                 # one container's settings
docker ps                      # apps, inside container 101
docker logs APP --tail 50      # what an app is complaining about
docker compose config -q       # check a compose file before using it
findmnt /mnt/pve/data          # is the 8 TB drive mounted?
journalctl -t backup-check     # what the backup check said
```
