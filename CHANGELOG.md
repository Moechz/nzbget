# Changelog

All notable user-visible changes to the NZBGet TOS application package.

## 26.3-8 — 2026-12-01

Re-review remediation for the 26.3-7 (aarch64) on-hold notice: **T1** (high or
critical CVE) plus **P2**, which the reviewer raised in the same table and which
blocks the resubmission. One package pair covers both architectures; port 8017
is unchanged.

### T1 — high-severity CVEs in the base image
- The review mail named no CVE number, component or scan report (the report was
  an attachment and did not reach the packager). The image shipped in 26.3-7
  (`26.3.20261120`, LinuxServer `v26.3-ls273`) contains **libxml2 2.13.9-r3**.
  An OSV query for that exact Alpine 3.24 version returns **12 open CVE
  entries**, several of them CVSS 7.8 high (CVE-2026-11979, CVE-2026-86138,
  CVE-2026-86139, CVE-2026-86140, CVE-2026-86142, CVE-2026-86143); it is the
  only vulnerable package in the image.
- Image upgraded to `linuxserver/nzbget:26.3.20261127` (LinuxServer
  `v26.3-ls274`, built 2026-11-27), pinned by index digest
  `sha256:c2c2d92d62e6c1c2ed054fc0bbfc9ca3629b38ba7d10714af0031a46ea92e18d`.
  It ships **libxml2 2.13.9-r5** (all 12 fixed) and also updates expat
  2.10.0 → 2.11.0, libffi 3.5.2 → 3.8.2, python3 3.14.10-r1 → -r2 and zstd
  1.5.7 → 1.6.0.
- Re-check of all 72 installed Alpine packages in the new image through the OSV
  API: **no known vulnerability**. NZBGet itself stays at 26.3, the current
  upstream release (upstream has published no 26.4).

### P2 — help pointed at a source-browsing page (blocking)
- `help` was `github.com/Moechz/nzbget/blob/main/PRIVACY.md`, which the reviewer
  rejected. Added `docs/index.md` (install, first login, add provider, ports,
  data, backup, update, uninstall, troubleshooting) and published it with GitHub
  Pages; `help` is now <https://moechz.github.io/nzbget/> — anonymous HTTP 200,
  rendered HTML, no sign-in.
- `tools/verify.py` now fails the build if `help` is not https, is a private or
  loopback address, a `file:`/relative path, or a `blob|tree|raw` URL on a
  code-hosting site.

### F10 — sensitive information in logs
- The wrapper no longer prints the generated control password. It is written to
  `config/control-password.txt` (mode 0600) and the log only names that file;
  `nzbget.conf` still stores it for the API. The container log therefore carries
  no credential.

### F9 / F11 — documented (not code-fixable in a Docker package)
- F9: the service already uses `restart: unless-stopped`; recovery after a NAS
  restart additionally needs DockerEngine and the App Center auto-start setting,
  which a package cannot control. README and the help page state this.
- F11: Docker packages have no uninstall hook. README, PRIVACY and the help page
  spell out that uninstalling keeps `DockerAppData/nzbgetdocker/` and that
  deleting that folder removes configuration, queue, logs and downloads.

## 26.3-7 — 2026-11-25

Remediation of the App Center listing review of 26.3-5 (x86_64). One version
covers both architectures; port 8017 is unchanged.

### Security / CVE (T1)
- Image upgraded `linuxserver/nzbget:26.3.20261106` (LinuxServer `v26.3-ls271`,
  Alpine 3.24.3) → `linuxserver/nzbget:26.3.20261120` (LinuxServer `v26.3-ls273`,
  Alpine 3.24.4), which carries the updated base-system packages for the CVE
  scan report. NZBGet itself is 26.3, the current upstream stable release; the
  multi-arch index digest is recorded in `NOTICE.md`.

### Credentials (T2)
- The image's default configuration ships a well-known control password and a
  dummy news server (placeholder host, account `user`/`pass`). The wrapper now
  reads those values from the image's own template and removes both: the dummy
  server is deactivated and cleared, and a random 32-hex-character control
  password is generated on first start (or once on upgrade from a build that
  still used the shipped default) and printed in the container log. The shipped
  default is rejected by the running instance.
- `nzbget.conf` is forced to mode 0600 inside a 0700 data directory (it holds
  the news-server and SMTP passwords).

### Privacy and compliance (C3, C4, C5, C6, C8)
- Added `PRIVACY.md`: what is stored and where, every outbound endpoint with the
  data sent and the destination/region (Usenet provider over NNTP, RSS feeds,
  the GitHub extension catalogue, SMTP notifications, user-installed scripts,
  Docker Hub, DNS), retention (including the 3-day rotating log), user rights,
  security measures and the deletion channel.
- Added `NOTICE.md`: verified upstream licence, multi-arch image digests,
  bundled components and licences, trademark and non-affiliation statement.
- `help` in `config.ini`/`tosapp.json` now opens
  `https://github.com/Moechz/nzbget/blob/main/PRIVACY.md`, a public page.
- Documentation corrected to what the container actually writes (config, queue,
  `nzb/`, `tmp/`, `scripts/`, dated log files, `downloads/completed`,
  `downloads/intermediate`) — the previous text claimed logs went to stdout only.
- Declared and documented that a fresh install contacts nothing: the template's
  placeholder news server is removed instead of being left active.

### Description (C9)
- `descript`, `important` and `release_note` rewritten to the delivered
  functionality, and the ASCII semicolons that the store parser treats as an INI
  comment (truncating the description) removed. `zh-cn` and `zh-hk` rewritten
  from scratch instead of the reused copy.

### Runtime hardening (F11, S11)
- `cap_drop: [ALL]` and `no-new-privileges:true` added; non-root `1000:1000`
  unchanged. The entrypoint exports the generated login; the data directory and
  its files are documented for a complete uninstall (Docker packages have no
  uninstall hook).

### Packaging
- The default password literal is no longer repeated in the packaging comments;
  the wrapper reads it from the image template. 26.3-6 was an interim submission
  of these same changes and was withdrawn in favour of this build (only the
  comment text and the version differ).

### Notes
- 26.3-3/4/5 were re-submission builds of the same four files; this entry
  supersedes them.
- Upgrading keeps `/Volume1/DockerAppData/nzbgetdocker/` (settings, queue,
  downloads). The first start after the upgrade generates the new control
  password if the old build's shipped-default password is still in place; read it
  with `docker logs nzbgetdocker | grep -A3 'web login generated'`.

## 26.3-2 — 2026-11-12

### Changed
- Icon: replaced the letter monogram with a functional vector mark that describes what the app does (the upstream project does not publish a compliant SVG).

## 26.3-1 — 2026-11-09

### Added
- First release. NZBGet (`linuxserver/nzbget:26.3.20261106`, Docker Hub official image, unmodified)
  packaged as a TOS 7 Docker application, published on port 8017 and running
  as a non-root user (1000:1000).
- Persistent data is kept under `/Volume1/DockerAppData/nzbgetdocker/`.
