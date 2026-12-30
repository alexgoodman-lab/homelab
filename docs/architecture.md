# Architecture

![Network map](images/network.png)

## Network

| Address | What it is |
|---|---|
| `192.168.1.1` | Router. Gives out `.100` to `.254` |
| `192.168.1.10` | Proxmox host |
| `192.168.1.11` | Pi-hole |
| `192.168.1.12` | Docker |
| `192.168.1.13` | Samba |
| `192.168.1.14` | Tailscale |
| From the router | Everything else, including SPARK, my Windows PC |

- The server uses fixed addresses **below** the router's DHCP range, so nothing else can be given the same one.
- Home devices use Pi-hole for DNS. The server itself uses `1.1.1.1`, so it still works if Pi-hole is down.
- I don't forward any ports to the server. Remote access goes through Tailscale, which only advertises the four server addresses instead of the whole network.

## Why containers instead of virtual machines

- They share the host's kernel, so they use much less memory. That matters with 16 GB.
- Jellyfin can use the Intel graphics chip without taking it away from everything else.
- Each job is separate. I can restore or restart Pi-hole without touching Docker.

## Storage

| Where | What |
|---|---|
| SSD | Proxmox, the four containers' disks, app settings and databases |
| 8 TB drive | Media, photos, container backups, temporary playback files |

### User numbers

The containers are **unprivileged**, so Proxmox adds 100000 to every user number. User `1000` inside a container is `101000` on the host. Most of my "Permission denied" errors came down to this.

### Only lending what's needed

At first, the Docker container could see the whole 8 TB drive, including the backups of every other container. Now it gets four folders and nothing else:

```
mp0: /mnt/pve/data/media,mp=/data/media
mp1: /mnt/pve/data/photos,mp=/data/photos
mp2: /mnt/pve/data/downloads,mp=/data/downloads
mp3: /mnt/pve/data/transcodes,mp=/data/transcodes
```

I made the change with [`split-mounts`](../proxmox/scripts/split-mounts), which checks everything first and can undo itself.

This also adds a safety net. If the 8 TB drive isn't mounted, those folders don't exist, so the container should refuse to start instead of quietly filling the SSD.

## Security

- `root` can only log in over SSH with a key, and the Proxmox login uses two-factor
- The dashboard uses a Proxmox account that can look but not change anything
- Samba gets photos and backups **read-only**, so malware on my PC can't change them through the shares
- Containers install Debian's security updates by themselves

### Risks I know about

- **Dockge controls every app.** It needs the Docker socket to do its job, so anyone who gets into Dockge controls the whole Docker container. It has its own login, and it's only reachable at home or through Tailscale. The container is unprivileged, which helps protect Proxmox itself.
- **Most apps use plain HTTP at home.** Someone already on my network could read that traffic. From outside, Tailscale encrypts it.
- **Many apps use the `latest` version.** They only change when I update them, but a bad release could still break something. Pinning versions is on my to-do list.
