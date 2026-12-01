---
title: NZBGet for TerraMaster TOS
---

# NZBGet for TerraMaster TOS 7

NZBGet 26.3 is a lightweight Usenet downloader. This package installs it as a
Docker application in the TerraMaster App Center, using the unmodified
multi-arch LinuxServer.io image `linuxserver/nzbget:26.3.20261127` from Docker
Hub, running as an unprivileged container (`1000:1000`).

This page is the end-user help document for the package and the target of the
`help` field in the application metadata.

## Install

1. App Center → search for **NZBGet** → **Install**. DockerEngine is installed
   automatically when it is missing.
2. The package creates two folders below
   `/Volume1/DockerAppData/nzbgetdocker/`:
   `config` (settings, queue/history, logs, scripts) and `downloads`
   (`completed/` and `intermediate/`).
3. Start the application and open `http://<NAS-IP>:8017/`.

## Sign in the first time

- The first start generates a random 32-character web login for the user
  `nzbget` and writes it to
  `DockerAppData/nzbgetdocker/config/control-password.txt` (mode 0600).
  Open that file in **File Manager**, or run
  `docker exec nzbgetdocker cat /config/control-password.txt`.
- Sign in with user `nzbget` and that password, then change it under
  **Settings → Security**. The generated password is never written to the
  container log; it is also stored in `config/nzbget.conf` (`ControlPassword`).
- The password survives restarts and updates. It is generated only when the
  configuration has no password yet, or still contains the password that ships
  in the upstream image's template.

## Add your Usenet provider

A new installation has **no active news server**: the image's placeholder
server is removed on purpose, so nothing is contacted before you configure it.
NZBGet logs `At least one server must be active` at start-up until you add one —
that message is expected.

1. **Settings → News Servers**.
2. Fill in the host, port, user name and password from your provider, keep
   **TLS** enabled for port 563, then **Save & reload**.
3. Add an NZB through the **Add NZB** button (file or URL), or let an indexer
   push it to the API.

Optional: RSS feeds under **Settings → RSS Feeds**, e-mail notifications under
**Settings → E-Mail**, and extensions under **Settings → Extensions** (opening
that page fetches the public extension catalogue from GitHub — see the privacy
policy).

## Ports

| Port | Purpose |
|---|---|
| `8017/tcp` on the NAS → `6789/tcp` in the container | NZBGet web UI and JSON-RPC API (the only published port) |

The UI is served over plain HTTP on your LAN. Put a TLS reverse proxy in front
before exposing the port to the internet.

## Where the data lives

Everything is stored below `/Volume1/DockerAppData/nzbgetdocker/`:

| Path | Content |
|---|---|
| `config/nzbget.conf` | all settings, including news-server and SMTP credentials (mode 0600) |
| `config/control-password.txt` | the generated web login (mode 0600) |
| `config/queue/` | download queue and history database |
| `config/nzb/`, `config/tmp/`, `config/scripts/` | NZB files, temporary unpack data, installed extensions |
| `config/nzbget-YYYY-MM-DD.log` | rotating server log (three days) |
| `downloads/completed/`, `downloads/intermediate/` | finished downloads and unpack work |

## Backup

Stop the application, then copy the whole
`/Volume1/DockerAppData/nzbgetdocker/` folder. That copy contains credentials,
so store it accordingly. Restoring the folder and starting the app again brings
back settings, queue/history and the web login.

## Update

Install the newer version from the App Center. The data folder is kept and the
web login does not change. If a future version changes the data layout, the
changelog shipped with the package explains the migration.

## Uninstall and delete everything

Docker applications have **no uninstall hook**: uninstalling in the App Center
removes the container, not the data.

1. App Center → NZBGet → **Uninstall** (container removed, data kept).
2. Delete `/Volume1/DockerAppData/nzbgetdocker/` — configuration with the
   news-server and SMTP passwords, queue/history, logs and downloads.
3. Optionally delete
   `/Volume1/@apps/DockerEngine/application/nzbgetdocker/` (generated compose
   file only).
4. Delete any backup of the folder and clear the saved web login in your
   browser.

## Troubleshooting

- **The page does not open.** Check that the container is running
  (`docker ps`) and that nothing else uses port 8017. The container reports
  healthy only after NZBGet answers on port 6789.
- **`At least one server must be active` in the log.** Expected on a fresh
  install; add your provider under Settings → News Servers.
- **Wrong or forgotten web password.** Read
  `config/control-password.txt`, or set `ControlPassword` in
  `config/nzbget.conf` while the app is stopped.
- **Downloads stay inside DockerAppData.** TOS Docker applications cannot mount
  shared folders; move the finished files out with File Manager or a scheduled
  job.
- **After a NAS restart the app must come back.** The container uses
  `restart: unless-stopped`; if it does not start, confirm that DockerEngine and
  the App Center auto-start setting are enabled on the NAS.

## Privacy

The package contains no telemetry, analytics, advertising or crash reporting,
and it does not contact the packager. Outbound connections happen only to
endpoints you configure (Usenet provider, RSS feeds/indexers, SMTP, scripts) or
that the app fetches when you open a feature (the GitHub extension catalogue,
the Docker Hub image pull). What is stored, where it goes, retention, your
rights and the deletion channel are described in
[PRIVACY.md](https://github.com/Moechz/nzbget/blob/main/PRIVACY.md).

## Notices

NZBGet is GPL-2.0 (upstream `COPYING`; the image label records GPL-3.0-only,
see [NOTICE.md](https://github.com/Moechz/nzbget/blob/main/NOTICE.md)). The
package itself is MIT. NZBGet, LinuxServer.io, TerraMaster and Docker are
trademarks of their owners; this is an independent community package.
