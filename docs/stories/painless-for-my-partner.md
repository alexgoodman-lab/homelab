# Painless for my partner

## The goal

I like tinkering with servers. My partner shouldn't have to. If something I built made the TV or the internet more annoying to use at home, it wasn't finished.

## What I aimed for

| To do this | It should only take this |
|---|---|
| Watch something | Opening one app on the TV and pressing play |
| See fewer ads | Nothing. Pi-hole covers the devices on our Wi-Fi |
| Back up phone photos | Opening Immich at home, after choosing the albums once |

At home, none of it should need an IP address, a VPN, or any idea what a container is.

## What it took behind the scenes

- **A separate TV account in Jellyfin.** It can play everything, but it can't delete media or change settings, so nobody can break anything with the remote.
- **Titles show up without being requested first,** so browsing works the way it does on any streaming service.
- **Video converts by itself** when a device can't play the original. Nobody has to know what a codec is.
- **Pi-hole gets priority on the processor,** so the internet stays quick when the server is busy with something else.
- **Everything starts by itself.** After a full restart, every app was back in about two minutes without me touching anything.
- **Alerts come to me.** The aim is that I find out about a problem before she does.
- **I can help from anywhere.** Tailscale lets me open Proxmox on my phone and restart something while I'm out.
- **There's a quick way out.** If Pi-hole ever fails, one router setting gets the internet working again without it.

## What I learned

- How clever it is doesn't matter to the person using it. Whether it works does.
- Fewer steps for someone else often means more work for me, and that's the right way around.
- Permissions protect people as well as data. An account that can't break anything is less stressful to use.
