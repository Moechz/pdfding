# Changelog

All notable user-visible changes to the Pdfding TOS application package.

## 1.15.1-1 — 2026-12-11

Review remediation for [Pdfding] 1.15.0-1 (x86_64 and aarch64). The full review body
contained blocking items outside the C1/C2/C3 list: **P2, P3, S1, S2, S3, F1, F2, F3**
and **H3** on aarch64. All of them are answered here, one row per item.

### Changed
- **T1 / upstream:** upgraded `mrmn/pdfding:v1.15.0` → `v1.15.1`, the newest upstream
  release (2026-12-01). The multi-arch index digest is
  `sha256:d1f301ed…68fa7a6b`; the database and media volume paths are unchanged and
  migrations run automatically.
- **P3 / H3 — duplicate display name.** The listing is now **Pdfding PDF Manager**
  instead of “Pdfding”. Three applications used the bare name (limit two:
  `pdfding-extra-tnas`, `pdfding-extra-tnas-arm64`, `pdfdingdocker`); the app id stays
  `pdfdingdocker`, and every language block and the metadata were updated.
- **C1 — official URL.** `config.ini.official` and `tosapp.json.official` now point at
  the upstream <https://codeberg.org/mrmn/PdfDing> instead of the maintainer mirror.
  The duplicate `Official` key was removed.

### Fixed
- **P2 / C3 — help link.** The help target is now the rendered GitHub Pages document
  **<https://moechz.github.io/pdfding/>** (source `docs/index.md`), with the privacy
  policy at <https://moechz.github.io/pdfding/privacy.html>. It is not a
  `github.com/.../blob|tree|raw/` source-browsing page. Both `src/config.ini` and
  `tosapp.json` were changed and the built package was unpacked to confirm the value.
- **C2 — md5.** `config.ini.md5` is populated by `scripts/build.sh` with a reproducible
  package-payload digest (see README “C2 package md5”); `scripts/check-md5.sh`
  recomputes it from a built package and `tools/verify.py` rejects an empty value.
- **S1 — base-image HIGH findings.** The image is the latest upstream release, but its
  base layer is still Alpine 3.24.3 (`/etc/alpine-release` extracted from the image).
  The inherited findings are documented in `NOTICE.md` §3 together with the follow-up
  plan and are **not claimed as fixed**.
- **S2 — resource limits.** Added `mem_limit: 512m`, `cpus: 1.0` and
  `pids_limit: 256`; `config.ini.low_memory` is 512.
- **S3 — log rotation.** Added `logging.driver: json-file` with `max-size: 10m` and
  `max-file: "3"`.
- **F1 — SMTP.** Documented the optional `EMAIL_BACKEND=SMTP` / `SMTP_*` settings in
  the help page and a commented block in the compose file, and state clearly that
  registration works without e-mail confirmation (upstream defaults it to optional).
- **F2 — zh-cn release note.** The `zh-cn` and `zh-hk` release notes are now Chinese;
  the old English text was removed.
- **F3 — collection field.** Documented in the help page and the **Important** field
  that the upload form pre-selects the current collection, has no empty option, and
  therefore requires selecting a collection (upstream design).

### Added
- `docs/index.md` and `docs/privacy.md` — the rendered help and privacy site.
- `test/smoke.sh` — functional probe: home page, signup, upload through the real form
  and list verification.
- `scripts/check-md5.sh` — C2 digest verifier.

## 1.15.0-1 — 2026-11-25

Review remediation for [Pdfding] 1.7.2-3 (x86_64) with blocking items F5 and S11,
plus C3 and C7, and an upstream upgrade (T1).

### Changed
- **T1:** upgraded the image from `mrmn/pdfding:v1.7.2` to `mrmn/pdfding:v1.15.0`
  (multi-arch index pinned by digest). The `db` and `media` volume paths are
  unchanged; migrations run automatically on start.
- Entrypoint now calls upstream `./entrypoint.sh` (1.15.0) instead of
  `./bootstrap.sh` (1.7.2).

### Fixed
- **F5:** the HTTP login loop. Upstream defaults `SESSION_COOKIE_SECURE` to TRUE when
  the variable is absent, so the session cookie was issued with the `Secure` flag over
  plain HTTP and never sent back. Both `SESSION_COOKIE_SECURE` and
  `CSRF_COOKIE_SECURE` are now explicitly `FALSE` for the LAN HTTP deployment, and
  `ACCOUNT_DEFAULT_HTTP_PROTOCOL` is `http`.
- **S11:** data directory and database permissions. The wrapper sets `umask 077` and,
  on every start, forces the `db`/`media` directories to `0700` and the database files
  to `0600` (also repairs installs upgraded from 1.7.2-3). The container already runs
  as uid 1000.

### Documentation
- **C3:** added a privacy policy link to the App Center Help field and rewrote
  `PRIVACY.md` for the features and data flows actually delivered. That first Help
  target was a GitHub source view, which review P2/C3 rejected in 1.15.0-1; 1.15.1-1
  replaces it with the rendered GitHub Pages site.
- **C7:** documented the access, export, correction and deletion channels, including
  account self-deletion and the local administrator password-reset command used
  because no SMTP backend is configured.
- **C8:** replaced the generic third-party table with the real endpoints (Docker Hub
  image pull, optional OIDC, optional SMTP, direct shared links). Confirmed that the
  app has no OCR, AI, analytics, CDN or update-check traffic.
- **C9:** rewrote the `zh-cn` and `zh-hk` descriptions to match the delivered
  features, removed ASCII semicolons from every `.lang` value, and removed the stale
  `probe` block from `tosapp.json`.
- `NOTICE.md` now records the real AGPL-3.0-only upstream licence, the image digest
  and the MIT licence of this packaging.

## 1.7.2-2 — 2026-11-12

### Changed
- Icon: replaced the letter monogram with a functional vector mark that describes what the app does (the upstream project does not publish a compliant SVG).

## 1.7.2-1 — 2026-11-11

### Added
- First release. Pdfding (`mrmn/pdfding:v1.7.2`, Docker Hub official image, unmodified)
  packaged as a TOS 7 Docker application, published on port 8056 and running
  as a non-root user (1000:1000).
- Persistent data is kept under `/Volume1/DockerAppData/pdfdingdocker/`.
