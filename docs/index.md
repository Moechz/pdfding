---
title: Pdfding PDF Manager for TerraMaster TOS
---

# Pdfding PDF Manager for TerraMaster TOS 7

PdfDing is a self-hosted PDF manager, viewer and editor. This package installs it as a
Docker application in the TerraMaster App Center, using the official upstream image
`mrmn/pdfding:v1.15.1` from Docker Hub (multi-arch index, used unmodified).

This page is the end-user help document for the package and the target of the `help`
field in the application metadata. The full privacy policy is on a separate rendered
page: [Privacy policy](privacy.html).

- Package version: **1.15.1-1** (upstream PdfDing **1.15.1**, released 2026-12-01)
- Open: `http://<NAS-IP>:8056/`
- Data: `/Volume1/DockerAppData/pdfdingdocker/`
- Image: `mrmn/pdfding:v1.15.1`, index digest
  `sha256:d1f301ed254f7bf82cbb2c8f0320ed483a16863d441587a82f94a8bd68fa7a6b`

## Install

1. Open **App Center**, search for **Pdfding PDF Manager** and choose **Install**.
   DockerEngine is installed automatically when it is missing.
2. The package creates `/Volume1/DockerAppData/pdfdingdocker/db/` and
   `/Volume1/DockerAppData/pdfdingdocker/media/`. Both survive restarts, updates and
   reinstalls (choose “keep data” when uninstalling).
3. Open `http://<NAS-IP>:8056/` or use the **Open** button in the App Center.

## Create the first account

On the first visit, choose **Sign up** and register with an e-mail address and a
password. **Registration works without e-mail confirmation** — the account is usable
immediately. The confirmation e-mail is optional in PdfDing, and this package does not
configure SMTP by default, so the message is only written to the container log
(`docker logs pdfdingdocker`). No mail server is required to use the app.

The first account is a normal account. Additional users can register while sign-up is
open, or an administrator can create them in the Django admin at
`http://<NAS-IP>:8056/admin/`.

## Upload a PDF and choose a collection

1. Open a workspace and click **Add PDF**.
2. Drop a PDF file into the dialog, or use the file picker.
3. **Select the destination collection in the Collection field.** The field is
   pre-filled with your current collection and deliberately has **no empty option**:
   every PDF belongs to exactly one collection. Pick another collection from the list
   if needed, then confirm the upload.
4. The PDF appears in the PDF overview and in the selected collection. If you do not see
   it, check that you are viewing the same collection in the sidebar.

This behaviour is upstream PdfDing’s design, not a packaging bug. The package documents
it here and in the App Center **Important** field.

## Features

- PDF library with workspaces, collections, nested tags, starring and archiving
- Browser PDF viewer that remembers the reading position, plus reading progress
- Annotations: highlights, comments, drawings, text edits and saved signatures
- Export of annotations, highlights and PDF metadata
- Search by file name and advanced filtering on metadata
- Sharing of PDFs and collections by link or QR code, with optional password, expiry
  date and view limit
- Optional OIDC single sign-on and optional TOTP/WebAuthn two-factor authentication
- Multi-user accounts with per-user workspaces
- English user interface

The app does **not** include OCR, full-text search of PDF contents, AI features or
cloud conversion. It does not send PDF content to any third party. If you need OCR, run
it separately before uploading the PDF.

## Optional SMTP (password-reset and confirmation e-mail)

SMTP is **off by default**. The app works without it, including registration. To let
PdfDing send password-reset and confirmation e-mail, add these variables to the Docker
application (App Center → the application → Settings → Environment, or the compose
file) and restart:

| Variable | Example | Meaning |
|---|---|---|
| `EMAIL_BACKEND` | `SMTP` | Enables the SMTP backend; any other value keeps the console backend |
| `SMTP_HOST` | `smtp.example.com` | Mail server host |
| `SMTP_PORT` | `587` | Mail server port (default 587) |
| `SMTP_USER` | `pdfding@example.com` | SMTP user |
| `SMTP_PASSWORD` | *(your password)* | SMTP password — stored by you, never in this package |
| `SMTP_USE_TLS` | `TRUE` | STARTTLS on port 587 |
| `SMTP_USE_SSL` | `TRUE` | Implicit TLS (use instead of TLS, usually port 465) |
| `EMAIL_ADDRESS` | `pdfding@example.com` | From: address |

Without SMTP, an administrator can reset a password from the NAS shell:

```bash
docker exec -it pdfdingdocker python manage.py shell -c \
  "from django.contrib.auth.models import User; u=User.objects.get(email='user@example.com'); u.set_password('NEW-PASSWORD'); u.save()"
```

## Data, backup, update and removal

| | |
|---|---|
| Database | `/Volume1/DockerAppData/pdfdingdocker/db/db.sqlite3` |
| PDFs and previews | `/Volume1/DockerAppData/pdfdingdocker/media/` |
| Secret key / task queue | `/Volume1/DockerAppData/pdfdingdocker/db/` |
| Logs | `docker logs pdfdingdocker` (json-file, 10 MB × 3) |

- **Backup:** stop the container and copy the whole
  `/Volume1/DockerAppData/pdfdingdocker/` folder, or snapshot it with the NAS backup
  tools. Nothing else is needed.
- **Update:** install the newer App Center version. The upstream entrypoint runs the
  database migrations automatically on start; the volume paths are unchanged.
  **Back up first** before a major upgrade.
- **Uninstall:** remove the app in the App Center. The data folder is kept unless you
  choose “delete data”. To delete everything, stop the container and remove
  `/Volume1/DockerAppData/pdfdingdocker/`.
- **Reset the app:** stop the container, remove
  `/Volume1/DockerAppData/pdfdingdocker/`, start it again. This permanently deletes the
  library and accounts.

## Security and permissions

- Runs as the unprivileged user **uid 1000**, never as root. No privileged mode, no
  host network, no `cap_add`, no Docker socket.
- Data directories are `0700`; database files and the secret key are `0600`.
- Resource limits: 512 MB memory, 1 CPU, 256 PIDs. Log rotation: 10 MB × 3.
- The UI is plain **HTTP** on the LAN because the App Center opens it that way. Put it
  behind a TLS reverse proxy before exposing it to the internet, and then set
  `CSRF_COOKIE_SECURE=TRUE` and `SESSION_COOKIE_SECURE=TRUE`.
- Optional TOTP/WebAuthn two-factor authentication is available in the account settings.

## Privacy

The developer operates no server and receives no data. PDFs, accounts, annotations and
settings stay on your NAS; there is no telemetry, analytics, advertising, CDN or update
check. Optional OIDC and SMTP connections are made only when you configure them. No OCR
or AI service is used.

Read the full [privacy policy](privacy.html) for the data inventory, retention,
third-party endpoints, your access/export/deletion rights and the contact address.

## Architecture

The upstream image is a multi-architecture OCI index:

| Platform | Manifest |
|---|---|
| Index | `sha256:d1f301ed254f7bf82cbb2c8f0320ed483a16863d441587a82f94a8bd68fa7a6b` |
| `linux/amd64` | `sha256:e05e772fa3bb29e4e73f7a89e8a1fcd5e86dfed1c3c898551c3afa4ae28ff2a9` |
| `linux/arm64` | `sha256:4d7931c26bcd68fb38d12e60f60584bfe07efc2934ab069d1f485c331c1d651b` |

Both the x86_64 and the aarch64 package use the same multi-arch image; there is no
architecture-specific code in the package.

## Changes in 1.15.1-1

This release answers the App Center review (P2, P3, S1, S2, S3, C1, C2, C3, F1, F2,
F3, H3):

- The Help link now opens this rendered page, not a GitHub `blob` source view (P2/C3).
- The listing is named **Pdfding PDF Manager** so it no longer shares the exact display
  name of the two `pdfding-extra-tnas` listings (P3/H3).
- `config.ini` `official` points at the upstream project
  <https://codeberg.org/mrmn/PdfDing>, not the maintainer mirror (C1).
- `config.ini` `md5` is populated by the build pipeline (C2).
- Added memory/CPU/PID limits and bounded json-file logging (S2/S3).
- Upgraded to upstream 1.15.1, the latest release (S1/T1). The image base layer still
  reports Alpine 3.24.3; inherited HIGH findings are documented in `NOTICE.md` and are
  not claimed as fixed.
- Documented optional SMTP and that registration works without e-mail (F1), and that
  the upload form requires selecting a collection (F3). The zh-cn/zh-hk release notes
  are translated (F2).

## Help and contact

- Upstream project and documentation: <https://codeberg.org/mrmn/PdfDing> ·
  <https://docs.pdfding.com>
- Package source, issues and changelog: <https://github.com/Moechz/pdfding>
- E-mail: moechz@163.com
