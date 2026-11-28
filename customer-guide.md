# privcloud — Customer Guide

Your server. Your data. No cloud required.

---

## Table of Contents

- [Why privcloud](#why-privcloud)
- [How it runs](#how-it-runs)
- [What you get](#what-you-get)
- [Getting started with Immich](#getting-started-with-immich)
- [Connecting your phone](#connecting-your-phone)
- [Understanding the phone app](#understanding-the-phone-app)
- [Multiple accounts and family setup](#multiple-accounts-and-family-setup)
- [Migrating from Google Photos](#migrating-from-google-photos)
- [Migrating from iCloud](#migrating-from-icloud)
- [Uploading existing photo collections](#uploading-existing-photo-collections)
- [When is it safe to delete from your phone?](#when-is-it-safe-to-delete-from-your-phone)
- [Organizing your photos](#organizing-your-photos)
- [Finding photos](#finding-photos)
- [Face recognition](#face-recognition)
- [Duplicates](#duplicates)
- [Sharing](#sharing)
- [Background jobs and processing](#background-jobs-and-processing)
- [Video playback issues](#video-playback-issues)
- [Storage and architecture](#storage-and-architecture)
- [Backup and restore](#backup-and-restore)
- [Restore Immich](#restore-immich)
- [Day-to-day usage](#day-to-day-usage-immich)
- [Troubleshooting (Immich)](#troubleshooting-immich)
- [Privacy and security](#privacy-and-security)
- **[Home server setup](#home-server-setup)**
- [Hardware selection](#hardware-selection)
- [Server setup walkthrough](#server-setup-walkthrough)
- [Service setup](#service-setup)
- [Tailscale remote access](#tailscale-remote-access)
- [WireGuard VPN](#wireguard-vpn)
- [AdGuard Home DNS ad blocker](#adguard-home-dns-ad-blocker)
- [Syncthing real-time folder sync](#syncthing-real-time-folder-sync)
- [Connect phone (Files app)](#connect-phone-files-app)
- [Remote desktop](#remote-desktop)
- [Save to pass](#save-to-pass)
- [Server maintenance](#server-maintenance)
- [Server troubleshooting](#server-troubleshooting)
- [Managing storage](#managing-storage)

---

## Why privcloud

Apple charges $0.99/month for 50GB of iCloud. Sounds cheap — until your library grows and you're paying $2.99, then $9.99, then $14.99. Every month. Forever. That's $180/year to store files you already own.

Google gives you 15GB free, then strips your photo metadata to save themselves storage costs. Try to export via Google Takeout and you get mangled filenames, missing dates, and JSON sidecar files you have to recombine yourself.

Both companies make it effortless to upload and painful to download. That's not a bug. That's the business model. The friction is intentional — it keeps you paying.

privcloud eliminates all of it. One command runs a full photo server on your own machine. Your photos stay on your drive. No subscription. No cloud. No friction at the exit door.

---

## How it runs

**One tool, `federver`** — a dedicated always-on machine (the server) running Immich + music + file management + monitoring + remote access, managed from your laptop. `federver` handles everything from a fresh Fedora install, Immich included (`federver` → **9**, Manage Immich). Needs a mini PC, Fedora XFCE, and a monitor + keyboard for the very first step (headless after that). Your laptop must be Linux: its halves of Tailscale and Syncthing install with `dnf`, so on another distro you install those two by hand. There is no separate `privcloud` command any more.

---

## What you get

### From federver → 9 (Manage Immich)

| Menu item | What it does |
|---------|-------------|
| `Status` | Shows diagnostics — containers, health, recent errors |
| `Start` | Starts the photo server |
| `Stop` | Stops everything (photos stay on disk) |
| `Update` | Check for updates and apply |
| `Install` | Checks Docker and Compose, first-time storage config, pulls images |
| `Config` | Change where photos are stored |
| `Upload photos` | Bulk upload photos via Immich CLI with API key validation |
| `Fix Google Photos metadata` | Fix Google Photos Takeout metadata (dates + GPS) |
| `Backup - One-time → Back up now` / `Backup - Scheduled → Set up / Status / Run now / Remove` | Back up photos + database, with no downtime |

Every item runs on the server (federver connects over SSH for you), on a cleared screen; press Enter when it's done and you're back at a fresh main menu. For scripts: `./setup.sh --run step_immich_status` (also `_start`, `_stop`, `_update`, `_install`, `_config`, `_upload`, `_fix_gp`, `_backup_once`) on the server.

### From federver (server setup)

```
========================================
  Federver — Fedora XFCE Server Manager
  Running from: server
========================================

  -- Initial setup (run once, in order) --
  1)  Enable SSH + auto-login + hostname    ← with monitor
  2)  SSH key auth                          ← from laptop, exit SSH first
  3)  System update
  4)  Enable auto-updates                   ← security only, kernel excluded
  5)  Install Docker                        ← log out & SSH back in after

  -- Services --
  6)  Manage firewall                       ← status, add/remove ports, defaults
  7)  Manage services                       ← unified laptop + server, start/stop/restart, deploy + log rotation

  -- Extras (optional, run anytime) --
  8)  Manage Tailscale                      ← install, status, up/down
  9)  Manage Immich                         ← status, update, upload, backup
  10) Manage WireGuard                      ← install, peers, QR, remove
  11) Manage AdGuard                        ← install DNS ad blocker, uses Tailscale
  12) Manage storage                        ← USB drives, media/data/Immich paths
  13) Manage Syncthing                      ← real-time bidirectional file sync
  14) Manage remote desktop                 ← install, access XFCE via RDP
  15) Connect phone (Files app)             ← iPhone/Android open server folders over Tailscale

  -- Tools --
  16) Manage sync and backups               ← sync jobs, Immich backup (DB + photos), disk-space monitor
  17) Save to pass                          ← from laptop, backup everything to pass

  s)  Status   p)  Power   r)  Reset password   a)  Run all (3-7)   0)  Exit
```

**Using the menus:** in any numbered menu, `0` or just Enter goes back (straight to the previous menu, no banner), and a typo prints `Invalid choice.` and asks again. Type `q` at a text prompt to back out. If you back out partway through an action (`q`, `n` at a confirm, or Enter to keep the current value), it shows a dim `– Nothing changed` instead of `DONE`. Prompts that show a default (`default: 1`, `Enter keeps…`) keep it: Enter takes the default there, it is not Back. No need for Ctrl+C. After an action runs you get `✓ … — DONE` (or `✗ … — FAILED`) and a Press Enter.

**Uninstalls are verified.** Every Uninstall (Syncthing, Tailscale, AdGuard, WireGuard, remote desktop, file sharing) asks `Type "<name>" to confirm deletion` (blank cancels) and prints "removed" only after checking the end state: the container or package is really gone and the firewall ports are really closed. If anything is left it says so in red and the step shows FAILED instead of DONE.

### From Immich (the photo server)

- **Face recognition** — automatically detects and groups faces across your entire library
- **Smart search** — search by content: "beach", "birthday cake", "dog in snow"
- **Map view** — see where every photo was taken on a world map
- **Timeline** — scroll through your entire library by date
- **Albums** — create and organize manually, or let Immich auto-create by date/location
- **Duplicate detection** — finds and flags duplicate photos for cleanup
- **Favorites and archive** — star the best, hide the rest without deleting
- **Sharing** — share albums with family via links
- **EXIF metadata** — preserved and indexed (dates, GPS, camera model, lens, etc.)
- **Video support** — full video playback, thumbnails, and timeline integration
- **Trash bin** — deleted photos are recoverable for 30 days
- **Multi-user** — create accounts for family members, each with their own library
- **Mobile apps** — official iPhone and Android apps with auto-backup

---

## Getting started with Immich

### Requirements

- **The federver server** (Fedora, Docker installed with step 5)
- **~4 GB RAM** when running (can be less after initial ML indexing)
- **Storage** — local drive, external HDD, NAS, whatever you have

### Install and start

```bash
git clone https://github.com/hamr0/privcloud.git
cd privcloud
./setup.sh
```

Pick **9** (Manage Immich), then `Install` (checks Docker, images, storage config), then `Start`.

Install and Update never edit `docker-compose.yml` (the repo's copy stays exactly as committed, so `git status` stays clean and later updates pull cleanly). The two Immich data mounts carry the `:Z` label in the committed file: with SELinux Enforcing it relabels them, with SELinux off Docker ignores it. Status only checks the labels are still there when SELinux is Enforcing.

Immich `Update` (which recreates only Immich's four compose services, never Navidrome, FileBrowser, Watchtower or Uptime Kuma) leaves each Immich container on restart policy `unless-stopped`, the same as the federver menu's Start (`federver → 7`; Immich has no Start/Stop of its own): a service compose runs as `always`, or one an earlier Stop left at `no`, is re-armed, so the stack comes back after a reboot unless you stop it yourself. Containers already running are not restarted. If the policy cannot be set the command prints a yellow warning (the containers are already running, so it does not abort) and carries on to the update message; use federver → 7 → Start.

Open http://localhost:2283 in your browser. Create your first account — this becomes the admin.

## Connecting your phone

1. Install the Immich app — [iPhone](https://apps.apple.com/app/immich/id1613945652) / [Android](https://play.google.com/store/apps/details?id=app.alextran.immich)
2. Server URL: `http://<your-computer-ip>:2283` (shown by `federver` → 7 → 2 (Start))
3. Login with the account you created in the web UI
4. Go to app settings and enable **auto backup**
5. Both devices must be on the same WiFi network

From now on, every photo you take syncs to your machine whenever the Immich app is open. No cloud involved.

### Auto-backup tips

- **Background backup** works on Android. On iPhone, it syncs when the app is open (iOS limitation).
- **Foreground backup** — open the app occasionally to trigger a sync.
- **Selective backup** — choose which albums to backup in the app settings. You can exclude screenshots, downloads, etc.

---

## Understanding the phone app

The Immich app is a **viewer and uploader**, not a two-way sync. This is the most important thing to understand.

### How it works

| Direction | What happens |
|-----------|-------------|
| **Phone → Server** | Auto-backup uploads your phone photos to the server |
| **Server → Phone** | The app **shows** server photos when you browse, but does NOT download them to your Camera Roll |

Photos you uploaded from Google Takeout or an old hard drive will appear in the app when you scroll the timeline — they stream over WiFi, like browsing Google Photos. But they don't take up phone storage.

If you want to save a specific photo back to your phone, tap the photo → share → **Save to Device**. This is a one-off action, not bulk.

### Cloud icons in the app

| Icon | Meaning |
|------|---------|
| Cloud with checkmark | Photo is on the server AND on your phone (backed up from Camera Roll) |
| Cloud without checkmark | Photo is on the server only (uploaded via CLI or from another device) |
| Cloud with no thumbnail | Photo is on the server but the thumbnail hasn't been generated yet |

After a big import, you'll see many photos with no thumbnail. This is normal — Immich generates thumbnails in the background. Check progress at Administration → Jobs → Generate Thumbnails.

---

## Multiple accounts and family setup

Each Immich account gets its own separate library, timeline, face recognition, and storage. Accounts cannot be merged after creation.

### Recommended setup for families

| Account | What goes in it |
|---------|----------------|
| **You** | Your personal photos |
| **Partner** | Their personal photos |
| **Family** | Shared family photos (kids, trips, events) |

### How to set it up

1. Create all accounts in the web UI (the first account is admin)
2. Each person installs the Immich app and logs into their own account
3. Auto-backup sends each person's phone photos to their own library

### Sharing between accounts

- **Shared albums** — create an album, share it with other accounts
- **Partner sharing** — Account Settings → Partner Sharing. Gives another user read-only access to your entire timeline.

### Uploading to the right account

Each API key is tied to the account that created it. When using `federver` → 9 → Upload photos, use the API key for whichever account should own the photos — so a second profile (a separate username with its own key) stays completely separate.

A few things about how Upload photos works:

- **The API key is checked first.** The key is tested against Immich before anything is uploaded: `401` means the key is not on this server (deleted, mistyped or from another server), `403` means it lacks permissions. Create a key under Account Settings → API Keys → New API Key with **All** permissions (the secret is shown only once). A working key is remembered in `~/.config/federver/immich-api-key` (owner-only); next time press Enter to keep it, or paste a new one. A saved key that Immich now rejects is dropped with a prompt for a new one.
- **It runs on the server and reads server-local folders.** Give it a path that exists on the server (e.g. `/mnt/federver/data/amr-pics`), not a path on your laptop.
- **It copies, never moves.** Your originals are left untouched; Immich keeps its own copy under its storage location. The data ends up stored twice, and the source drive and Immich's drive may differ — make sure the Immich drive has room.
- **Albums or flat (asked after the path):** pick **Albums** to turn each subfolder into its own album (named after the folder), or **Flat** to drop everything into the timeline.
- **Safe to re-run.** Immich skips anything already uploaded — it hashes files first.

---

## Migrating from Google Photos

Google Takeout exports your photos with metadata stripped into separate JSON files. The filenames are truncated and inconsistent. the `Fix Google Photos metadata` item (`federver` → 9 → 6) handles all of it.

### Step 1: Export from Google

1. Go to [Google Takeout](https://takeout.google.com)
2. Deselect everything, then select only **Google Photos**
3. Choose your export format (zip) and size (largest available)
4. Google will email you download links. Download all the zip files into one folder.

### Step 2: Fix metadata

```bash
federver → 9 → Fix Google Photos metadata
```

The script extracts zips, matches each photo to its JSON sidecar, writes dates and GPS back into EXIF, and sets correct file timestamps.

### Step 3: Upload

```bash
federver → 9 → Upload photos
```

Enter your API key (from http://localhost:2283 → Account Settings → API Keys; Enter keeps the saved one) and the path to the extracted photos. When asked **Albums or Flat**, pick **Flat** — a Takeout export is usually one big dump rather than album folders (choose **Albums** only if you sorted the export into folders you want to keep).

### What gets fixed

| File type | EXIF dates | GPS | File timestamp |
|-----------|-----------|-----|----------------|
| JPEG/JPG | Written | Written | Set |
| HEIC/HEIF | — | — | Set |
| MOV/MP4 | — | — | Set |
| PNG/GIF | — | — | Set |

HEIC and video files don't support EXIF writing via piexif, but their file modification times are corrected. Immich uses file timestamps when EXIF is missing, so your timeline will be correct.

---

## Migrating from iCloud

### Option A: iPhone app (easiest)

If your photos are still on your iPhone (not "Optimize Storage"):
1. Connect to the same WiFi as your server
2. Open the Immich app, enable auto-backup
3. Let it sync

### Option B: iCloud download + upload

1. Go to [icloud.com/photos](https://icloud.com/photos)
2. Select all, download
3. Use `federver` → 9 → Upload photos to bulk upload

### Option C: Mac/Windows export

1. On Mac: Photos app → Select All → File → Export Unmodified Originals
2. On Windows: iCloud for Windows syncs to a local folder

---

## Uploading existing photo collections

```bash
federver → 9 → Upload photos
```

Point it at any folder. It uploads recursively and skips duplicates automatically (by file hash). Run it from multiple sources — Immich won't create duplicate entries.

---

## When is it safe to delete from your phone?

**After you verify the photo is on the server.**

| Scenario | Safe? |
|----------|-------|
| Photo shows green checkmark in Immich app | Yes |
| Immich app says "All backed up" | Yes |
| You haven't opened the Immich app recently | **No** |
| You're not on WiFi | **No** |

### Recommended approach

Let auto-backup run for a week or two, verify your timeline in the web UI, then delete in bulk.

---

## Organizing your photos

- **Timeline** — all photos sorted by date, newest first. Builds automatically.
- **Albums** — create manually or let Immich auto-create by date/location.
- **Favorites** — star photos for quick access.
- **Archive** — hide from timeline but keep in search/albums.
- **Trash** — recoverable for 30 days.

---

## Finding photos

- **Smart search** — type "beach sunset", "birthday cake", "dog" etc. ML-powered, runs locally.
- **By date** — click month/year in timeline
- **By person** — click a face in People
- **By location** — Map view
- **By camera** — filter by camera model

---

## Face recognition

Immich scans every photo for faces locally using the ML container.

1. After upload, faces are detected and grouped by similarity
2. You name each person once — Immich tags all matching faces
3. New photos of that person are tagged going forward

**Tips:** merge duplicate groups, hide non-person faces (paintings, TV screens).

---

## Duplicates

Immich detects duplicates by file hash. Go to Duplicates in the sidebar, review groups, keep the best version.

---

## Sharing

- **Shared albums** — share with other Immich users
- **Shared links** — shareable URL with optional expiry and password, no account needed
- **Multi-user** — each family member gets their own library

---

## Background jobs and processing

After uploading, Immich processes photos in the background:

| Job | What | Timeline |
|-----|------|----------|
| Generate Thumbnails | Preview images | Minutes — photos appear as these complete |
| Extract Metadata | EXIF data | Fast |
| Smart Search | ML content indexing | Hours for large imports |
| Face Detection + Recognition | Find and group faces | Hours (~1-2 sec per photo) |
| Video Transcoding | Convert HEVC to H.264 | Depends on video count |

Check progress at Administration → Jobs. All jobs resume where they left off after restart.

---

## Video playback issues

iPhone videos (HEVC/H.265) may not play in browsers on Linux. Fix: Administration → Video Transcoding → enable, set codec to H.264. Transcoded copies are stored separately from originals.

---

## Storage and architecture

### What's stored where

| .env variable | Contents | Used by |
|---------------|---------|---------|
| `FILES_LOCATION` | Base data directory | FileBrowser root |
| `MEDIA_LOCATION` | Videos, files (FileBrowser) | FileBrowser |
| `MUSIC_LOCATION` | Music library | Navidrome |
| `UPLOAD_LOCATION` | Original photos, thumbnails, encoded videos | Immich |
| `DB_DATA_LOCATION` | PostgreSQL database (faces, search, albums, accounts) | Immich |

Every part of federver reads `.env` the same way: a line must start with the key (a `#KEY=...` comment is ignored), a quoted value runs to its closing quote, and an unquoted value stops at a trailing ` # note`. When federver writes a path that needs it (it contains ` #`, or starts or ends with a space) the value is quoted for you. If a key is missing, the defaults are the ones Deploy writes for `/mnt/data` (`FILES_LOCATION=/mnt/data`, `MEDIA_LOCATION=/mnt/data/media`, `MUSIC_LOCATION=/mnt/data/media/My Music`, `UPLOAD_LOCATION=/mnt/data/immich/upload`, `DB_DATA_LOCATION=/mnt/data/immich/postgres`), which is also what `.env.example` holds.

### Default layout

```
data/                    <- FILES_LOCATION (FileBrowser root)
├── media/               <- MEDIA_LOCATION (FileBrowser)
│   ├── My Music/        <- MUSIC_LOCATION (Navidrome)
│   ├── movies/
│   └── shows/
├── files/               <- your private files (FileBrowser only)
└── immich/              <- UPLOAD_LOCATION + DB (Immich only, leave alone)
    ├── upload/
    └── postgres/
```

### How FileBrowser and Navidrome share media

- **FileBrowser** mounts `FILES_LOCATION` as `/srv` — sees everything (media, files, immich)
- **Navidrome** mounts `MUSIC_LOCATION` as `/music` — sees your music library only

Upload music via FileBrowser into `media/My Music/`, it appears in Navidrome automatically.

Videos are not streamed via a dedicated service. Download them from FileBrowser and play in VLC.

### Storage growth

Expect ~20-30% overhead on top of your original library for thumbnails and previews.

### Docker containers (Immich only)

| Container | Purpose | RAM |
|-----------|---------|-----|
| `immich_server` | Web UI, API | ~500 MB |
| `immich_machine_learning` | Faces, search | ~1-2 GB |
| `immich_redis` | Job queue | ~50 MB |
| `immich_postgres` | Database | ~200-500 MB |

---

## Backup and restore

### What to backup

**Both the photos and the database.** Photos without the database = unsorted files. Database without photos = empty references. The backup grabs both (you can also pick just one).

### How to backup

```bash
federver → 9   (the Backup items)
```

The Manage Immich menu is grouped under the subheaders Immich, Photos, Backup - One-time and Backup - Scheduled:

```
  ── Immich ──
  1)  Status                      ← containers, storage, recent errors
  2)  Update                      ← pull new Immich images, apply
  3)  Install                     ← check Docker, first-time config, pull images
  4)  Config                      ← change the photo storage location
  ── Photos ──
  5)  Upload photos               ← bulk-upload a folder on the server (Immich CLI)
  6)  Fix Google Photos metadata  ← Takeout export: dates and GPS
  ── Backup - One-time ──
  7)  Back up now                 ← copy photos + database to a drive now
  ── Backup - Scheduled ──
  8)  Set up                      ← weekly systemd timer, no downtime
  9)  Status                      ← schedule, next/last run, recent runs
  10) Run now                     ← start a backup in the background
  11) Remove                      ← delete the schedule (keeps files)
  0)  Back
  Start / Stop / Restart: federver → 7 (Manage services)
```

**Neither stops the server** — your photos stay online the whole time. Photos are copied live, and the database is dumped while it runs (a consistent snapshot).

**One-time** then asks *what* to back up — **Both** (default), **Photos only**, or **Database only** — and a destination (if a schedule exists, Enter keeps its destination, so the library is copied once, not twice). For photos it asks the one copy-mode question used everywhere in federver: Enter = **append only** (keep everything on the backup), or type `delete` for a **mirror** (exact copy, removes files deleted from source). A mirror is held to the same safety as a sync: it is refused when the photo source is empty, missing or on a drive that is not mounted, it previews what it would delete (grouped by top-level folder, full list in a file), and a big deletion needs the exact count typed. The backup script refuses a mirror on its own too, even if called by hand. Incremental after the first run. When it finishes you get a result screen: `✓ Backup complete - HH:MM, took Ns`, then `Saved to` (the `immich/` folder), `Photos` (size and what was added or already up to date), `Database` (the dump's file name and size), `Settings` (`.env copied`) and `How to restore: customer guide → "Restore Immich"`. (This is the *Immich* one-time backup — distinct from the generic rsync at `federver` → 16 → 4.)

**One backup, one script.** One-time and scheduled run the *same* script (`/usr/local/bin/immich-backup.sh`; `--once --dest <dir> --scope photos|db|both [--mirror]` is the one-time form), so they write the same layout and skip the same regenerable folders. Under the destination, both put everything in `<dest>/immich/`: `photos/` (originals), `db/` (`immich-db-*.sql.gz`, owner-only; `db/postgres/` when Immich was stopped and the data directory was copied), and for one-time also `immich/.env` (so a restore knows the database password). Older one-time backups were written to `<dest>/privcloud-backup/`; when the destination still has that folder, the one-time backup tells you it is the old layout — it is never deleted for you, remove it by hand once you have checked the new `immich/` folder. A destination under `/mnt`, `/media` or `/run/media` must be on a mounted drive (the folder it sits in is checked, so a not-yet-created subfolder of a mounted drive is fine): with the drive unplugged, both the scheduled and the one-time backup refuse with `Backup SKIPPED - destination <dir> is not on a mounted drive`, write nothing, and Status shows that reason — they never fill the system disk.

**Backup - Scheduled → Set up** creates an automatic backup (daily at 3am, keep 7 days; or weekly, keep 3 weeks) that runs the *same* schedule as `federver` → 16 → 5 (one source of truth, no double-runs), backs up database + photos every run, catches up if the server was off, and retries on failure. It defaults the destination to the destination already configured in the installed schedule (so pressing Enter when re-running Set up keeps it and never repoints the job at a fresh, empty folder), and only on a first setup to an external/USB drive; it warns if you point it at the same drive as your photos (a single disk failure would lose both). Right after setup it offers to **run the first backup now** so you can confirm it works instead of waiting for the next scheduled time; it waits with a live `Running the first backup… 1m 05s` ticker and then shows the same result screen (Ctrl-C only stops the waiting, the backup keeps running; its result is under `federver` → 9 → 9). If that first backup fails, Set up still keeps the schedule but warns and ends FAILED, and the retry is `federver` → 9 → 10 (Run now). Set up generates the script fresh every time (nothing is patched in place, so any destination path works) and writes the settings the script needs to `/etc/immich-backup.conf` (destination, retention, repo path — readable by everyone, no secrets). The photo location is read from your `.env` at every run, so moving the photos (`federver` → 9 → Config) needs no re-Set-up. If **Status** says `outdated - run Set up again`, the installed script is from before this layout: it keeps running as it was, and Set up (Enter keeps the destination) upgrades it. **Status** shows *your Immich backup* — schedule (short form, e.g. `weekly Sun 03:00` or `daily 03:00`), next run (`next: 2026-11-29 03:00`, always `YYYY-MM-DD HH:MM`), and a recent-runs history — in the **same table layout** as `federver` → 16 → 1 (and points you there for everything else scheduled on the server), whether the backup runs as a systemd timer or a root cron job. **Remove** first lists exactly what it will delete (the timer and its cadence, the service, the script, and any legacy cron line) — there's only one Immich backup schedule, so this is a confirmation, not a chooser — then deletes the schedule while keeping your backup files.

> **Tip:** an external/USB drive is the point — a backup on the same disk as your photos dies with that disk.

### How often

- Set up **Backup - Scheduled → Set up** once and forget it (daily or weekly)
- Run **One-time** before big imports and before OS upgrades

---

## Restore Immich

Use this to bring Immich back from a backup: after a disk failure, or to move to a new machine. A finished backup screen points here. Everything comes back — faces, albums, search, sharing.

What you need: the `immich/` folder from your backup drive (`photos/`, `db/` and, for one-time backups, `.env`).

1. Install Immich on the machine: `federver` → 9 → 3 (Install). Point its config at where the photos should live and make sure `DB_PASSWORD` matches the `.env` saved in the backup.
2. Copy the photos back: everything in the backup's `photos/` goes into the photo library folder (the `UPLOAD_LOCATION` in the config).
3. Start Immich: `federver` → 7 → 2 (Start).
4. Load the database. It depends on what your backup holds in `db/`:

   **A dump (`immich-db-<date>.sql.gz` — what scheduled backups and a one-time backup with Immich running produce):** load the newest one, replacing the file name below with yours:
   ```bash
   gunzip -c immich-db-<date>.sql.gz | docker exec -i immich_postgres psql -U postgres
   ```

   **A `db/postgres/` folder (a one-time backup made while Immich was stopped; older backups have `postgres/` at the top):** stop Immich (`federver` → 7 → 3 (Stop)), copy `db/postgres/` over the database folder (`DB_DATA_LOCATION` in the config), then start Immich again (`federver` → 7 → 2 (Start)). No dump to load.

When moving to a new machine, stop Immich on the old one first (`federver` → 7 → 3 (Stop)) so the copy is complete.

---

## Day-to-day usage (Immich)

1. Take photos normally
2. Open Immich app occasionally — photos sync over WiFi
3. Browse/organize at http://localhost:2283
4. `federver` → 7 → 3 (Stop) when done (or leave running)

ML processing resumes where it left off on next start.

---

## Troubleshooting (Immich)

### Immich Start hangs or times out

Run `federver` → 9 → Status — it now shows container health and recent errors from logs. Common causes:
- Port 2283 in use
- Not enough RAM
- Docker not running

### Password authentication failed

If you see `password authentication failed for user "postgres"` in logs, the `.env` password doesn't match what the database was initialized with. Find the original password (check old `.env` files or backups) and update `.env` to match. You **cannot** change the database password by just editing `.env` — the password is baked into the Postgres data directory when first created.

### Photos not showing up

Check Administration → Jobs → Generate Thumbnails. Photos appear in the timeline only after thumbnails are generated.

### Face recognition not working

Check Administration → Jobs → Face Detection. Large imports take hours to process.

### Videos won't play

Enable transcoding: Administration → Video Transcoding → H.264.

### Wrong dates

Run `federver` → 9 → Fix Google Photos metadata on Google Takeout exports before uploading. For other sources, check if files have EXIF data.

### Immich won't start right after a major update

Immich is pinned to its major tag (`IMMICH_VERSION=v3`), so a breaking major won't arrive on its own — but when you **deliberately** bump the major (e.g. `v3` → `v4` in `~/privcloud/.env`), it can need a one-time, ordered database migration first. (v3 itself replaced the pgvecto.rs database engine with VectorChord.)

If `immich_server` is down after you bump the major and `docker logs immich_server --tail 40` mentions the vector extension:
1. Back up first: `docker exec immich_postgres pg_dumpall -U postgres | gzip > ~/immich-db-backup.sql.gz`
2. Set the database image in `~/privcloud/docker-compose.yml` to the new version's bundled dual-extension image (check the Immich release notes / their `docker-compose.yml`).
3. Pin `IMMICH_VERSION` back to the **last working major** (e.g. `v3`), `docker compose up -d`, and let it migrate.
4. Once healthy, set `IMMICH_VERSION` to the new major and `docker compose pull && docker compose up -d`.

For the v2→v3 (pgvecto.rs → VectorChord) specifics, see the [Immich database docs](https://docs.immich.app/administration/postgres-standalone/).

### Container keeps restarting

Run `docker logs <container_name> --tail 20` to see the error. Common causes:
- Wrong password (postgres)
- Disk full
- Docker API version mismatch (Watchtower — set `DOCKER_API_VERSION=1.40`)

---

## Privacy and security

### What stays local

- All photos — on your drive, never uploaded
- Face recognition — ML runs locally
- Smart search — CLIP model runs locally
- Database — PostgreSQL on your machine

### What goes over the network

- Phone ↔ server: photos sync over local WiFi
- Docker image pulls during install/update
- Nothing else — no telemetry, no analytics

### Accepted security tradeoffs (by design)

A couple of things a formal security audit will flag. They're **deliberate choices**, sound for a self-hosted home server — documented here so they're on the record, not because they need fixing.

**1. Service UIs are reachable on your LAN over plain HTTP.** Immich (`2283`), Navidrome (`4533`), FileBrowser (`8080`), and Uptime Kuma (`3001`) listen on all interfaces, and `federver`'s firewall opens those ports to your local network — so any device on your home WiFi can reach them, unencrypted.

- *Why this is fine:* your home LAN is the trust boundary, and **Tailscale** (`federver` → 8) gives you encrypted access both at home and away — that's the intended path in and out. The Postgres database is **not** exposed on any port (containers only). Locking the UIs to Tailscale-only would add real friction for little gain on a trusted home network, so we don't.
- *Still do this:* set a strong password on every UI (FileBrowser's is auto-generated at deploy → `~/.privcloud/filebrowser.pass`; the rest you set on first visit), and **never port-forward these ports to the public internet** — use Tailscale for remote access.

**2. Containers auto-update to the latest images (Watchtower).** The stack pins floating tags (`:latest`, and Immich to its major tag `:v3`) and Watchtower pulls newer versions nightly at 4am. An audit calls this an unpinned-dependency / supply-chain risk.

- *Why this is fine:* every service here — Immich, Navidrome, FileBrowser, AdGuard, Uptime Kuma — is widely adopted and actively maintained. A faulty release is caught and rolled back fast because so many people run them, and auto-updates mean you get security patches without lifting a finger. Pinning would trade that away. The convenience and free security patching outweigh the low risk of a bad upstream push (which you can roll back anyway).
- *Majors stay a manual gate:* Immich is pinned to its **major** tag (`IMMICH_VERSION=v3`), so Watchtower auto-applies every `v3.x.y` patch and minor but will **not** jump to a breaking major (v4) on its own. Crossing to the next major is a deliberate one-line change (`v3` → `v4` in `~/privcloud/.env`) done after reading the release notes — because a major can need a one-time, ordered database migration (v3 itself dropped pgvecto.rs for VectorChord). Postgres and Redis are version-pinned too, so the database engine never changes underneath you by surprise.

---

# Home server setup

Everything below is for the **full server** mode using `federver`.

---

## Hardware selection

### Minimum specs

- **CPU:** Intel i3 6th gen+ or i5 4th gen+ (need 4+ threads for Immich ML)
- **RAM:** 8GB minimum, 16GB recommended (Immich ML)
- **Storage:** 128GB+ for OS + Docker, external drive for data
- **Form factor:** Mini PC / USFF ideal (low power, quiet, small)

### Recommended

HP ProDesk 400 G4 DM or similar refurbished mini PC. Available on Refurbed/eBay for ~€100-120. These are enterprise-grade, quiet, low power (~35W), and have USB 3.0 for external drives.

### RAM upgrade

The G4 DM has 2 SO-DIMM slots. Get **2x8GB** (dual channel) rather than 1x16GB — dual channel gives ~20% better memory bandwidth. DDR4 2666MHz is backward compatible with 2400MHz motherboards — it just runs at the lower speed.

### External storage

Use a 2.5" SATA drive in a USB 3.0 enclosure (Orico, ~€10). Format as ext4 (not NTFS — causes permission issues with Docker). USB 3.0 is plenty fast for photo serving and media streaming.

### Intel processor naming

- `i3-8100T` = 8th gen i3, T suffix = low power
- `i5-6500` = 6th gen i5, no suffix = standard
- Generation is the first digit(s) after the dash

---

## Server setup walkthrough

### Before you start

- USB stick (8GB+) for Fedora installer
- Ethernet cable (more reliable than WiFi for server)
- Monitor + keyboard (only for initial setup)
- Download Fedora XFCE Spin (x86_64 ISO)

### Flash and install

```bash
# From your laptop — flash ISO to USB
sudo dd if=Fedora-Xfce-Live-43.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Boot from USB (F9 on HP for boot menu), install Fedora. Use automatic partitioning — the entire internal drive is for the OS. Data goes on the external USB drive.

### Run setup

```bash
git clone https://github.com/hamr0/privcloud.git
cd privcloud
federver
```

**Step 1 (with monitor):** Pick option 1. Enables SSH, sets hostname, auto-login. Note the IP. Unplug the monitor.

**Step 2 and everything after:** Always run `federver` from **your laptop**. Clone privcloud on the laptop too (`git clone https://github.com/hamr0/privcloud.git`). The first laptop run asks for your **server's username and IP** (the ones from step 1) so it knows where to SSH — these are saved to `~/.config/federver/config` and never asked again. (You can also pre-set them with `SERVER_USER` / `SERVER_IP` environment variables.) Then run `federver` → 2 first (copies SSH key, disables password login). Back up the key in `pass`. After that, every step runs from the laptop — server commands auto-SSH to the server, laptop commands run locally. Both machines need the repo.

If you run `federver` on the server by mistake, it shows a reduced menu with only step 1 (bootstrap), Status, Power, and Emergency restart — and a note to run from the laptop for the full menu. No errors, just a redirect.

**Emergency restart (`e` on the server menu):** if DNS breaks because AdGuard stopped (you can't SSH from the laptop because domain names don't resolve), walk to the server, open a terminal, run `federver`, pick `e`. It restores systemd-resolved as a DNS fallback, starts all containers (compose stack + standalone AdGuard/Syncthing/Samba, each with autostart switched back on), and re-disables the stub once AdGuard is back. One action, everything recovers. Confirms with `[Y/n]` before proceeding.

**Steps 3-9 + Extras:** Go through each step:

- **3-4:** System update + auto-updates (userspace security only — kernel is excluded so the server never auto-reboots into an untested kernel while you're away; update kernels manually with `sudo dnf upgrade kernel` + reboot when you're home)
- **5:** Docker — **log out and SSH back in after this** (docker group)
- **6:** Manage firewall → 4 (Apply defaults) — opens service ports locally, trusts Tailscale
- **7:** Manage services — **autostart follows your last action**, for every container (compose services and the standalone AdGuard, Syncthing and Samba alike), one container or All: **Stop** turns autostart off and stops it, so it stays down after a reboot; **Start** and **Restart** both turn autostart on and run it, so a container you stopped earlier and then restarted comes back after a reboot too. Each action reads the container's state and restart policy back and reports a failure (container missing, Docker down, a step refused) instead of saying "complete". Status marks a stopped container whose autostart is off as `stopped (autostart off)`, so a deliberate stop is visible before you reboot. If sudo is refused (wrong password, not allowed) the action says `sudo failed (wrong password or not allowed) - nothing changed` and stops; it no longer blames Docker (`docker is not reachable` now means Docker really cannot be queried).
- **7:** Manage services → 6 (Deploy / redeploy) — asks for base data path, starts all services. Shows setup instructions for each service.
- **9 / 16:** Immich backup — see [Backup and restore](#backup-and-restore). Log rotation (Docker logs capped at 10MB per container) is installed by Deploy above.
- **8:** Manage Tailscale → install — create account at login.tailscale.com first, then approve the server. Install Tailscale on phone/laptop with same account.
- **12:** Manage storage → 2 (Mount USB drive) — plug in first, pick the partition (ignore nvme). Or skip: data lives on the internal drive.

### Dry-run mode

`./setup.sh --dry-run` walks the menu and prints each state-changing command (sudo, sg, curl, rsync, tailscale up/down) instead of executing it. Safe way to review the flow of any option without touching the system. Read-only queries (hostname, `tailscale ip`, `docker ps`) still execute so display logic works. From the laptop, `--dry-run` propagates across the SSH hop to the server.

### BIOS setup

After setup, enter BIOS (F10 on HP) and set **After Power Loss → Power On**. Now the server auto-starts after power outage.

---

## Service setup

After step 7 (services deploy), configure each service in your browser. Run `federver` → **s** for URLs.

### Immich (port 2283)

1. Open in browser, create admin account
2. Install Immich app on phone:
   - **iPhone:** [App Store](https://apps.apple.com/app/immich/id1613945652)
   - **Android:** [Play Store](https://play.google.com/store/apps/details?id=app.alextran.immich)
3. In the app: enter server URL (`http://<server-ip>:2283`), log in, enable auto-upload
4. If migrating: use `federver` → 9 → Upload photos or Fix Google Photos metadata for Google Takeout

### Navidrome (port 4533)

1. Open `http://<server-ip>:4533` in browser, create admin account
2. Music is automatically scanned from the `MUSIC_LOCATION` folder
3. Install **Arpeggi** on iPhone (free, App Store) for mobile playback:
   - Supports background playback and offline caching via Subsonic API
   - Server URL: `http://<server-ip>:4533`
   - Log in with your Navidrome credentials
4. Upload music via FileBrowser into `media/My Music/` — Navidrome picks it up automatically
5. **Smart playlists (auto-installed):** deploy drops self-updating playlists into `media/My Music/Playlists/` — **Daily Mix**, **Rediscover**, **On Repeat**, **90s**, **2000s**, **Throwback**, and **Surprise Me**. Navidrome builds them from your own library, play history (play counts, "loved" tracks), and `year` tags, refreshing them on each scan. They appear under **Playlists** in Navidrome and Arpeggi. To tweak the rules or add your own, edit the `.nsp` files in `media/My Music/Playlists/` via FileBrowser (one JSON file = one playlist; see `tools/navidrome/README.md`). The decade/throwback lists need `year` ID3 tags; if empty, tag the library with MusicBrainz Picard. Note: smart playlists are a server-side feature — Arpeggi can *play* them but can't create or edit them from the app.

### FileBrowser (port 8080)

1. Login: user `admin`. The password is randomly generated during deploy and saved to `~/.privcloud/filebrowser.pass` on the server. Retrieve it with `cat ~/.privcloud/filebrowser.pass`. It's also printed once at the end of step 7 (Deploy services).
2. Change the password if you want (Settings → Profile) — then you can delete `~/.privcloud/filebrowser.pass`
3. You'll see:
   - `media/` — videos, music, files (music also visible to Navidrome)
   - `files/` — your private files, docs (create this folder)
   - `immich/` — photo backup data (leave alone, managed by Immich)

### Uptime Kuma (port 3001)

1. Open Uptime Kuma in your browser (port 3001)
2. Create admin account
3. Click **"Add New Monitor"** for each service:

| Name | Type | URL |
|------|------|-----|
| Immich | HTTP(s) | `http://<server-local-ip>:2283/api/server/ping` |
| Navidrome | HTTP(s) | `http://<server-local-ip>:4533` |
| FileBrowser | HTTP(s) | `http://<server-local-ip>:8080` |

**Important:** Use the server's local IP (e.g. `192.168.1.50`), not `localhost`. Uptime Kuma runs inside Docker where `localhost` refers to the container itself, not the server.

4. Optional: go to **Settings → Notifications** to add alerts:
   - **Telegram:** create a bot via @BotFather, get the token and chat ID
   - **Email:** enter SMTP settings for your email provider
   - You'll get notified instantly if any service goes down

---

## Tailscale remote access

Tailscale creates a private encrypted network between your devices. No port forwarding, no dynamic DNS.

### How it works

```
Your phone ──── Tailscale network ──── Your server
Your laptop ───┘                       (at home)
```

Every device with Tailscale installed and logged into the same account gets a private IP (100.x.x.x). These work from anywhere — coffee shop, office, mobile data.

### Setup

1. Create free account at [login.tailscale.com](https://login.tailscale.com)
2. Run `federver` → **10** from your laptop. The step installs and authenticates *both sides* in one shot:
   - **Laptop:** `sudo dnf install tailscale` + `systemctl enable --now tailscaled` + `sudo tailscale up` (prints an auth URL — click, approve)
   - **Server:** SSHes in and does the same flow for the server, printing the server's auth URL too
3. For phones / Mac / Windows (can't automate), install manually:
   - **iPhone/Android:** "Tailscale" from App Store / Play Store, log in with same account
   - **Mac:** [tailscale.com/download](https://tailscale.com/download)
   - **Windows:** [tailscale.com/download](https://tailscale.com/download)

### Access from anywhere

MagicDNS is enabled by default — use `federver` as the hostname instead of an IP:

```
http://federver:2283   Immich
http://federver:4533   Navidrome
http://federver:8080   FileBrowser
http://federver:3001   Uptime Kuma
ssh <user>@federver   SSH
```

Works from any device with Tailscale installed and logged into the same account. If `federver` doesn't resolve, use the Tailscale IP (`100.x.x.x`) from the Machines tab at [login.tailscale.com](https://login.tailscale.com).

Free for up to 100 devices.

### Family / multi-device access

Each device that needs remote access needs Tailscale installed and logged into the **same account**. For family members:

1. They download Tailscale on their phone
2. Log in with your Tailscale account
3. They can now access all services via `http://federver:<port>`

Tailscale only routes traffic to your server — it does NOT route all their internet through a VPN. Normal browsing, apps, everything else goes through their regular connection.

### Submenu (`federver` → 8 after install)

Re-running option 8 from the laptop once both sides are installed shows a unified status (for the laptop and the server: State, IP, and Key expiry; plus the server hostname) and a both-sides management submenu:

1. **Refresh status** — both sides
2. **Connect both** — `tailscale up` on laptop + server
3. **Disconnect both** — `tailscale down` on both (stays disconnected until you Connect again)
4. **Restart both** — `systemctl restart tailscaled` on both
5. **Re-authenticate server** — SSHes to server and runs `tailscale up` with a new login URL
6. **Uninstall both** — removes Tailscale from the **server first, then the laptop** (so a laptop that reaches the server over Tailscale doesn't cut its own route). Typed-name confirmation; the result is verified per side ("Server: removed" only once the `tailscale` binary is really gone). If the server half fails, the laptop half still runs and the menu says the server half was not completed. Phones untouched.

**Roaming guard.** When the laptop reaches the server over Tailscale (away from home, `SERVER_IP` swapped for `SERVER_HOST_TS`, or any `100.64.0.0/10` address), uninstalling both or the server side is **refused** before the confirm and nothing is changed (the laptop is not touched either), because removing Tailscale there would cut the very connection the command runs over. Run it from home (LAN) or on the server itself. Laptop-only removal still works but warns that the connection will drop.

**Opening option 8 never installs by itself.** With neither side installed it says "Tailscale isn't installed." and asks `Install it now? [y/N]` (Enter = no). With exactly one side present it shows `Laptop:` / `Server:` and offers `1) Install the missing side`, `2) Uninstall the remaining side`, `0) Back`. If the server can't be reached it says so and changes nothing. Syncthing (option 12) behaves the same way.

When run directly on the server, option 8 opens a server-only submenu instead.

### Logged out and key expiry

"Connected" means Tailscale's `BackendState` is `Running` — up **and** logged in. When a node key expires, `tailscaled` keeps running and `tailscale ip -4` still prints the last address, but the node is `NeedsLogin`: phones can no longer reach `federver` and AdGuard DNS over Tailscale stops answering. `federver` therefore shows that case in red as **logged out (run: sudo tailscale up)** (adding "key expired" when the key's days-left is zero or below), prints `IP: -` instead of the stale address, and Save to pass skips the Tailscale IP and URLs rather than storing it.

The `federver` → 8 views show a `Key:` row (expiry date and days left) for the laptop and the server, and the main Status page (`s`) shows `TS key:` — yellow under 30 days, red once expired, "never expires" if expiry is disabled for the machine. For the server, both views also print where to switch expiry off: login.tailscale.com/admin/machines → the machine → ⋯ → **Disable key expiry**, so a headless server doesn't silently drop off the tailnet. Days left round **up** (12 hours left reads `1 days`, not expired), so `expired` means the key really has expired.

---

## WireGuard VPN

WireGuard routes ALL your device traffic through the server. Unlike Tailscale (which only lets you access the server), WireGuard makes your phone/laptop appear to be on your home network from anywhere.

### Tailscale vs WireGuard

| | Tailscale | WireGuard |
|--|-----------|-----------|
| **Purpose** | Access your server remotely | Route all traffic through server |
| **Setup** | Easy (managed service) | Step 10 handles everything |
| **Privacy** | Only server traffic | All internet traffic encrypted |
| **Geo-restrictions** | No help | Bypass (appear to be at home) |
| **Public WiFi** | Server access only | Full protection |
| **Can coexist** | Yes | Yes |

### Setup

Run `federver` → **10**. The script:

1. Installs WireGuard and generates server keys
2. Asks how many devices (phone, laptop, etc.)
3. Generates a config + QR code for each device
4. Configures firewall and IP forwarding

### Connecting devices

**Laptop (Linux):**
1. Get `fedvpn` from the server: `scp <user>@<server-ip>:~/privcloud/fedvpn /tmp/fedvpn && sudo cp /tmp/fedvpn /usr/local/bin/fedvpn && sudo chmod +x /usr/local/bin/fedvpn`
2. Get config: `federver` → **10** → **3** (show peer config) on server, copy it
3. Run `fedvpn` → **1** (setup) → paste config → Ctrl+D
4. Connect: `fedvpn` → **2** or `fedvpn start`
5. Disconnect: `fedvpn` → **3** or `fedvpn stop`

**iPhone/Android:** Install "WireGuard" from App Store / Play Store. Get QR from `federver` → **10** → **3** on server.

**Mac:** Install WireGuard (`brew install wireguard-tools` or App Store). Get config from `federver` → **10** → **3**, save to file, import.

### Managing peers

Run `federver` → **10** again. It detects WireGuard is already installed and offers:

1. **Status** — interface state, peer handshakes, transfer
2. **Add new peer** — generates keys, shows device-specific instructions (phone QR, Linux/Mac config)
3. **Show peer config** — retrieve an existing peer's config (to set up a new device or re-paste)
4. **Remove peer** — revoke a lost/retired device. Lists current peers, pick a number, confirms, deletes the `[Peer]` block from `wg0.conf` and the client `.conf` file, then hot-reloads without dropping other peers' connections.
5. **Reinstall** — regenerates all keys (existing peers stop working)
6. **Uninstall** — removes wg-quick and the package (typed-name confirm; configs kept at `/etc/wireguard`)

Adding and removing peers uses `wg syncconf` for a live reload, so other connected devices stay up.

Configs saved in `/etc/wireguard/`. Check status: `sudo wg show`

### fedvpn — laptop VPN client

`fedvpn` is a CLI tool that runs on your laptop to manage the WireGuard connection:

```
fedvpn           # interactive menu
fedvpn start     # connect
fedvpn stop      # disconnect
fedvpn status    # show connection info
```

**First-time setup:** `fedvpn` → 1 (setup) — installs WireGuard, asks you to paste the config from the server.

**How it works:** disables IPv6 on connect (prevents traffic leaking outside the tunnel), re-enables on disconnect.

**Install fedvpn on laptop:** copy from server with `scp <user>@<server-ip>:~/privcloud/fedvpn /tmp/fedvpn && sudo cp /tmp/fedvpn /usr/local/bin/fedvpn && sudo chmod +x /usr/local/bin/fedvpn`

### Important notes

- **WireGuard uses local IP as endpoint** — it only works on your home network by default. For remote WireGuard, set up port forwarding on your router (port 51820/udp → server IP).
- **Tailscale and WireGuard serve different purposes** — Tailscale for accessing the server from anywhere, WireGuard for routing all traffic through the server (privacy, public WiFi).
- **Don't use both simultaneously** — Tailscale IP as WireGuard endpoint creates routing loops.

---

## AdGuard Home DNS ad blocker

Network-wide DNS ad and tracker blocker. Runs in Docker on the server, catches ads before they even download. One install, covers every Tailscale-connected device — phone, laptop, iPad — at home and roaming.

### What it does (and doesn't)

**Blocks at the DNS layer.** When an app or browser asks "what's the IP for `doubleclick.net`?", AdGuard answers "nothing there" and the ad request never leaves your device.

**Good at:** third-party ads, tracker networks, telemetry, smart TV phone-home, app analytics, most open-web ad networks. Typical block rate: 15–30% of all DNS queries.

**Bad at:** first-party ads on Reddit, YouTube, Facebook, Instagram, Buzzfeed, Twitter/X. These are served from the same domain as the content, so DNS can't tell ads apart from real requests. For those, use uBlock Origin in your desktop browser and apps like ReVanced / SmartTube on mobile.

### Install

`federver` → **11**.

The step flow:

1. **Tailscale pre-check.** If Tailscale isn't installed, or is installed but not logged in (`NeedsLogin`, e.g. an expired node key), the step stops and offers to send you to step 8 first (recommended) or continue anyway for manual per-device DNS.
2. **systemd-resolved cleanup.** Fedora binds port 53 to `systemd-resolved`'s stub listener by default. The step explains exactly what it's going to change (`DNSStubListener=no` drop-in, `resolv.conf` symlink, `systemd-resolved` restart) and asks `Disable the stub listener and continue? [Y/n]` before touching anything. Local name resolution keeps working afterward — just not on port 53.
3. **Firewall.** Opens 53/udp, 53/tcp, 80/tcp.
4. **Minimal config pre-seed.** Writes a three-line `/opt/adguard/conf/AdGuardHome.yaml` that sets `http.address: 0.0.0.0:80`. AdGuard's own first-run wizard then runs on port 80 instead of its hardcoded default of port 3000 — so there's no port-3000 detour.
5. **Container start.** Launches `adguard/adguardhome:latest` with `--network=host` and `--restart=unless-stopped`, volumes under `/opt/adguard/{work,conf}`.
6. **Finish AdGuard's wizard in the browser.** The step prints an ACTION NEEDED block pointing at `http://<server-ip>` and waits for you to press Enter. You open the URL, click through AdGuard's native setup wizard (leave everything at defaults → Next → Next → create admin username + password → Finish), come back to the terminal, press Enter.
7. **Tailscale guidance.** Prints the click-by-click steps to point tailnet DNS at AdGuard (see next section).

Total user input: two Enter/Y confirmations in the terminal plus AdGuard's own 4-screen setup wizard in the browser. Admin credentials are set in the wizard, not in the terminal.

### Point devices at AdGuard (via Tailscale)

The install step prints this block when Tailscale is installed and logged in (`Running`). This is the only rollout path we recommend — router-level DHCP DNS overrides are unreliable (many ISP routers reject LAN IPs), and per-device manual DNS leaks around IPv6 settings on Linux and Private Relay on iOS.

1. Open [https://login.tailscale.com/admin/dns](https://login.tailscale.com/admin/dns)
2. Under the **DNS** tab → **Nameservers** → **Global nameservers** → **Add nameserver** → **Custom**
3. Enter the server's **tailnet IP** (shown at the end of the install step, or get it with `tailscale ip -4` on the server)
4. **Save**
5. Toggle **Override local DNS** ON

Every tailnet device now uses AdGuard automatically. Roaming too — works from a coffee shop the same way it works at home.

### Dashboard

[http://federver](http://federver) — log in with the admin credentials you entered during the install step.

**Query Log** tab shows every DNS lookup in real time, with blocked entries highlighted red. Good sanity check that it's actually doing something. Browse a news site for a minute, then check — you'll see a stream of blocked tracker domains.

**Dashboard** tab shows totals: queries per hour, block percentage, top blocked domains, top clients.

### Troubleshooting

- **Query log is empty** — your device isn't sending DNS through AdGuard. Check Tailscale admin console has **Override local DNS** on, and that the device is connected to the tailnet.
- **Some sites look broken** — a filter list may be over-blocking. Click the blocked entry in Query Log → **Unblock** to whitelist that domain.
- **Container is restarting** — something else is holding port 53. Run `sudo ss -tulpn | grep ':53 '` to find it. Usually systemd-resolved; the install step should have disabled it.
- **Still seeing ads on Reddit/YouTube** — expected, these are first-party ads. DNS can't block them. Use uBlock / ReVanced / SmartTube.
- **Pages load their shell but pieces never finish (images/scripts stuck "loading" forever)** — this is **not** a network, Tailscale, or ISP problem; it's AdGuard's upstream DNS silently failing on individual queries. Check `docker logs adguard | grep EOF` for `exchange failed upstream=... err="unexpected EOF"`. If you see it: your **upstream is set to DNS-over-HTTPS (`https://.../dns-query`)** — DoH's persistent connections are known to break this way against some resolvers (confirmed against Quad9's `dns10.quad9.net` on this project). Fix: switch to **plain DNS**, see below. Don't chase this as a Tailscale/router issue first — confirm the `unexpected EOF` pattern in the AdGuard logs before looking anywhere else.

### Upstream + fallback DNS (resilience)

**Use plain DNS, not DNS-over-HTTPS.** An earlier version of this guide recommended DoH upstreams (`https://.../dns-query`) for encryption — in practice, AdGuard's DoH client hit persistent-connection failures (`unexpected EOF`) against Quad9's DoH endpoint that silently killed individual lookups, which showed up as half-loaded pages, not an obvious DNS error. A one-off `curl` to the same DoH endpoint always worked instantly — only AdGuard's long-lived HTTP/2 client hit the bug. Plain DNS (stateless UDP) has no persistent connection to go stale, so this failure mode doesn't exist. You lose upstream-query encryption from your ISP; ad-blocking and everything else is unaffected.

Open [http://federver](http://federver) → **Settings → DNS settings** and paste these:

| Field | Value |
|---|---|
| Upstream DNS servers | `9.9.9.9` <br> `149.112.112.112` |
| Fallback DNS servers | `1.1.1.1` <br> `8.8.8.8` |
| Load balancing | **Parallel requests** |

Click **Apply** at the bottom. Quad9 plain-DNS anycast pair as upstream (malware filtering, same provider as before — just not DoH), a different company (Cloudflare/Google) as fallback so a Quad9-side outage doesn't take you offline. Same guide is available anytime in `federver → 13 → 2`.

**What each field does and why these values:**

| Field | Purpose | Why these values |
|---|---|---|
| Upstream | Where DNS queries actually go | Plain DNS to Quad9 — malware filter, no DoH connection-reuse bug |
| Fallback | Used if both upstreams are unreachable | Different company (Cloudflare + Google) — a single-provider outage doesn't kill DNS |
| Load balancing (Parallel requests) | Queries both upstreams at the same time, uses whichever answers first | Lowest latency + automatic failover |

**If you already have DoH upstreams configured from an earlier install, change them** — that config is what caused the "unexpected EOF" partial-page-load bug above.

### Performance (if browsing feels slow)

If pages feel laggy after pointing devices at AdGuard, it's almost always the **rate limit**, not slow DNS. AdGuard ships with `Rate limit = 20` (queries/sec per client) to protect *public* resolvers from abuse. A single modern web page fires 30–50+ DNS lookups on first load (CDNs, fonts, trackers, embeds); past the 20th, AdGuard **silently drops** them, so the browser waits on timeouts and retries — that's the stall. On a trusted home LAN this limit only hurts you.

Open [http://federver](http://federver) → **Settings → DNS settings** and set:

| Field | Default | Set to | Why |
|---|---|---|---|
| Rate limit | `20` | **`0`** | Disables per-client throttling. The fix — safe on a private LAN. |
| Optimistic caching | off | **on** | Answers from cache instantly even when an entry just expired, then refreshes it in the background. |
| Minimum TTL (`cache_ttl_min`) | `0` | **`60`** | Keeps short-TTL domains cached longer → more instant (<1 ms) hits. |

Click **Apply**. Verified impact (`old.reddit.com` etc., 50 parallel uncached lookups): **20/50 answered → 50/50**, and burst time **~2.15 s → ~0.23 s**. Individual lookups were already fast (15–32 ms uncached, <1 ms cached); the rate limit was the whole problem.

> These are UI changes applied live — no container restart. AdGuard persists them to `/opt/adguard/conf/AdGuardHome.yaml`.

---

## Syncthing real-time folder sync

Continuous bidirectional file sync between devices. Peer-to-peer — no central cloud, changes propagate in seconds. Good for folders you actively edit on multiple devices (notes, code, documents, obsidian vault). Complements Manage sync (`federver` → 16), which handles one-shot transfers and scheduled jobs; Syncthing is always-on.

### What it's good for

- **Obsidian / notes** — edit on laptop, appear on phone instantly
- **Active work folders** — shared between desktop and laptop
- **Code drafts** — small repos you're hacking on from multiple machines
- **Photos from camera SD** — drop in a folder, server auto-picks them up

Not the tool for: photo backup (use Immich), music library (use Navidrome), or one-shot transfers (use Manage sync, option 16).

### Install

`federver` → **13**. Run from the laptop — the step installs and configures *both sides in one shot*:

**Laptop side (automatic):**
1. `sudo dnf install -y syncthing` if it's not already there
2. `systemctl --user enable --now syncthing`
3. Reads the laptop's Device ID and prints it

**Server side (via SSH):**
1. Opens firewall: 8384/tcp (web UI), 22000/tcp+udp (sync protocol), 21027/udp (LAN discovery)
2. Reads your `.env` and bind-mounts the three semantic privcloud paths into the Syncthing container — `data`, `media`, and `immich` — so the web UI's *Add Folder* dialog can browse to them directly
3. Launches `syncthing/syncthing:latest` with `--network=host`, `--restart=unless-stopped`, `STGUIADDRESS=0.0.0.0:8384`, and state at `/opt/syncthing`
4. Reads the server's Device ID and prints it

You end the step with both Device IDs visible and both dashboards running. The next step is pairing, in the browser.

### Installing on other devices

- **Android:** install **Syncthing** from F-Droid (recommended — official) or Play Store
- **iOS:** install **Möbius Sync** from the App Store (Syncthing-compatible, paid)
- **macOS / Windows / non-Fedora Linux:** download from [syncthing.net](https://syncthing.net/downloads/)

### Pairing

Two-way handshake by Device ID. Each pair only happens once:

1. **On the laptop UI** (`http://localhost:8384`): **Add Remote Device** → paste the **server's** Device ID → Save
2. **On the server UI** (`http://federver:8384` or `http://<server-ip>:8384`): a yellow banner appears saying the laptop wants to connect → **Add Device** → Save

Both sides now know each other. Repeat for every additional device (phone, tablet, second laptop) you want in the sync group.

### Sharing folders

Pairing just establishes identities. To actually sync something, you create a folder share:

1. **On one side** — say the laptop — click **Add Folder**
   - **Folder Label:** display name, e.g. `Notes`
   - **Folder Path:** local path on this device, e.g. `~/notes`
   - **Sharing** tab → tick the other device (server)
   - **Advanced** tab → **Folder Type** stays at **Send & Receive** (the default) for normal two-way sync
   - Save
2. **On the other side** — a yellow banner appears saying the laptop wants to share "Notes" → **Add**
   - **Folder Path:** pick where on this device, e.g. `/mnt/data/data/notes`
   - Save

Drop a file into the folder on either side → appears on the other side within seconds. Delete, rename, edit — all sync bidirectionally.

**The path is per-device.** The server holds the folder at `/mnt/data/data/notes`, the laptop at `~/notes`. Only the contents are synced, not the paths. You can give the same folder totally different locations on each device.

### Folder encryption (per folder, optional)

Syncthing has an "untrusted device" mode for offsite backups — the remote stores an encrypted blob it can't read. Useful if, say, a friend is hosting a backup for you and you don't want them reading your code.

Set it up from the **trusted** side:

1. Open the folder → **Edit** → **Sharing** tab
2. Next to each remote device, there's an **Encryption Password** field
3. Leave blank → plain sync. Fill in → encrypted-at-rest on that remote.
4. Save

The **untrusted** side must accept the folder with **Folder Type = Receive Encrypted** (in the Advanced tab when accepting the share).

Both sides must agree. Mismatch produces a log error like:
```
remote expects to exchange plain data, but local data is encrypted
(folder-type receive-encrypted)
```

For normal use (your own laptop ↔ your own server), leave the password blank and Folder Type at `Send & Receive` on both sides — that's plain bidirectional sync.

### Sync over the internet

Works automatically. When your laptop is away from home, Syncthing tries in order:

1. **LAN broadcast** (port 21027/udp) — finds peers on the same network
2. **Global discovery** — Syncthing's public discovery servers hand back peer addresses
3. **Public relays** — encrypted end-to-end, bridges traffic when neither side can connect directly

No port forwarding, no DDNS, no VPN required. Device IDs are location-independent.

**Bonus for your setup:** since both your laptop and server are on Tailscale, they'll see each other at stable tailnet IPs (`100.x.x.x`) from anywhere, bypassing relays entirely. Syncthing naturally picks the fastest connection, so you get near-LAN speed even from a coffee shop.

### Dashboard

- **Server:** [http://federver:8384](http://federver:8384) (or `http://<server-ip>:8384`)
- **Laptop:** [http://localhost:8384](http://localhost:8384)

First visit to each dashboard prompts you to set a GUI username and password. Set them — both web UIs are reachable from the LAN (and over Tailscale), so they need credentials. After that, run `federver → 17 (Save to pass)` to back up the server's `device_id`, `config.xml`, `cert.pem`, and `key.pem` into `pass`. The cert/key pair is the node's cryptographic identity — losing it means re-pairing every client.

### Submenu (`federver` → 13 after install)

Re-running option 13 from the laptop once both sides are installed opens a unified submenu that **controls both laptop and server together**:

1. **Refresh status** — both sides: laptop service state + server container state, both dashboard URLs, both Device IDs
2. **Show Device IDs** — laptop + server IDs for pairing new clients
3. **Start both** — laptop `systemctl --user start` + server `docker start` (re-enables autostart on both)
4. **Stop both** — stops on both sides, disables autostart so they stay off across reboots
5. **Restart both** — bounces both and re-enables autostart on the server (a restart means "I want it running")
6. **Show sync paths** — server-side container bind mounts vs `.env`
7. **Reapply paths from .env** — recreates the server container with fresh mounts (pairings persist)
8. **Logs (server)** — `docker logs -f syncthing` via SSH
9. **Uninstall both** — removes from laptop (`dnf remove`) + server (container + firewall). Typed-name confirm; each side is verified (container gone, firewall ports closed, package gone) before it says "removed". Config kept on both sides.

If the laptop menu cannot query Docker on the server (Docker stopped, or the query fails), it says `Cannot query docker on the server - changing nothing.` and returns; it does not read that as "not installed" and offer an install over a live container.

The server's running state and Device ID are read with plain `docker` (the server user is in the `docker` group), so no sudo prompt is needed for them. In the single-side state (only laptop or only server installed) the menu offers install-missing / uninstall-remaining instead of the full list above.

When run directly on the server, option 13 opens a server-only submenu instead.

### Troubleshooting

- **Devices don't discover each other on LAN** — port 21027/udp blocked somewhere. Check firewall on both sides.
- **Sync is slow from off-site** — check Syncthing dashboard → peer details. If the connection shows "Relay" it's using Syncthing's public relays (slower, bandwidth-limited). If both peers are on Tailscale, the tailnet connection should be direct — check Tailscale is up on both sides.
- **Device ID unavailable** — container still starting up or Syncthing 2.x CLI couldn't be read. Wait 10 seconds and re-run option 13 → 2. The helper tries several CLI shapes and falls back to reading `config.xml` directly.
- **"Remote expects to exchange plain data, but local data is encrypted"** — Folder Type mismatch. One side set `Receive Encrypted`, the other didn't set an encryption password. Either set a password on the trusted side's Sharing tab, or change the untrusted side's Folder Type to `Send & Receive`.
- **Forgot the GUI password** — stop the container (`federver → 13 → 4`), delete `/opt/syncthing/config/config.xml`, restart. Regenerates clean. Pairings are lost (they lived in config.xml).

---

## Manage sync

`federver` → **16** (from laptop, exit SSH first). One-shot file transfers, scheduled sync jobs, and ad-hoc backups between laptop and server via rsync over SSH.

### What it does

Menu is organised by category — `Status` spans everything, then a `Sync` section (rsync between laptop and server), a `Backup` section (one-time + scheduled Immich DB dump), and `Monitor` (disk-space heartbeat). Deleting a job lives under `Sync → Edit job` (pick the job, option 5); there is no separate Delete item. The menu reads: `1) Status`, then `── Sync ──` (`2) New`, `3) Edit job`), `── Backup ──` (`4) One-time`, `5) Immich (scheduled)`), `── Monitor ──` (`6) Disk space`), `0) Back`.

- **Sync → New** (option 2) — upload or download files and directories between laptop and server. Accepts files and directories, strips quotes and trailing slashes. When the source is a folder it asks in plain words whether to copy **the whole folder** or **only its contents**, then previews the exact result as a directory tree — so you confirm by *seeing* where files land, not by reasoning about trailing slashes. Exit any step with `0` or Enter in menus or `q` in text prompts (no Ctrl+C needed); a mistyped menu choice is asked again, and a mistyped path gets three tries. At the end you choose: run now or schedule as a recurring job. **Copy mode:** after the folder question it asks `Deleted at source -> also delete at destination?`. Enter = append only (nothing at the destination is ever deleted - the default). Typing the exact word `delete` makes it a **mirror** (`rsync --delete`): a source guard first refuses a source that is missing, empty or on a drive that isn't mounted (so an unplugged USB drive can't wipe the destination), then a dry run shows `N files would be deleted` (plus `(+ N empty folders)` when empty folders go too; if only empty folders would go it says `N empty folders would be removed`) while the dry run scans, the progress line counts what rsync has found so far (`42s · 120,431 to delete · 3,210 to copy so far`; Ctrl-C stops it and changes nothing). The full list goes to a private file under `${XDG_STATE_HOME:-~/.local/state}/federver/mirror-preview-<date>.txt` (newest 5 kept; its path is printed as `Full list:`), and the screen shows the deletions **grouped by top-level folder** - the five biggest with counts, `... and N more folders`, and `← whole folder deleted` where a folder goes entirely. A one-time copy asks **one** question, after its `From / To / Mode: mirror` summary box (the preview above is printed before the box): an append copy asks `Proceed? [y/N]`; a mirror with deletions asks `Delete these N files and copy? [y/N]` instead (Enter cancels, nothing changes); a mirror with nothing to delete asks `Proceed? [y/N]`. If a whole folder would be deleted, or more than 1000 files, the y/N is replaced by typing the exact number (`Type 1354744 to delete and copy, Enter = cancel:`); anything else cancels. Keys typed ahead during the scan are discarded, so a stray Enter can't answer the question. Scheduling a mirror asks `Save this job as mirror? [y/N]` once, at creation; every scheduled run repeats the guard and, if the source is empty or unmounted, skips that run and logs `SKIPPED` instead of deleting. A scheduled run also has an **unattended cap**, because nobody is there to type the count: if a run would delete more than 1000 files, or a whole top-level folder (the same rule as the typed-count question above), it deletes nothing, copies nothing, and logs `SKIPPED <name> - would delete N files (over the mirror limit), nothing deleted`; Status shows it as `last: skipped (...)`. To apply such a deletion on purpose, run it once by hand with the one-time copy (option 4, mirror, typed count). The first run right after you create the job is not capped, because you just confirmed that preview.
- **Delete files** (option 2 → 3) — remove files on the laptop or server side.
- **Backup → One-time** (option 4) — ad-hoc rsync that runs once and leaves nothing behind: no cron entry, no timer, no saved script. Pick a direction:
  - **Upload** — laptop → server
  - **Download** — server → laptop. Handles permission walls on **either end**, automatically: if the *source* is root-owned (most often an Immich backup, owned by root because the backup job runs as root) it's read on the server under `sudo` (one server-password prompt); if the *destination* isn't writable by you (e.g. a USB drive whose mount root is owned by root) it's written under **local** `sudo` (one laptop-password prompt). Either, both, or neither — whatever the copy actually needs. Ordinary copies (readable source, writable destination) download with no prompt, as before. Note: when sudo is involved the copy streams via `tar` rather than `rsync`, so there's no per-file progress and it isn't resumable. If `pv` is installed on the laptop you get a progress bar (%, rate, ETA; the % is approximate because tar adds overhead) — otherwise it asks `Install pv for a progress bar? [Y/n]` (Enter = yes) before the server password prompt, and a failed install just copies without the bar. For a very large one-off, it's often nicer to make the destination yours once (`sudo chown "$USER:$USER" /path/to/drive`) and let the normal rsync path run.
  - **Local** — laptop → laptop (e.g. to a USB drive plugged into the laptop)
  - **Server** — server → server (e.g. the data drive → a backup drive plugged into the server), copied with `sudo rsync` directly on the server without routing the bytes through the laptop
  Pick source + destination using the same pickers as Sync → New (USB drives are auto-listed with their size), see the same plain-words copy choice + tree preview of the result, then choose the **copy mode** (Enter = append only, `delete` = mirror, with the same guard and deletion preview as above), then the single confirmation after the summary box (`Proceed?`, or the deletion `y/N` / typed count for a mirror - never both). Mirror isn't offered when the download needs sudo (it streams a tar, which can't delete): you'll see `Needs sudo (tar copy) - append only`. Server to server supports mirror, with one server password prompt for guard, preview and copy. Built for "I want a backup right now, not on a schedule."
- **Scheduled sync jobs** (option 2 → "Schedule as recurring job") — set up rsync jobs that run automatically. Two schedule kinds, picked during creation:
  - **Cron** (presets: every hour, every 6h, daily at 2am, or custom expression with built-in cheat sheet + English translation). Simple, exact-time. If the laptop is off at the scheduled minute, that run is lost.
  - **Systemd timer** (once a week, any time — Sat / Sun / any day). Uses `Persistent=true` + 6h randomized delay so a missed run is caught on next boot. The right pick for weekly jobs on a laptop that might be off at a specific hour.
  Each job is a small record `~/.local/share/sync-jobs/<name>.job` (private, plain `KEY=VALUE`: direction, source, destination, copy mode, mode, schedule) plus a two-line launcher `~/.local/bin/sync-<name>.sh` that cron or the timer runs (it just calls `setup.sh --run-job <name>`). The launcher holds no server address and no user: **every run looks the server up again** - the LAN address at home, the Tailscale name (`SERVER_HOST_TS` in `~/.config/federver/config`) when the LAN address does not answer - so a job you made at home keeps working away from home. If neither answers the run stops at once, logs `Server unreachable` and exits 255 (`last: failed (exit 255)`). A scheduled run never asks for a password and never uses sudo: a missing destination folder is made with plain `mkdir -p` (creating the job, and Run now, may still ask for sudo once, because you are at the keyboard). rsync exit 24 (files vanished while copying, e.g. a changing folder) counts as success: `last: ok (some files vanished)`. Logs go to `~/.local/share/sync-jobs/<name>.log`; timer units to `~/.config/systemd/user/sync-*.{service,timer}`. Linger is enabled automatically on first timer so jobs fire when you're not logged in.
  **Job names** use only `a-z`, `0-9`, `-` and `_`: a folder called `Photos.2024` is offered as `photos-2024`; typing a name with any other character (say `my.photos`) is refused with the character named, and a name already in use is refused rather than overwritten.
  **Jobs from older versions** were self-contained scripts. The first time you open Status they are converted automatically: one line per job (`Converted 'photos' to a launcher (old script kept as ~/.local/bin/sync-photos.sh.bak).`). Only jobs where everything lines up are converted; a script that was edited by hand or does something this tool never wrote (`nice rsync ...`, two rsync lines, extra rsync flags, a missing header line) is left exactly as it is and its Status row says `cannot convert: <reason>` with the script's path, so you can recreate that job (Delete, then Sync → New). It keeps running as before in the meantime; only Change copy mode is unavailable for it.
- **Sync → Edit job** (option 3) — pick an existing job and: change its schedule (switches freely between cron and timer), pause / resume (toggles based on current state), run now, view the last 30 lines of the log, or delete, or **Change copy mode** (option 6: append or mirror, asking the same question with the same guard, preview and confirm, then updating the job's record; the job's current mode is shown in its header). Delete removes the launcher, the record and the log (an old script's `.bak` is kept). Renames: delete and recreate.
- **Status** (option 1) — unified table showing server cron jobs (immich-backup, disk-check) alongside your laptop sync jobs (both cron and timer), with schedule, English translation, type, **copy mode** (`mirror` in red = deletes at the destination, `append` = never deletes; the Immich backup row is always `append`), the **last result** (`last: ok`, `last: ok (some files vanished)`, `last: failed (exit N)`, or yellow `last: skipped (<reason>)` when a mirror was held back - `source missing`, `source empty`, `drive not mounted`, `could not check source`, or `would delete N files (over the mirror limit)`; the Last runs table below uses the same wording), and status. Spans all categories. It first asks for the **server sudo password** (once, to read root's crontab; typed hidden, sent over SSH to `sudo -S`, never on a command line). The schedule shown is the real one: a script that exists with no cron line shows `not scheduled  reinstall via 16 → 2` (or `16 → 5` for the Immich backup), and if the crontab could not be read (wrong password, unreachable) it shows `schedule unknown` rather than guessing. disk-check's Last run comes from `/var/log/disk-check.last` and reads `✓ ok`, `⚠ <alert message>`, or `⚠ stale (last <time>)` when the last run is more than 12 minutes old (the job runs every 5); an install from before this file existed shows `no run recorded (reinstall via 14 → 7)`.

### When to use it vs Syncthing

| | Manage sync (option 16) | Syncthing (option 13) |
|---|---|---|
| **Mode** | One-shot, cron, or systemd timer | Always-on real-time |
| **Direction** | One-way per transfer | Bidirectional |
| **Runs from** | Laptop (SSHes to server) | Both sides independently |
| **Good for** | Bulk transfers, scheduled backups, cleanup | Live working folders, notes, code drafts |

---

## Connect phone (Files app)

Open folders from the server on an iPhone, Android phone or laptop as a network drive (SMB), over Tailscale only. `federver` -> `16`.

**What it does.** Runs a Samba container (`ghcr.io/servercontainers/samba:smbd-only-latest`, updated by Watchtower like the other services) on the host network. You choose the folders; each becomes its own share named after the folder (read-write, files owned by your server login). Nothing is shared until you add it, and system locations (`/`, `/etc`, `/usr`, `/var`, `/root`, `/opt`, ...) are refused. There is one user: your server login name, with a password that is generated (16 letters and digits) or typed by you (8 to 64 plain characters, no backslash, not starting with `-`, no space at the start or end - a typed one with a padded space is refused and re-asked, spaces inside are fine). The login, password and folder list live in `/opt/samba` (root-only, mode 600).

**Who can connect.** Only tailnet devices. Samba accepts only the Tailscale IPv4 and IPv6 ranges (`100.64.0.0/10`, `fd7a:115c:a1e0::/48`) plus the server itself, and denies everything else (`hosts deny = ALL`, so a LAN IPv6 address is refused too); the firewall's default zone never opens port 445 (`tailscale0` is trusted). Set up stops if 445 is already in use (and tells you how to remove the proof-of-concept container if that is what it is) or if 445 is open to the home network, printing the command that closes it.

**What Set up installs** (it says so first and asks `Continue? [Y/n]`; `n` changes nothing): one Docker container named `samba` (image `ghcr.io/servercontainers/samba:smbd-only-latest`, downloaded then, about 20 MB RAM), settings in `/opt/samba` (folders + password, root only), and nothing on the system itself (no dnf packages). Like the other containers: autostart on (Stop turns it off), Watchtower keeps it updated, it is included in Start All / Stop All and in `(s)` Status. Uninstall removes the container and keeps `/opt/samba`.

**Set up.** `16` -> `1) Set up`: after that confirmation it checks Tailscale, port 445 and the firewall, asks `Folder to share (type a path, Enter = cancel)` (your files folder is suggested), repeats `Another folder?` until you press Enter, asks for a password (Enter = generate), starts the container and prints the connect box. Then it can wait up to two minutes while you connect your phone and tell you when it sees it.

**The screen once set up.** Status first: state (`stopped (autostart off)` in red if you stopped it), autostart, each folder with a tick or the reason it is not available (folder missing, or drive not mounted: for folders under `/mnt`, `/media` or `/run/media` the drive must really be mounted: a leftover empty folder or an automount placeholder does not count, and if `findmnt` is missing it says it cannot check and treats the folder as unavailable), whether the LAN side of the firewall is closed, and connected devices by Tailscale name with the shares they opened (an iPhone drops idle connections, so an empty list means no recent use). Menu: `1) Refresh`, `2) Manage folders`, `3) Manage password`, `4) Start`, `5) Stop`, `6) Restart`, `7) Uninstall`.

- **Manage folders**: type a path to add one (a share-name clash asks for another name), or a number to stop sharing it (files are never deleted; the last folder cannot be removed, use Uninstall instead). Every change rewrites the config and recreates the container, so connected phones must reconnect. If you had Stopped file sharing, the change is saved but it stays stopped (autostart off) and says `Saved. File sharing is stopped - Start (4) to use it.` Before anything is removed every saved folder is re-checked; if one is missing or its drive is not mounted the change is refused with the folder and the reason, and the running share is left alone (removing that folder here still works). Set up's reuse of a saved setup lists such folders and asks per folder whether to stop sharing it. If the new container does not start it says so in red; run `16` again, which offers to reuse the saved folders and password.
- **Manage password**: shows the user and the full password with the phone steps, then `New password (Enter = keep, g = generate)`. Phones must re-enter the new password. If file sharing is stopped, the new password is saved and it stays stopped until you Start it.
- **Uninstall** asks you to type `samba`, removes the container, verifies it is gone and keeps `/opt/samba`. Set up afterwards offers to reuse the saved setup.

**Connect.**
- **iPhone / iPad** (Tailscale app connected): Files -> `...` -> Connect to Server -> `smb://<server tailscale ip>` -> Registered User -> `<your server user>` + password -> pick a folder.
- **Android**: install *Material Files* -> Add storage -> SMB server -> host `<server tailscale ip>`, your user + password.
- **Laptop**: file manager -> Connect to server -> `smb://<server tailscale ip>`.

`federver -> s` shows a "File sharing (SMB)" section: `✓ running · 2 folders · 1 device connected`, with one line per connected device (Tailscale name, the folders it has open, and since when in the server's local time: `since 10:31`, `since Thu 23:50` for an earlier day this week, or `since 19 Nov 10:31` when older).

---

## Remote desktop

Access the full XFCE desktop from any device. Step 14 in `federver` installs xrdp.

### How it works

xrdp replaces the local display (lightdm) since the server is headless. The desktop is only accessible remotely via RDP protocol.

### Connecting

**From Linux (Fedora):**
```
sudo dnf install remmina
```
Open Remmina → New → Protocol: RDP → Server: `<server-ip>` → Username + Password.

**From Mac:**
Install "Microsoft Remote Desktop" from App Store. Add PC with server IP.

**From iPhone/iPad:**
Install "RD Client" from App Store. Add PC with `federver` (via Tailscale).

### Troubleshooting

- **Session opens then closes:** lightdm is still running. Run `sudo systemctl disable --now lightdm` on the server.
- **Black screen:** XFCE session packages may be missing. Run `sudo dnf install xfce4-session xfwm4 xfce4-panel xfdesktop`.
- **Can't connect:** check firewall port 3389 is open: `sudo firewall-cmd --list-ports`.

---

## Save to pass

Option **17** in `federver` backs up everything to the `pass` password manager. Run from your **laptop** (where pass is installed) — it SSHes into the server to fetch data. The server-side reads need root (`/etc/wireguard`, AdGuard's config, Syncthing's cert and key), so it first asks for the **server sudo password** (hidden; checked up front and sent over SSH to `sudo -S`, never on a command line). A wrong password stops with "Wrong sudo password - nothing saved to pass" and writes nothing.

```bash
federver    # pick 17
```

Saves:

```
privcloud/
├── server/
│   ├── hostname              # Server hostname
│   ├── local_ip              # Local network IP
│   ├── tailscale_ip          # Tailscale IP (only if Tailscale is Running; skipped when logged out)
│   └── user                  # SSH username
├── ssh/
│   ├── private_key           # SSH private key (from laptop)
│   └── public_key            # SSH public key
├── services/
│   └── urls                  # All service URLs (local + Tailscale)
├── config/
│   ├── env                   # .env file (DB password, data paths)
│   └── docker_compose        # docker-compose.yml
└── wireguard/
    ├── server_conf           # Server wg0.conf
    └── peers/
        ├── phone             # Phone peer config
        └── laptop            # Laptop peer config
```

All entries are overwritten on each save. To view:

```bash
pass show privcloud/                       # list everything
pass show privcloud/services/urls          # all service URLs
pass show privcloud/config/env             # .env (DB password, paths)
pass show privcloud/ssh/private_key        # SSH key
```

---

## Server maintenance

### Daily (automated)

- **Every 5 min** — Disk space heartbeat to Uptime Kuma (alerts if `/` or a data drive exceeds 85%, or a configured data drive is not mounted)
- **3:00am daily or weekly** — Immich backup (DB + photos, systemd timer, set up via `federver` → 9 → Backup - Scheduled → Set up, or `federver` → 16 → 5)
- **4:00am** — Watchtower checks for container updates

### Monitoring

| What | How | Where |
|------|-----|-------|
| Service health | Uptime Kuma monitors | `http://<server-ip>:3001` |
| Server online | Ping monitor in Uptime Kuma | Type: Ping → server IP |
| Disk space | Every-5-min cron + Kuma Push | `cat /var/log/disk-check.last` (last run) / `disk-check.log` (alerts) or Uptime Kuma dashboard |
| Backup status | Last runs table | `federver` → 16 → 1 (or `cat /var/log/immich-backup.log`) |
| Container errors | `federver` → 9 → Status | Shows recent errors per container |

**Uptime Kuma monitors to add:**

| Name | Type | URL/Host |
|------|------|----------|
| Immich | HTTP(s) | `http://<server-ip>:2283/api/server/ping` |
| Navidrome | HTTP(s) | `http://<server-ip>:4533` |
| FileBrowser | HTTP(s) | `http://<server-ip>:8080` |
| Server | Ping | `<server-ip>` |

Use the server's local IP, not `localhost` (Uptime Kuma runs in Docker).

**Disk space alert:** `federver` → 16 → 6 sets this up. It walks you through creating a Push monitor in Uptime Kuma (Heartbeat Interval `360`, Retry Interval `60`, Max Retries `2`), you paste the URL back into the terminal, and it installs `/usr/local/bin/disk-check.sh` with a 5-minute cron. Paste the URL exactly as Kuma shows it; the query string Kuma appends (`?status=up&msg=OK&ping=`) is stripped and the script sends exactly one `status`/`msg`, so `down` really registers.

**What it watches.** At every run the script reads `FILES_LOCATION`, `MUSIC_LOCATION`, `UPLOAD_LOCATION` and `DB_DATA_LOCATION` from the `.env` in the repo checkout (location baked in at install, file never sourced), maps each to its backing mount, and checks `/` plus those mounts, so moving a drive needs no reinstall. It sends `status=up` when all are under 85%, or `status=down` with the culprits in the message (e.g. `/mnt/federver 91%`) when any exceeds 85%, a configured path is missing, or a drive is absent (`<path> not mounted`). An absent drive is caught from `/etc/fstab`: if fstab declares a mountpoint that contains the path and the path resolves to `/` (or its directory is gone), it is not mounted whatever the leftover mountpoint folder holds. For a drive with no fstab line (udisks/automount), an *empty* folder under `/mnt`, `/media` or `/run/media` that resolves to `/` counts as absent; a non-empty plain folder there is treated as deliberate data. A location under those folders that sits on an automount placeholder (its source is not a real `/dev/...` device) also counts as `not mounted`; this is the same rule the mirror guard, file sharing and the data-drive start check use. The script also alerts, rather than quietly watching only `/`, when at run time the `.env` is missing or unreadable (`config not found: <path>`), has no data locations (`no data locations in <path>`), or `df` cannot be read for a mount (`<mount> usage unreadable`).

**Install checks first.** Before anything is installed, the exact generated script is dry-run as your user (no curl, no writes) and prints `Watching: / (65%), /mnt/federver (76%), ...` and `Config: <path to .env>`. If it would be blind (the `.env` is missing or unreadable, has no `*_LOCATION` keys, or none of its paths exist) the install is **refused** and nothing is installed or scheduled; if a disk-check was already installed, the message says that previous monitor is **still installed and unchanged** (and may be outdated), so re-run 14 → 7 from the privcloud folder. A script bug (any dry-run result other than ok / alert / blind) is reported as a monitor script error and also refuses. If the dry-run finds a real alert (a full disk, an absent drive) the install **proceeds**, because that is the monitor's job: the first heartbeat is then sent as DOWN and Kuma goes red; with no problems it is sent immediately and Kuma goes green before you leave the step. If that first heartbeat cannot reach Kuma (wrong token, Kuma unreachable) the step says so and shows the recorded reason; the job stays scheduled and retries every 5 minutes. The script holds the Kuma token, so it is installed `root:root` mode `700` (root-only). **Re-running never asks for the URL again if it can find it.** Before prompting, the step looks for the Push URL in the installed script (read with sudo; skipped when nothing is installed) and then in Uptime Kuma's own database (read-only, no sudo; it needs exactly one active push monitor named "Disk Space", and two matches count as not found). If it finds one it shows a **Current** block (masked Push URL `…last4` and where it came from, the real root cron line or `not scheduled` / `unknown`, and the last run from `/var/log/disk-check.last` in green if ok, red otherwise, `(stale)` after 12 minutes, `never` if absent) and asks `Enter = use it, p = paste a different URL, r = remove the monitor, q = back`; Enter reinstalls with that URL. The seven-line Kuma settings box is always shown first, so you can see how the monitor should be configured: titled `Kuma monitor settings` when a URL was found, `Set up the Kuma monitor first` when not (and `p` does not print it again). Any lookup failure (Kuma or docker down, sudo refused) just means "not found". When nothing is found you get the paste prompt, where a blank answer or `q` goes back with **no changes**. **Kuma wins over a stale script.** When the URL came from the installed script, the step also asks Kuma for the monitor's Push URL; if the tokens differ it warns `Installed script's Push URL differs from Kuma's (…<last4> vs …<last4>)`, shows both masked in the Current block, and Enter installs Kuma's URL (a script holding an old token pushes into the void and the monitor never turns green). No answer from Kuma skips the comparison. End of input (a closed terminal or pipe) counts as `q`: back, no changes. Removal is only ever explicit: `r`, then type `disk-check` to confirm (blank cancels); it deletes the cron line and the script and verifies both are gone.

**Where to look.** Every run overwrites a one-line state file, `/var/log/disk-check.last` (`<date> ok` or `<date> ALERT <msg>`, world-readable so the menu reads it without sudo); alerts and failed pushes are also appended to `/var/log/disk-check.log`. A failed Kuma push (wrong token, Kuma unreachable) is recorded as `ALERT Kuma push failed (curl exit N)`. `federver` → 16 → 1 (Status) shows the disk-check row with its real schedule, last run (`✓ ok`, `⚠ <alert>`, `⚠ stale`) and `not scheduled` if the script exists without a cron line. Uptime Kuma then alerts you via Telegram/email if configured.

**Immich backup (scheduled):** `federver` → 16 → 5 (a set up/change · status · run now · remove submenu) — or `federver` → 9, whose flat menu lists the same actions (`Backup - Scheduled → Set up` / `Status` / `Run now` / `Remove`) driving the *same* timer — sets up a systemd timer (not cron) that runs a **full, no-downtime** backup daily at 3am (keeps 7 days) or weekly (keeps 3 weeks). Each run: an online `pg_dumpall | gzip` of the database (rotated by retention — this also prunes older one-time dumps kept in the same `db/` folder; a failed dump fails the run and is logged as `DB dump FAILED`) **plus** a live `rsync` of your photos. Everything lands under `<dest>/immich/` — DB dumps in `<dest>/immich/db/`, photos in `<dest>/immich/photos/` (append-only — it never deletes from the backup). The photo copy backs up your **originals and metadata only**: it skips Immich's own DB-dump folder (`backups/`, already covered by the DB dump above) and the regenerable caches (`thumbs/`, `encoded-video/`) that Immich rebuilds after a restore — so the backup stays lean instead of mirroring tens of GB of throwaway data. `Persistent=true` catches up a missed run after server-off; `Restart=on-failure` retries 3× 30 min apart. It defaults the destination to the one already configured (re-running Set up and pressing Enter keeps it), else to an external/USB drive, and warns if you choose the same drive as your photos. Manual run: `sudo systemctl start immich-backup.service`. Status: `systemctl status immich-backup.timer`. To restore, see [Restore Immich](#restore-immich).

### Periodic (manual)

| Task | Command | When |
|------|---------|------|
| Check status | `federver` → **s** | Anytime |
| Update Immich | `federver` → 9 → Update | Monthly |
| Update other containers | `docker compose pull && docker compose up -d` | Monthly |
| Update Fedora userspace | `sudo dnf upgrade --exclude='kernel*'` | Monthly (or skip — security fixes auto-apply) |
| Update kernel + reboot | see [Kernel updates](#kernel-updates) | Every 1–2 months, when you're home |
| Check disk space | `df -h` | Monthly |
| Check disk alerts | `cat /var/log/disk-check.last` (last run), `cat /var/log/disk-check.log` (alert history) | After alerts |
| Check backup logs | `cat /var/log/immich-backup.log` | After issues |
| Manage sync and backups | `federver` → **16** (from laptop) | As needed |

### Kernel updates

`dnf-automatic` (step 4) applies **userspace security fixes only** and explicitly excludes kernel packages. This is deliberate: a headless home server should never auto-reboot into an untested kernel while you're away. The trade-off is that you update the kernel by hand every month or two, when you're physically near the box (or at least able to walk to it if something goes wrong).

**The workflow, when you're home:**

```bash
# 1. See if there's actually a new kernel waiting
sudo dnf check-upgrade kernel

# 2. Install it (and any related kernel packages)
sudo dnf upgrade kernel kernel-core kernel-modules kernel-modules-core

# 3. Reboot into the new kernel
sudo systemctl reboot

# 4. After it comes back, verify
uname -r                    # should show the new version
federver                    # → 9 → Status: containers back up?
federver                    # → s, for full status
```

**If the new kernel misbehaves** (kernel panic, hardware doesn't work, networking broken, anything weird): reboot and pick the previous kernel from the GRUB menu. Fedora keeps the last 3 kernels installed by default, so you always have a working fallback one arrow-key away.

```bash
# To make the previous kernel the default permanently:
sudo grubby --set-default /boot/vmlinuz-<previous-version>
```

**Why not just run `sudo dnf upgrade` like a normal desktop?** You can — it's fine when you're home. The only reason this guide splits it out is that the kernel is the one package where "apply update" and "finish update" are different events (reboot required), and an unattended reboot into a broken kernel is the main way a home server becomes unreachable while you're traveling. Keeping kernels on a manual, supervised cadence removes that failure mode entirely.

### SSH access

```bash
# From home
ssh <user>@<hostname>

# From anywhere (via Tailscale)
ssh <user>@federver
```

---

## Server troubleshooting

### `federver` command not found / wrong path

The global command is created by step 1 (Enable SSH). If it points to the wrong path or does not exist:

```bash
# Check where it points
cat /usr/local/bin/federver

# Fix — update to point to your repo location
REPO_DIR="$(cd ~/privcloud && pwd)"
sudo tee /usr/local/bin/federver > /dev/null <<EOF
#!/bin/bash
exec $REPO_DIR/setup.sh "\$@"
EOF
sudo chmod +x /usr/local/bin/federver
```

Or re-run `federver` → step 1 which recreates the wrapper with the correct path. (Older installs also have a `/usr/local/bin/privcloud` wrapper; the old `privcloud` command is gone, and step 1, Immich Install and Immich Update remove that wrapper.)

### Can't SSH into server

- **From home:** check the server is on, check IP with `hostname -I` (need monitor temporarily)
- **From away:** make sure Tailscale is running on both devices
- **"Permission denied":** your SSH key might not be on the server. Need monitor + keyboard to fix.
- **Lost SSH key:** plug in monitor, log in locally, re-enable password auth or add new key

### Container keeps restarting

```bash
docker logs <container_name> --tail 20
```

Common causes:
- **Watchtower:** `client version too old` → set `DOCKER_API_VERSION=1.40` in docker-compose.yml
- **Immich postgres:** `password authentication failed` → `.env` password doesn't match database. Find the original password and update `.env`.
- **Any container:** `no space left on device` → disk full, clean up with `docker system prune`

### Immich 500 error / "Permission denied" on postgres

If Immich shows a 500 error and logs say `could not open file ... Permission denied`, the postgres data directory has wrong ownership. This happens if you run `chown` on the entire data directory.

**Fix:**
```bash
docker compose stop database
sudo chown -R 999:999 ~/data/immich/postgres
docker compose start database
docker restart immich_server
```

**Never run `chown` on the postgres directory.** Postgres uses its own internal user (999). Only chown the upload directory:
```bash
sudo chown -R $USER:$USER ~/data/immich/upload   # safe
# sudo chown -R $USER:$USER ~/data/immich/        # BREAKS POSTGRES
```

### Immich "Taking longer than expected"

Immich's health check has a 60-second timeout. On first start or after updates, it may take longer. Check:

```bash
curl -s http://localhost:2283/api/server/ping
docker logs immich_server --tail 10
```

If it returns `{"res":"pong"}`, it's fine — the timeout was just too short.

### Display not working on mini PC

- Reseat the DisplayPort cable firmly (DP connectors have a latch)
- Try both DP ports
- Select the correct input on the monitor (not auto-detect)
- Try a different cable
- If refurbished: may be DOA, check return policy

### USB drive not detected or I/O errors

- Try a different USB port (back ports are USB 3.0)
- Check cable/enclosure — flaky adapters cause `Remote I/O error`
- Format to ext4 (not NTFS): `sudo mkfs.ext4 -L data /dev/sda1`
- If the old enclosure is dying, get a new SATA-to-USB 3.0 enclosure (~€10)

### Data looks gone — `/mnt/data` appears empty

If music, files, or media folders look empty after a reboot, the USB drive is most likely just not mounted — you're seeing the empty stub directory on the root disk under the unmounted mount point. The files are still on the unmounted drive.

1. Check: `mountpoint /mnt/data` — if it says "is not a mountpoint", that's the issue
2. Confirm the drive is plugged in: `lsblk -f` — look for your data partition
3. Open `federver` → **12 → 1** (Storage → Status) — if your fstab has old options, accept the in-place repair prompt; otherwise run `sudo mount -a` and verify

Pre-v0.5.1 fstab entries used `defaults,nofail`, which silently skipped the mount on USB enumeration races and never retried. v0.5.1+ uses `x-systemd.automount` so first access remounts the drive.

### After power outage

If BIOS is set to auto-power-on (F10 → After Power Loss → Power On), the server boots automatically. Fedora auto-logs in, Docker restarts all containers. Nothing to do.

If services aren't running: `cd ~/privcloud && docker compose up -d`, then check with `federver` → 9 → Status.

---

## Managing storage

`federver` → **12** opens the storage sub-menu:

```
1) Status                     <- drives, mounts, paths
2) Mount USB drive
3) Unmount USB drive
4) Change music location      <- Navidrome
5) Change data location       <- FileBrowser root
6) Change Immich location     <- Immich photos + database
0) Back
```

**Unplugged drives are refused.** Options **4**, **5** and **6** check the new path before creating anything: if it is under `/mnt`, `/media` or `/run/media` and its drive is not really mounted (an unplugged drive, or an automount placeholder), the change stops with `Data drive is not mounted at <drive>` and nothing is created or written to `.env`. This used to make the folder on the system disk and point the service at it, which looked like data loss. A path elsewhere (for example under `/home`) is taken as your choice. `/media/<user>/<drive>/...` paths work like `/mnt/<drive>/...`; a folder that does not exist yet on a mounted drive is judged by its drive.

### Mounting a USB drive

1. Plug in the USB drive
2. `federver` → **12** → **2**
3. Select the USB partition (auto-detected, internal drives filtered out)
4. Choose mount point (default: `/mnt/data`)

The drive is added to `/etc/fstab` with `x-systemd.automount` so it mounts on first access — survives boot-time USB enumeration races and runtime hot-unplug/replug. If you upgraded from a pre-v0.5.1 install with the old `defaults,nofail` options, the Status screen (**11 → 1**) detects this and offers an in-place repair.

### Changing music location

If you want to move music to a USB drive:

1. Mount the USB: `federver` → **12** → **2**
2. Move files: `rsync -avh --progress /old/music/path/ /mnt/data/media/My\ Music/`
3. Change location: `federver` → **12** → **4** → enter `/mnt/data/media/My Music`

This updates `.env` and redeploys Navidrome automatically.

### Changing FileBrowser location

1. Move files if needed: `rsync -avh --progress /old/data/ /new/data/`
2. Change location: `federver` → **12** → **5** → enter new path

This updates `.env` and redeploys FileBrowser automatically.

### Changing Immich data location

1. Stop Immich: `federver` → 7 → 3 (Stop)
2. Move files: `sudo rsync -ah --progress /old/immich/ /new/immich/`
3. Change location: `federver` → **12** → **6** → enter `/new/immich`
4. Verify: `federver` → 9 → Status

**Important:** the Postgres database password is baked in when first created. If you copy the database directory, keep the same `DB_PASSWORD` in `.env`. Changing it will cause `password authentication failed`.

### Unmounting a USB drive

1. Stop services using the drive first
2. `federver` → **12** → **3**
3. Select the USB to unmount
4. Safe to unplug after confirmation

## Resetting passwords

`federver` → **r** lets you reset credentials for any service:

| Service | What happens | Data lost? |
|---------|-------------|------------|
| **FileBrowser** | Sets new admin password | No |
| **Immich** | Clears admin password, re-enter on next login | No |
| **Navidrome** | Wipes data, re-register via web UI | Music library re-scanned automatically |
| **Uptime Kuma** | Wipes data, starts fresh | Monitors need re-adding |

---

## Quick reference

| Task | Command |
|------|---------|
| Server status | `federver` → **s** |
| Immich management | `federver` → **9** |
| Upload media/files | FileBrowser → `http://federver:8080` (user `admin`, password: `cat ~/.privcloud/filebrowser.pass`) |
| Manage storage | `federver` → **12** (mount USB, change paths) |
| VPN connect/disconnect | `fedvpn start` / `fedvpn stop` (laptop) |
| Show WireGuard peer config | `federver` → **10** → **3** (server) |
| Remove WireGuard peer | `federver` → **10** → **4** (server) |
| AdGuard dashboard | `http://federver` (Query Log tab shows live blocking) |
| Syncthing dashboard | `http://federver:8384` (server) or `http://localhost:8384` (laptop) |
| Show Syncthing Device ID | `federver` → **13** → **2** |
| Check containers | `docker ps` |
| View logs | `docker logs <container>` |
| Update Immich | `federver` → **9** → Update |
| Update all containers | `docker compose pull && docker compose up -d` |
| Update system | `sudo dnf upgrade` |
| Remote desktop | RDP client → server IP port 3389 |
| Backup | `federver` → **9** → Backup, or `sudo systemctl start immich-backup.service` |
| Schedule backup | `federver` → **16** → **5** (scheduled Immich backup) |
| Disk alerts | `cat /var/log/disk-check.last` / `disk-check.log` or Uptime Kuma dashboard |
| Backup to pass | `federver` → **17** (from laptop) |
| Reset password | `federver` → **r** (FileBrowser, Immich, Navidrome, Uptime Kuma) |
| Shutdown | `federver` → **p** |

---

## Files in the repo

| File | What |
|------|------|
| `setup.sh` | Server and Immich manager (runs as `federver`) |
| `fedvpn` | WireGuard VPN client for laptop |
| `docker-compose.yml` | All service definitions |
| `.env.example` | Config template |
| `scripts/` | Google Takeout fix, installer |
| `tools/` | Backup utility |
| `tests/` | Offline tests (no sudo, network, real docker or cron; each exits non-zero on failure): `bash tests/run-all.sh` runs every suite and prints each TOTAL line, or run one, e.g. `bash tests/disk-check.sh` |

