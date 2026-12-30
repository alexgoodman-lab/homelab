# Homelab

My first home server, built over the 2026 holidays on a used Dell office PC. It blocks ads for the whole apartment, backs up photos, streams to the TV, and messages me on Discord when something needs attention.

I'm a student in BCIT's Technology Support Professional program. I built this to practise on something real: networking, Linux, containers, backups, monitoring, and writing it all down.

![Dashboard](docs/images/dashboard.png)

This dashboard also runs full time on an old Pixel 2 XL, as a small wall display.

## The three parts I'm proudest of

- **[Alerts I can trust](docs/stories/alerts-i-can-trust.md)**: Discord messages when something breaks, without the spam
- **[Keeping the SSD free](docs/stories/keeping-the-ssd-free.md)**: finding out why the disk was filling up, and making sure I hear about it if it happens again
- **[Painless for my partner](docs/stories/painless-for-my-partner.md)**: making it easy to use without knowing how it works

## What it runs on

| Part | Detail |
|---|---|
| Computer | Dell OptiPlex 3000 SFF, Intel i5-12500, 16 GB RAM |
| Storage | 512 GB NVMe SSD for the system and apps, 8 TB hard drive for media, photos and backups |
| System | Proxmox VE 9, with four unprivileged Debian 13 containers |

![Network map](docs/images/network.png)

| Container | Job |
|---|---|
| 100 `pihole` | DNS and ad blocking for the whole network |
| 101 `docker` | Jellyfin, Immich, Homepage, Uptime Kuma, Speedtest Tracker, Dockge and the media stack |
| 102 `samba` | File shares. Photos and backups are read-only |
| 103 `tailscale` | Remote access to four server addresses, with no ports forwarded on the router |

## How it's set up

- **[Architecture](docs/architecture.md)**: network, storage, permissions, and why I chose them
- **[Backups and monitoring](docs/backups-and-monitoring.md)**: what gets copied where, and what checks it
- **[Media stack](docs/media-stack.md)**: how a title gets from a request to the TV
- **[Troubleshooting](docs/troubleshooting.md)**: problems I hit, what caused them, and what fixed them

## What's in this repo

| Folder | Contents |
|---|---|
| `compose/` | Docker Compose file for each app. Immich uses its official one, so only its settings are here |
| `homepage/` | Dashboard layout, styling and scripts |
| `proxmox/` | Container settings, schedules, backup and disk checks, and the Glances service |
| `samba/` | File share settings |
| `windows/` | PowerShell scripts that check the second copy and make the off-site one |

Passwords, keys and private links are left out. Anything that looks like `<THIS>`, or has `.example` in its name, needs your own values.

## Still to do

- [ ] Restore a photo from the off-site copy
- [ ] Restore Immich fully from its database backup
- [ ] Power-cut test, then a UPS
- [ ] Pin app versions, starting with Jellyfin
- [ ] Maybe a second Pi-hole, so DNS isn't a single point of failure

## About the AI help

I built and run this with help from AI assistants, mostly Claude. It wrote many of the scripts and drafted these pages. I chose what to build, set it up, tested it on my own hardware, and worked through what broke.
