# Changelog

## 2026-12-15 (9.1-2.0)
- Run Varnish as non-root user `1000:1000` and support read-only root filesystems
- Render VCL (`VARNISH_CFG_CONTENT`, `/varnish-config` templates, `VARNISH_*` placeholders) at startup into a writable directory (`VARNISH_WORK_DIR`, default `/tmp/varnish`, fallback `/var/lib/varnish/vcl`) instead of `/etc/varnish`
- Add `VARNISH_WORK_DIR` and `VARNISH_VCL_FILE` variables; `VARNISH_SIZE` falls back to `CACHE_SIZE`
- Deprecate/ignore `AUTOKILL_CRON` (no `cron` shipped in non-root image; schedule restarts externally)
- Update OCI image labels (`org.opencontainers.image.authors`, `org.opencontainers.image.source`)
- Add CI workflow smoke-testing non-root read-only startup and VCL placeholder rendering
- Update documentation for non-root/read-only usage

## 2026-11-10 (9.1-1.0)
- Upgrade to varnish 9.1.0
- Add `vmod_dynamic` (no longer shipped in the official varnish 9 image), built from the libvmod-dynamic 9.1 branch
- Fix `VARNISH_CFG_CONTENT` writing a literal `-e` into default.vcl (`/bin/sh` is dash on Debian)
- Fix healthcheck: use `varnishadm status` instead of the removed varnish-agent dashboard (port 6085)
- Based on the official Debian (trixie) `varnish` image instead of Alpine
- Fix `AUTOKILL_CRON`: install `cron` (Debian has no `crond`)

## 2026-01-20 (8.0-1.1)
- Upgrade to varnish 8.0.2

## 2026-01-20 (8.0-1.0)
- Upgrade to varnish 8.0.0

## 2024-12-16 (7.6-1.0)
- Upgrade to varnish 7.6.1
- Add possibility to use vcl template files from /varnish-config read-only volume
 
## 2024-06-21 (7.5-1.0)
- Upgrade to varnish 7.5.0

## 2023-12-15 (7.4-1.1)

- Upgrade to varnish 7.4.2
- Upgrade to alpine 3.19

## 2023-10-25 (7.4-1.0)

- Upgrade to varnish 7.4.1

## 2023-03-09 (7.2-1.0)

- Upgrade to varnish 7.2
- Remove unused scripts, as varnish is integrated with Rancher DNS and does not need them

## 2020-07-27 (4.1-6.5)

- Add `BACKENDS_PURGE_LIST` variable #18
- Restrict name to 40 characters #24

## 2020-01-22 (4.1-6.4)

- Add `AUTOKILL_CRON` variable

## 2019-11-21 (4.1-6.3)

- Upgrade Varnish 4.1.1, Varnish agent 4.1.4, Varnish modules 0.15.0, libvmod-digest 1.0.2
- Upgrade to Debian:stretch-slim

## 2018-06-12 (4.1-6.2)

- Fix docker-healthcheck [olafbuitelaar refs #23]

## 2018-06-06 (4.1-6.1)

- Upgrade to Varnish 4.1.10 [avoinea refs #95891]

## 2018-05-16 (4.1-6.0)

- Fix HTTPS support for single mode dashboard behind Apache, HAProxy or Nginx [avoinea refs #94528]
- Add possibility to start Varnish dashboard on different port via `DASHBOARD_PORT` environment variable [avoinea refs #94528]
- Now `DASHBOARD_SERVERS` needs `DASHBOARD_DNS_ENABLED=true` in order to discover multiple instances of the same service.
  This way you'll be able to provide direct ips or hostnames to external varnish servers.
  Also you'll be able to provide varnish agents behind Apache/HAProxy like: `varnish-1.example.com:443 varnish-2.example.com:443`
  [avoinea refs #94528]

## 2018-05-15 (4.1-5.2)

- Add varnish scale support within varnish dashboard via `DASHBOARD_SERVERS` environment variable [avoinea refs #94528]

## 2018-05-14 (4.1-5.1)

- Probe request with hostname [thomasleveil refs #22]

## 2018-04-26 (4.1-5.0)

- Add cookie configuration support via `COOKIES` and `COOKIES_WHITELIST` environment variables [twajr refs #19]

## 2018-03-28 (4.1-4.0)

- Remove chaperone, add cron and rsync for logging
- Add varnish agent 2  -  4.1.3  https://github.com/varnish/vagent2
- Add Varnish Dashboard https://github.com/brandonwamboldt/varnish-dashboard

## 2018-03-23 (4.1-3.2)

- Add Probe .request header support

- Upgrade Varnish modules: to 0.12.1

## 2017-09-07 (4.1-3.1)

- Release stable and immutable version: 4.1-3.1

- Upgrade Varnish version: 4.1.8

- Fix newlines on /etc/varnish/default.vcl on reload [chrodriguez - refs #11]

## 2017-03-27 (4.1-3.0)

- Release stable and immutable version: 4.1-3.0

- Upgrade Varnish version: 4.1.5

- Upgrade Varnish modules: 0.11.0

- Add `vmod_digest`

## 2017-03-27 (4.1-2.0)

- Release stable and immutable version: 4.1-2.0

- Possibility to disable backend probe via `BACKENDS_PROBE_ENABLED` env

## 2017-02-22 (4.1-1.0)

- Release stable and immutable version: 4.1-1.0

## 2016-04-20

- Added `centos` and `debian` tags. And when we will have an official `varnish`
  Docker Image (see this PR https://github.com/docker-library/official-images/pull/1294)
  we'll rebase to `debian`.

- Installed varnish-modules (Debian only)

- Support for named backends resolved by an internal/external DNS service (e.g. when deployed using rancher-compose)

- Auto-generate [saintmode backends](https://github.com/varnish/varnish-modules/blob/master/docs/saintmode.rst)
  if `BACKENDS_SAINT_MODE` env is provided. (Debian only)


## 2016-01-13

- Start Varnish on port *6081* instead of *80*

- Start all processes with *varnish* user instead of *root*

- Added chaperone process manager

- Improved varnish auto-reloading backends

- Fixed issue #2: Don't force malloc storage backend -
  Added possibility to override default cache settings via $CACHE_STORAGE

## 2015-07-16

- Initial public release
