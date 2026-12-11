# pdfding-for-tos

> TerraMaster TOS 7 App Center — **Docker application** package for
> [PdfDing](https://codeberg.org/mrmn/PdfDing), a self-hosted PDF manager,
> viewer and editor.

Package version **1.15.1-1** packages upstream **PdfDing 1.15.1** (released
2026-12-01). The App Center listing is named **Pdfding PDF Manager** to keep it
distinct from the two `pdfding-extra-tnas` listings that share the bare name
“Pdfding” (review P3/H3).

## What this is

A four-file TOS Docker application archive (`pdfdingdocker.tar.gz`) that installs
PdfDing on TOS 7 through the App Center:

- `config.ini` — TOS application metadata (`application_type: docker`, id `pdfdingdocker`)
- `pdfdingdocker.lang` — 23-language superset (TOS requires 14)
- `pdfdingdocker.svg` — application icon
- `docker-compose.yml` — one service, image `mrmn/pdfding:v1.15.1`

The repository also contains the complete source of the package: the `src/`
templates, the deterministic build scripts, the review-standards self-check, the
GitHub Pages help site and the isolated staging tests.

## Features delivered

- PDF library with workspaces, collections, nested tags, starring and archiving
- Browser PDF viewer that remembers the reading position, plus reading progress
- Annotations: highlights, comments, drawings, text edits and saved signatures
- Export of annotations, highlights and PDF metadata
- Search by file name and advanced filtering on metadata (title, author, abstract,
  DOI, keywords, journal, publisher, year, description)
- Sharing of PDFs and collections by link or QR code, with optional password,
  expiry date and view limit
- Optional OIDC single sign-on and optional TOTP/WebAuthn two-factor authentication
- Multi-user accounts with per-user workspaces
- English user interface

The app does **not** include OCR, full-text search of PDF contents, AI features or
cloud conversion. It does not send PDF content to any third party. If you need OCR,
run it separately before uploading the PDF.

## How it works

| | |
|---|---|
| Container image | `mrmn/pdfding:v1.15.1` (multi-arch, Docker Hub, used unmodified; index digest `sha256:d1f301ed254f7bf82cbb2c8f0320ed483a16863d441587a82f94a8bd68fa7a6b`) |
| Open | `http://<NAS-IP>:8056/` (container port 8000) |
| Runs as | non-root, `user: "1000:1000"` (the upstream image also declares `USER nonroot`) |
| Persistent data | `/home/nonroot/pdfding/db` → `/Volume1/DockerAppData/pdfdingdocker/db`, `/home/nonroot/pdfding/media` → `/Volume1/DockerAppData/pdfdingdocker/media` |
| Resource limits | 512 MB memory, 1 CPU, 256 PIDs (`mem_limit`, `cpus`, `pids_limit`) |
| Log rotation | `json-file`, 10 MB per file × 3 files (review S3) |
| Logs | `docker logs pdfdingdocker` (stdout/stderr) |
| Data permissions | data directories `0700`, database files `0600`, secret key `0600` |

The entrypoint wrapper (`src/entrypoint.sh`) generates a persistent Django
`SECRET_KEY` in the data volume, tightens the two data directories and then hands
over to the upstream `entrypoint.sh`, which runs the database migrations and starts
gunicorn.

**Registration works without e-mail confirmation** (upstream defaults
`ACCOUNT_EMAIL_VERIFICATION` to `optional`). SMTP is **not** configured in this
package, so password-reset e-mail is not delivered by default; use the local
administrator command in `PRIVACY.md` §4. Optional SMTP settings are documented in
the help page.

## Repository layout

```text
.
├── README.md                  this file
├── CHANGELOG.md               every published version and its review fixes
├── PRIVACY.md                 privacy policy
├── NOTICE.md                  upstream licence, image digest, Alpine/S1 record
├── LICENSE                    MIT licence for this packaging
├── docs/
│   ├── index.md               rendered help page (GitHub Pages: moechz.github.io/pdfding)
│   └── privacy.md             rendered privacy policy
├── src/
│   ├── config.ini             TOS metadata template (@@VERSION@@/@@PLATFORM@@, empty md5)
│   ├── pdfdingdocker.lang     store descriptions and release notes, 23 languages
│   ├── pdfdingdocker.svg      application icon
│   ├── docker-compose.yml     service definition (entrypoint embedded at build time)
│   └── entrypoint.sh          TOS wrapper (SECRET_KEY + data permissions)
├── scripts/
│   ├── build.sh               stage → md5 → verify → deterministic tar.gz + sha256
│   ├── build-dual.sh          build both architectures and run the official check
│   └── check-md5.sh           recompute the C2 package-payload md5 from a package
├── test/
│   ├── install-and-verify.sh  on-device end-to-end test (requires root; not run here)
│   └── smoke.sh               functional probe: home page + signup + upload + list
├── tools/
│   └── verify.py              review-standards self-check used by the build
├── TOSAppSelfTestingTool      official TerraMaster package checker
└── .gitignore
```

## Architecture support

The upstream image is a multi-architecture OCI index:

| Platform | Manifest |
|---|---|
| Index | `sha256:d1f301ed254f7bf82cbb2c8f0320ed483a16863d441587a82f94a8bd68fa7a6b` |
| `linux/amd64` | `sha256:e05e772fa3bb29e4e73f7a89e8a1fcd5e86dfed1c3c898551c3afa4ae28ff2a9` |
| `linux/arm64` | `sha256:4d7931c26bcd68fb38d12e60f60584bfe07efc2934ab069d1f485c331c1d651b` |

`scripts/build-dual.sh` produces both `<appid>_x86_64.tar.gz` and
`<appid>_aarch64.tar.gz`; both are checked with the official
`TOSAppSelfTestingTool -c`. The package itself is architecture-neutral; the
architecture only selects the image manifest at install time.

## Metadata and compliance notes

| Item | Resolution |
|---|---|
| **P2/C3 — help link** | `config.ini.help` and `tosapp.json.help` are `https://moechz.github.io/pdfding/`, a rendered GitHub Pages document. It contains installation, usage, SMTP, collection-selection (F3), data/backup/uninstall and privacy-summary sections. No `github.com/.../blob|tree|raw/` URL is used. |
| **P3/H3 — duplicate name** | The listing is **Pdfding PDF Manager**; the app id stays `pdfdingdocker`. This distinguishes it from `pdfding-extra-tnas` and `pdfding-extra-tnas-arm64`. |
| **C1 — official URL** | `config.ini.official` is `https://codeberg.org/mrmn/PdfDing`, the upstream project, not the maintainer’s GitHub mirror. The duplicate `Official` key was removed. |
| **C2 — md5** | `config.ini.md5` is filled by `scripts/build.sh` with the canonical package-payload digest (see below), and checked by `tools/verify.py` and `scripts/check-md5.sh`. |
| **F1 — SMTP** | SMTP is optional and documented; accounts are usable immediately without e-mail confirmation. The compose file carries a commented `EMAIL_BACKEND`/`SMTP_*` block. |
| **F2 — zh-cn release note** | The `zh-cn` and `zh-hk` `release_note` values are translated; all other languages fall back to the English text (allowed by the guide). |
| **F3 — collection field** | Documented in the help page and the App Center **Important** field: the upload form pre-selects the current collection and has no empty option, so a collection must be selected (upstream design). |
| **S2/S3 — limits/logging** | `mem_limit: 512m`, `cpus: 1.0`, `pids_limit: 256`; `logging.driver: json-file`, `max-size: 10m`, `max-file: "3"`. |
| **S1 — base image HIGH findings** | Upgraded to the newest upstream 1.15.1. Its base layer is still Alpine 3.24.3 (checked from the image layer), so the 26 HIGH findings are inherited and are **not claimed as fixed**; the evidence and follow-up plan are in `NOTICE.md` §3. |

### C2 package md5

A tarball cannot contain the checksum of its finished self (writing the value
changes the archive). `scripts/build.sh` therefore computes a reproducible
**package-payload digest**: MD5 over the byte concatenation of `config.ini` (with
the `md5` field empty), `pdfdingdocker.lang`, `pdfdingdocker.svg` and
`docker-compose.yml`, in that order, then writes it into `config.ini.md5`. The whole
tarball is covered by the release `.sha256` and the platform `file_hash`.

```bash
scripts/check-md5.sh out/pdfdingdocker_x86_64.tar.gz   # embedded == computed
```

## Privacy

This application runs entirely on your NAS. **The developer does not collect, receive
or have access to any data processed by the application.** There is no telemetry, no
analytics, no advertising and no update check. The package Help button opens the
rendered help site <https://moechz.github.io/pdfding/>, which links to the full
policy at <https://moechz.github.io/pdfding/privacy.html>.

| Topic | Detail |
|---|---|
| Data processed | Accounts (e-mail, password hash, optional 2FA), PDFs, PDF metadata, tags, collections, workspaces, annotations, signatures, reading progress, shared links, the Django secret key and the task queue. |
| Where it is stored | `/Volume1/DockerAppData/pdfdingdocker/` on your NAS. Nothing is uploaded to the developer. |
| Retention period | Until **you** delete it. Shared links can expire by date or view count. Uninstalling keeps the data unless you tick “delete data”. |
| Access / export | Download PDFs, export annotations/highlights/metadata in the app, or copy the whole data folder after stopping the container. |
| Correct | Edit metadata, tags, collections, annotations and profile settings in the web UI. |
| Delete | Delete PDFs and shares in the UI. Delete the account in **Account settings → Danger settings → Delete account**. For complete removal, uninstall with “delete data” or remove `/Volume1/DockerAppData/pdfdingdocker/`. |
| Password reset | SMTP is not configured in this package, so “forgot password” does not send e-mail. Reset locally with `docker exec -it pdfdingdocker python manage.py shell -c "from django.contrib.auth.models import User; u=User.objects.get(email='user@example.com'); u.set_password('NEW-PASSWORD'); u.save()"`. |
| Deletion / assistance channel | Local channels above, or e-mail **moechz@163.com** (answered within 30 days). |
| Security measures | Non-root uid 1000, no privileged mode, no host network, no `cap_add`, no Docker socket, one published port; data `0700`/`0600`; image pinned to a fixed version tag; optional 2FA; 512 MB/1 CPU/256 PID limits and bounded logs. |
| Children | Not directed at children. |

## Third-party services (API disclosure)

The developer operates no server in this path. The app contacts only the endpoints
below; PDF content never leaves the NAS.

| Service | Endpoint | Data sent | Destination / region |
|---|---|---|---|
| Image pull | `registry-1.docker.io` / `auth.docker.io` or your DockerEngine mirror | anonymous image layers, no personal data | Docker Hub, US / your mirror |
| Web UI | `http://<NAS-IP>:8056/` | all app data stays local | your NAS / LAN |
| Optional OIDC login | the provider you configure | authorisation request and the provider’s `sub`/e-mail/profile claims, no PDF content | the provider you configure |
| Optional SMTP | the mail server you configure | recipient address and confirmation/reset link, no PDF content | the mail provider you configure |
| Shared links | your NAS URL | the recipient opens your NAS directly | your NAS |
| OCR / AI / analytics / CDN / update check | none | — | — |

OIDC and SMTP are off by default in this package. See `PRIVACY.md` §6 for the full
table and for the exact conditions.

## Install, upgrade and uninstall

- **Install** from the App Center, or unpack `out/pdfdingdocker.tar.gz` for testing.
  Open `http://<NAS-IP>:8056/` and create the first account (no e-mail confirmation
  needed).
- **Upgrade from 1.15.0-1 to 1.15.1-1:** back up
  `/Volume1/DockerAppData/pdfdingdocker/` first. The upstream entrypoint runs the
  database migrations automatically on start; the `db` and `media` volume paths are
  unchanged, so the existing library is kept. The image moved from
  `mrmn/pdfding:v1.15.0` to `mrmn/pdfding:v1.15.1`.
- **Uninstall:** remove the app in the App Center. The data directory is kept unless
  you choose “delete data”; to delete everything, stop the container and remove
  `/Volume1/DockerAppData/pdfdingdocker/`.
- **LAN only:** the UI is plain HTTP. Put it behind a TLS reverse proxy before
  exposing it to the internet.

## Build

```bash
scripts/build.sh 1.15.1-1 x86_64           # -> out/pdfdingdocker.tar.gz + .sha256
scripts/build-dual.sh 1.15.1-1             # both arches + official -c check
scripts/check-md5.sh out/pdfdingdocker_x86_64.tar.gz
```

The build stages the four files, substitutes the version/platform placeholders,
embeds `src/entrypoint.sh` into the compose file (escaping every `$` as `$$`),
writes the C2 package-payload md5, removes CRLF/BOM/AppleDouble, then runs
`tools/verify.py`, a review-standards self-check (archive layout, JSON validity,
required fields, populated md5, rendered non-blob help URL, upstream official URL,
14+ language coverage, version consistency, Docker-Hub-only image, fixed tag,
reserved/recommended host ports, non-root user, per-service healthcheck/TZ/restart,
data path below the application data root, never the `/Volume*` wildcard,
comment-free sequence blocks, `x-app-meta` position, no literal secrets, no ASCII
semicolons in `.lang` values and the SVG size/element limits).

## Local verification

```bash
./TOSAppSelfTestingTool -c out/pdfdingdocker_x86_64.tar.gz
./TOSAppSelfTestingTool -c out/pdfdingdocker_aarch64.tar.gz
bash test/install-and-verify.sh            # on-device E2E, needs root
```

`test/smoke.sh` is the functional probe used by `smoke.py`. It takes the base URL
and checks the home page, creates a throw-away account, uploads a minimal PDF
through the real upload form and verifies it appears in the PDF list. It exits
non-zero on any failure.

```bash
bash test/smoke.sh http://127.0.0.1:8056
```

> Docker applications cannot be side-loaded through the App Center's manual install
> page (it accepts `.deb` only); the official self-testing tool's `-i` mode or
> `docker compose` are the only ways to install one for testing.

## Store submission checklist

1. Public GitHub repo (code, docs and README).
2. GitHub Pages enabled from `main` / `docs` → <https://moechz.github.io/pdfding/>.
3. Release tag `v1.15.1-1` with assets `pdfdingdocker_x86_64.tar.gz`,
   `pdfdingdocker_aarch64.tar.gz` and their `.sha256` files.
4. Developer platform → app `pdfdingdocker`, version `1.15.1-1`, both architectures.
5. After submission, verify the platform `file_hash` equals the local SHA-256.

## Limitations

- No OCR, full-text search or AI features (upstream does not provide them).
- No SMTP configured by default, so in-app password-reset e-mail is not delivered;
  use the local administrator command above or configure optional SMTP.
- Plain HTTP on the LAN, by design (the App Center opens the app over HTTP).
- The 26 HIGH base-image findings reported in the review are inherited from
  `mrmn/pdfding:v1.15.1` (Alpine 3.24.3) and are not fixed by this packaging; see
  `NOTICE.md` §3.
- Multi-user workspaces do not provide real-time collaboration; simultaneous edits of
  the same PDF overwrite each other.

---

Packaged for TOS 7 by Moechz. Upstream image used unmodified from Docker Hub.

## Support

- Issues and questions: <https://github.com/Moechz/pdfding/issues>
- Email: moechz@163.com
- Help: <https://moechz.github.io/pdfding/> · Privacy: [PRIVACY.md](PRIVACY.md) ·
  Licence and notices: [NOTICE.md](NOTICE.md)
