```
           _            _                 _
 _ __ _ __(_)_   _____ | | ___  _   _  __| |
| '_ \| '__| \ \ / / __|| |/ _ \| | | |/ _` |
| |_) | |  | |\ V / (__ | | (_) | |_| | (_| |
| .__/|_|  |_| \_/ \___||_|\___/ \__,_|\__,_|
|_|
```

<p align="center">
  <a href="package.json"><img src="https://img.shields.io/github/package-json/v/hamr0/privcloud?label=version&color=2a4f8c" alt="version (from package.json)"></a>
  <img src="https://img.shields.io/badge/license-Apache%202.0-2a4f8c" alt="license: Apache 2.0">
</p>

**Your server. Your data. No cloud required.**

Self-hosted home server with photo backup, music streaming, file management, and remote access. Replaces iCloud, Google Photos, Google Drive — runs on a small mini PC at home and works from anywhere.

---

## Quickstart

Always-on machine running photos, music, files, monitoring, remote access, ad blocking — all in one. One tool, `federver` (`setup.sh`), handles everything from a fresh Fedora install, Immich included (**9** → Manage Immich: install, status, update, upload, backup; start/stop is **7** → Manage services).

```bash
git clone https://github.com/hamr0/privcloud.git && cd privcloud
./setup.sh
```

```text
federver — Fedora XFCE Server Manager · laptop
One box. Every service. No cloud overlords.
─────────────────────────────────────────────────

-- Initial setup (run once, in order) --
1)  Enable SSH + auto-login + hostname  ← only step on server with monitor
2)  SSH key auth                        ← from laptop, exit SSH first
3)  System update
4)  Enable auto-updates                 ← security only, kernel excluded
5)  Install Docker                      ← log out & SSH back in after

-- Services --
6)  Manage firewall                     ← status, add/remove ports, defaults
7)  Manage services                     ← deploy, status, start/stop/restart, logs

-- Extras (optional, run anytime) --
8)  Manage Tailscale                    ← install, status, up/down
9)  Manage Immich                       ← status, update, upload, backup
10) Manage WireGuard                    ← install, peers, QR, remove
11) Manage AdGuard                      ← install DNS ad blocker, uses Tailscale
12) Manage storage                      ← USB drives, media/data paths
13) Manage Syncthing                    ← real-time bidirectional file sync
14) Manage remote desktop               ← install, access XFCE via RDP
15) Connect phone (Files app)           ← iPhone/Android open server folders over Tailscale

-- Tools --
16) Manage sync and backups             ← sync jobs, Immich backup, disk monitor
17) Save to pass                        ← from laptop, backup everything to pass

s)  Status     p)  Power     r)  Reset password     a)  Run all (3-7)     0)  Exit
Choose:
```

---

## Setting up the full server

### What you need

- A **mini PC** with **Fedora XFCE 43** (8GB+ RAM, 128GB+ disk) — any small refurbished box works, e.g. HP ProDesk 400 G4 DM
- A **Linux laptop** on the same network, ideally Fedora (you'll run everything from here after the first boot; the laptop halves of Tailscale and Syncthing install via `dnf`, other distros install those two by hand)
- A **USB stick** (8GB+) for the Fedora installer, plus an **ethernet cable**
- About **30 minutes**
- *Optional:* a free [Tailscale](https://tailscale.com) account for remote access

### What you'll do

1. Flash Fedora XFCE to USB and install it on the mini PC
2. On the server (with a monitor): clone the repo and run `./setup.sh` → pick **1** to enable SSH
3. Unplug the monitor — everything from here runs from your laptop
4. On your laptop: clone the repo and run `./setup.sh` → pick **2** (SSH key), then **a** (Run all: system update, auto-updates, Docker, firewall, deploy every service)
5. Open your services in the browser — Immich at `:2283`, music at `:4533`, files at `:8080`, Uptime Kuma at `:3001`

Every step is safe to re-run. Server steps auto-route via SSH; laptop steps run locally.

**→ Full click-by-click walkthrough: [customer-guide.md](customer-guide.md#server-setup-walkthrough)**

---

## What you get

| Service | What it does |
|---------|-------------|
| **Immich** | Phone photo backup with face recognition and smart search — like Google Photos, but yours |
| **Navidrome** | Stream your music to your phone, with background playback and offline cache |
| **FileBrowser** | Drop files in, grab them from any browser |
| **Uptime Kuma** | Tells you if anything goes down and sends a notification |
| **Tailscale** | Reach your server from anywhere — no port forwarding, no dynamic DNS |
| **WireGuard** | Route all your phone or laptop traffic through home — public WiFi privacy |
| **AdGuard Home** | Network-wide ad and tracker blocker for every device |
| **Syncthing** | Real-time folder sync between your devices |
| **Connect phone (SMB)** | Open chosen server folders from the iPhone/Android Files app or a laptop over Tailscale, like a network drive |
| **Remote Desktop** | The full Fedora desktop, from any device |
| **Watchtower** | Keeps everything up-to-date automatically |
| **Backups** | One-time or scheduled (systemd timer) backups of your photos + Immich database — no downtime, defaults to an external drive |
| **Sync jobs** | Copy folders between laptop and server, now or on a schedule; append-only by default, mirror only when you type "delete" |
| **Disk monitor** | Checks every 5 minutes and alerts through Uptime Kuma when a drive passes 85% |

---

## Docs

| Doc | What |
|-----|------|
| [Customer Guide](customer-guide.md) | Full setup walkthrough, service config, troubleshooting, maintenance |
| [Changelog](CHANGELOG.md) | Version history |

## License

Apache-2.0 — see [LICENSE](LICENSE).
