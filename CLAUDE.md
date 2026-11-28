<!-- DEV_RULES:START -->
## Dev Rules

**Spec first.** Interview for the decision, not the task. Ask in batched rounds — only questions whose prerequisites are settled, each with your recommended answer; look up facts yourself, ask me only the choices that are mine. Pin module 0, ask what is out of scope, write a PRD (problem, go/no-go, out of scope, modules, open questions). One round is not an interview; never build on an assumed prerequisite.

**Reuse before you add.** Before adding a function, class, file, or dependency, search for the one that already does it, and report what you reused. A near-duplicate needs a stated reason the original couldn't be extended. One thing, one name, repo-wide.

**Don't patch a patch.** A third fix on the same spot means the design is wrong — stop and propose the redesign. A new layer must hide more than its interface costs; otherwise inline it.

**POC first, one module at a time.** Aim each POC at its riskiest assumption (module 0 = go/no-go); the test must be able to fail. Prove, don't assert — measure anything you call cheap or fast. No fitting to pass. Gates (/self-review, /branch-review, /release) run the full suite; coding runs targeted tests only — a gate skips the run and cites the last proof when only docs changed since. A module works alone, then connects to what's built, before the next starts. Never ship the POC.

**No dependencies by default.** Start with the language itself, then its standard library. Add an outside package only when the standard library can't do it in under 100 lines, and say why. Outside packages must be maintained, lightweight, widely used and open-source — no vendor lock-in. Security code (crypto, auth, sanitizing) always uses a vetted library.

**Simple > clever.** Fewer moving parts, fewer deps, less config; readable by a junior beats elegant. Call out overcomplication before building. Express over NestJS, Flask over Django, unless the project needs the framework.

**Every line earns its place.** If you can't say what breaks when it's deleted, delete it. No speculative code, no abstraction for one use case.

**One writer per piece of state.** One function assigns each field; everything else calls it. Grep who writes it before you write it — and if a write can land from a callback, thread, or lifecycle, the reader must tell stale from fresh.

**Surgical changes only.** Touch what the task requires; match existing style. Dead code, nits, bugs you pass: if it's inside or affects the code you're already changing and the fix changes no behavior, fix it and say so — otherwise report it and say what it costs to leave it. A problem you don't fix goes in the report, never in a comment.

**Responsive web UI is mandatory.** Any web UI must work on mobile by default — fluid layouts, viewport meta, breakpoints, no horizontal scroll. Verify in DevTools device emulation before claiming a UI task is done. POCs exempt; real projects are not.
<!-- DEV_RULES:END -->

## Project rules

**Public repo — no hardcoded config.** This repo is public. Never commit user-specific values (SSH usernames, LAN/Tailscale IPs, personal paths like `/home/<user>` or `/run/media/<user>`, secrets). Resolve them at runtime: env var → local config file outside the repo (e.g. `${XDG_CONFIG_HOME:-~/.config}/federver/config`) → interactive prompt that persists (write with `umask 077`). `setup.sh`'s `_require_server_config` is the reference pattern; use `$USER`/`$HOME` in paths.

**Server SSH must work home and away.** The config holds `SERVER_IP` (LAN, fast at home) and optional `SERVER_HOST_TS` (Tailscale name/IP, reachable anywhere). At startup `_resolve_server_endpoint` probes the LAN address and falls back to `SERVER_HOST_TS` when roaming, so all SSH targets one resolved `SERVER_IP`. All laptop→server `ssh` goes through the `ssh()` wrapper (`ConnectTimeout` + keepalives) so an unreachable address fails fast instead of hanging — never call `command ssh` directly for server hops.

## Project: privcloud

Self-hosted home server and photo backup. One tool in one repo (the repo is named `privcloud`, the tool is `federver`):

- `federver` (setup.sh) — Fedora XFCE server setup and management. Handles SSH, Docker, firewall, Tailscale, service deployment, backups, monitoring, file sync, and Immich photo management (`federver` → `i` Manage Immich: start/stop, status with error checking, updates, backup, upload, Google Photos migration). The former separate `privcloud` script and command are gone; scripting uses `federver --run <step>`.

**Services:** Immich, Navidrome (music; auto-installs `.nsp` smart playlists), FileBrowser, Watchtower, Uptime Kuma, Tailscale.

**Stack:** Docker Compose, bash scripts, Fedora XFCE 43.

**Hardware:** HP ProDesk 400 G4 DM, 16GB RAM, 256GB NVMe + 1TB USB HDD.

<!-- MEMORY:START -->
@.claude/remember/MEMORY.md
<!-- MEMORY:END -->

<!-- AGENT_RULES:START -->
Consult when building something new or adding a feature — a standards guide, not hot
context like MEMORY.md above:
.claude/remember/AGENT_RULES.md
<!-- AGENT_RULES:END -->

<!-- DOCS_INDEX:START -->
Docs map: `docs/index.md` — every doc in this project, with line counts.
Too many rows to read whole? Search instead: `/docs-builder search <query words>`
<!-- DOCS_INDEX:END -->
