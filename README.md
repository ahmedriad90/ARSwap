# ARSwap

Swap file manager for Enigma2 receivers. It creates a real swap file on an HDD, USB stick or SD card, starts and stops it, and shows what the kernel is actually doing with it.

Built for the Vu+ Uno4K SE running OpenBH, Python 2.7 and 3.

- Developer: ahmed riad
- Version: 1.11

## Install

From telnet or DCC, one line:

```sh
wget -qO- https://raw.githubusercontent.com/ahmedriad90/ARSwap/main/install.sh | sh
```

The script reads `version` from this repo, downloads the matching `.ipk`, installs it and restarts Enigma2. The plugin then appears in the plugin menu as **ARSwap**.

Manual install, if you prefer:

```sh
opkg install --force-reinstall enigma2-plugin-extensions-arswap_1.11_all.ipk
```

## What it does

- Writes one swap file named `arswap.swp` on the storage you pick.
- Uses `fallocate` first (instant, contiguous), falls back to `dd` when `fallocate` is missing or fails.
- Runs `mkswap`, then `swapon -p 10`, then checks `/proc/swaps` to confirm the kernel really activated it. If a busybox build has no `-p`, it retries without it.
- Priority 10 means any zram or higher-priority swap on the image is used first.
- Measures the target after creating the file (sequential read) and shows it next to the location, for example `1.20 TB free · 85 MB/s`. Under 20 MB/s it adds `slow`. It warns, it never blocks.

## Settings

| Setting | Values | Default |
| --- | --- | --- |
| Size | 128 / 256 / 512 / 1024 / 2048 MB | 512 MB |
| Location | any mounted disk, USB stick or SD card | first external disk |
| Autostart | ON / OFF | OFF |
| Swappiness | Default / 10 / 20 / 40 / 60 / 80 / 100 | untouched |

Create/Start opens the settings screen first, so the size and the place are chosen before
anything is written; the green Create button there asks for confirmation and starts it.
The MENU key opens the same settings screen at any time.

Swappiness is only written when you pick a value, and only to `/proc/sys/vm/swappiness`. On a spinning HDD use 10-20, on a fast USB stick or SD card 40-60.

## What to expect

Swap does not make the box faster in normal use. It stops the receiver from running out of memory and freezing or restarting when RAM is full, for example with many plugins open, a large EPG and 4K playback.

To see whether it is doing anything:

```sh
cat /proc/swaps      # arswap.swp with its size and priority 10
free -m              # memory and swap before/after
grep -E 'pswpin|pswpout' /proc/vmstat
```

The main screen shows the same counters under the total swap line, as `out ... · in ...`. Real numbers there mean the kernel is using the swap.

A swap file on a slow spinning disk with a high swappiness can make the box feel worse, and a swap file on the same disk that is recording can cause stutter. Watch the measured speed and pick a sensible swappiness.

## Safety rules built in

- No writes to `/etc/fstab`, ever.
- Autostart is OFF by default.
- Internal flash (`/`) is never a valid target.
- FAT32 targets are limited to 4 GB files.
- Only one file, always named `arswap.swp`, and only on a mounted filesystem.
- Refuses symlinks, a foreign file with the same name, low free space and a path that is not mounted.
- Create verifies the file is a regular file of the requested size, stamped by `mkswap`, and visible in `/proc/swaps`.
- Delete refuses to remove the file when `swapoff` fails.

Settings live in `/etc/enigma2/arswap.conf` and are written the first time you change something. The swap file itself is on the storage you choose.

## Uninstall

```sh
opkg remove enigma2-plugin-extensions-arswap
```

Stop the swap from the plugin first if it is running. The swap file and `/etc/enigma2/arswap.conf` stay on the box; remove them by hand if you want them gone.

## Tested

The swap logic runs against a simulated `/proc`, `mkswap`, `swapon`, `swapoff`, `fallocate` and `dd`: 37 scenarios, including failed allocation, a failing `swapoff`, an unplugged disk, FAT32 limits, internal flash, a foreign file with the same name, a `swapon` without `-p`, every screen opened and closed the way Enigma2 closes it on exit, and every Python widget matched against its skin entry.
