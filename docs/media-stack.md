# Media stack

![How a title gets to the TV](images/media-flow.png)

This was the most fun to set up, because every app has to talk to the next one.

| App | Job |
|---|---|
| Jellyfin | Media server. Converts video with Intel Quick Sync when a device can't play the original |
| Seerr | Where titles get requested |
| Radarr | Manages movies |
| Sonarr | Manages shows and anime |
| Prowlarr | Handles search for the others |
| InfiniDysk | Streams on demand, so titles don't fill the drive. Its container still has the project's old name, `nzbdav` |
| Gelato | Jellyfin plugin that adds catalogs of titles |
| AIOStreams | Finds and sorts the streams for those titles |

## What makes it work

**A `.strm` file is a tiny text file that holds an address.** Jellyfin treats it like a movie and plays whatever is at that address, so a big library takes up almost no space.

**Every app has to agree on the paths.** The same folder has a different name depending on where you look from:

| Seen from | Path |
|---|---|
| Proxmox | `/mnt/pve/data/media/movies` |
| Radarr, Sonarr, InfiniDysk | `/data/media/movies` |
| Jellyfin | `/media/movies` |

**Names only work on the same Docker network.** Jellyfin uses the Docker container's own network (`network_mode: host`), so the other apps reach it at `192.168.1.12:8096`, not `jellyfin:8096`.

Compose files: [`arrstack`](../compose/arrstack/docker-compose.yml), [`aiostreams`](../compose/aiostreams/docker-compose.yml), [`jellyfin`](../compose/jellyfin/docker-compose.yml)
