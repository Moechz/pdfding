# NOTICE — third-party components and attributions

This package (`pdfdingdocker`, TOS 7 Docker application, version 1.15.1-1) is an
independent packaging by Moechz of the upstream **PdfDing** project.

## 1. Upstream application — PdfDing

- Project: <https://codeberg.org/mrmn/PdfDing> (the project moved from GitHub to Codeberg)
- Licence: **GNU Affero General Public License v3.0 only (AGPL-3.0-only)**, verified
  against the upstream `LICENSE` at tag `v1.15.1` and the `pyproject.toml`
  (`license = "AGPL-3.0-only"`)
- Version packaged: **1.15.1**
- Copyright: the PdfDing authors, see the upstream repository and `LICENSE`
- Relationship: the upstream application is used **unmodified**, inside the container
  image published by its maintainer. No upstream source code is redistributed in this
  package.

## 2. Container image — `mrmn/pdfding:v1.15.1`

- Registry: Docker Hub, <https://hub.docker.com/r/mrmn/pdfding>
- Tag: `v1.15.1` (the latest upstream release, published 2026-12-01)
- Multi-architecture OCI index digest:
  `sha256:d1f301ed254f7bf82cbb2c8f0320ed483a16863d441587a82f94a8bd68fa7a6b`
  (`linux/amd64` `sha256:e05e772f…28ff2a9`, `linux/arm64` `sha256:4d7931c2…1d651b`)
- The image is pulled from Docker Hub (or the mirror configured in DockerEngine) at
  install time and is **not redistributed** in this package.

## 3. Base image, Alpine 3.24.3 and the inherited HIGH findings (S1)

The review reported **26 HIGH-severity vulnerabilities in the base image**. This
package uses the upstream image unmodified, so the findings come from the image’s own
Alpine base and Python/JS dependencies. What was done:

- Upgraded from PdfDing 1.15.0 to **1.15.1**, the newest upstream release
  (2026-12-01), which also refreshes the application dependencies (`!370`).
- Verified the base layer of `mrmn/pdfding:v1.15.1` (`/etc/alpine-release` extracted
  from the image layer): it is still **Alpine 3.24.3**. Alpine 3.24.4 was released on
  2026-11-05, but the upstream maintainer’s image had not been rebuilt on it at the
  time of this submission.
- This packaging cannot rebuild or republish the upstream image: the store only accepts
  Docker Hub images, and `mrmn/pdfding` belongs to the upstream maintainer. Rebuilding
  a derivative image and pushing it under this account would change the image source
  and is not an option here.
- Therefore the 26 HIGH findings are **not claimed as fixed**. The follow-up is to
  upgrade to the next upstream tag as soon as it is rebuilt on Alpine ≥ 3.24.4 (or
  runs `apk upgrade`), then rescan. Until then, the container runs non-root with no
  added capabilities and only one published port, which limits exposure, but this is a
  mitigation, not a fix.

Reproduce the base-version check:

```bash
docker run --rm --entrypoint sh mrmn/pdfding:v1.15.1 -c 'cat /etc/alpine-release'
# 3.24.3
```

## 4. Components inside the image

The upstream image is built by its maintainer on top of Alpine Linux and bundles the
application and its Python/JS dependencies. Their licences are documented in the
image’s own package metadata (`/home/nonroot/.venv`, npm notices and the bundled
`pdf.js` licence). They are shipped inside the image only and are not redistributed as
separate files by this package.

`pdf.js` is bundled by upstream under the Apache License 2.0; its licence text and
source references are kept in the image.

## 5. This packaging

The files authored for this package — `docker-compose.yml`, `config.ini`,
`pdfdingdocker.lang`, `pdfdingdocker.svg`, `src/entrypoint.sh`, the build scripts,
`tools/verify.py`, `test/install-and-verify.sh`, `docs/` and this documentation — are
released under the **MIT licence** (see `LICENSE`). They contain no upstream source
code.

### `config.ini` md5 (C2)

`config.ini.md5` is filled during the build with the canonical **package-payload MD5**:
the MD5 over the byte concatenation of `config.ini` (with the md5 field empty),
`pdfdingdocker.lang`, `pdfdingdocker.svg` and `docker-compose.yml`, in that order.
A tarball cannot contain its own finished checksum (writing the value changes the
archive), so this is the reproducible digest the pipeline records; the whole tarball is
covered separately by the release `.sha256` and the platform `file_hash`. Recompute it
from a built package with `scripts/check-md5.sh <package.tar.gz>`.

## 6. Trademarks

“PdfDing”, “TerraMaster” and “TOS” are trademarks or registered trademarks of their
respective owners. Their use here is descriptive only. This package is **not affiliated
with, sponsored or endorsed by** the upstream project or TerraMaster.

## 7. Icon

The application icon in `src/pdfdingdocker.svg` is an original mark drawn for this
package. It does not reproduce the upstream logo or any third-party logo.

## 8. Contact

Moechz — moechz@163.com — <https://github.com/Moechz/pdfding>
