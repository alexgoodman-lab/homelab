# Keeping the SSD free

## The problem

The Docker container's disk grew by **14 GB in about an hour**. All my apps and databases share that SSD. If it had filled up, everything would have stopped at once.

## Finding the cause

I measured folders until the big ones stood out. Two things in Jellyfin explained most of it:

| What | Size |
|---|---|
| Extracted subtitles | 6.5 GB |
| Temporary files made while playing video | 3.9 GB at first, 11 GB later that afternoon |

The temporary files were the real danger. Jellyfin can write out a whole streamed movie while it plays, so a few big 4K ones could have filled the disk. They were going into my nightly backups too.

## The fix

1. **Made the container's disk bigger,** from 64 GB to 128 GB, for some breathing room.
2. **Moved the temporary files** to the 8 TB drive with one extra line in the compose file:
   ```yaml
   - /data/transcodes:/cache/transcodes
   ```
3. **Trimmed the SSD,** so Proxmox knew the space was free again. That now runs weekly.

Moving the temporary files took the container from **44 GB used to 33 GB**.

## Making sure it stays fixed

- [`ssd-check`](../../proxmox/scripts/ssd-check) runs every hour and warns me on Discord at 80%.
- The container now gets only the four folders it needs. If the big drive is missing, it shouldn't start at all, so nothing can write to the SSD by mistake.

## Then the backups had the same problem

Fixing the disk made me look at how fast my backups were growing. One container adds up to **20 GB a night**, and my second copy was keeping about a month of them. That could have reached roughly **800 GB**, close to my 1 TB off-site limit.

The server already keeps the last seven nights, so I didn't need every one again. I cut the second copy back to about two weeks, which should level off around 400 GB.

## What I learned

- Measure before fixing. The folder sizes showed me what to go after.
- A filling disk is easy to miss until it stops everything, so let something else watch it.
- Backups need a size limit too.
