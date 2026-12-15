# Varnish Docker image

Varnish docker image with support for dynamic backends, Rancher DNS, auto-configure
and reload.

This image is generic, thus you can obviously re-use it within
your non-related EEA projects.

 - Debian **13** (trixie) - since `9.x`, based on the official Debian `varnish` image (`7.x` and `8.x` are Alpine)
 - Varnish **9.1.0**
 - Expose **6081**, **8443**
 - Runs as non-root user **1000:1000** (supports read-only root filesystem)

## Supported tags and respective Dockerfile links

  - `:7` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/blob/7.x/Dockerfile) (Alpine 3.22, Varnish 7.7.3)
  - `:8` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/blob/8.x/Dockerfile) (Alpine 3.23, Varnish 8.0.2)
  - `:9` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/blob/9.x/Dockerfile) (Debian 13, Varnish 9.1.0)



### Stable and immutable tags

  - `:4.1-6.5` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/tree/4.1-6.5/varnish/Dockerfile) - Varnish: **4.1.11** Release: **6.5**
  - `:7.2-1.0` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/tree/7.2-1.0/Dockerfile) - Varnish: **7.2** Release: **1.0**
  - `:7.4-1.1` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/tree/7.4-1.1/Dockerfile) - Varnish: **7.4.2** Release: **1.1**
  - `:7.5-1.0` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/tree/7.5-1.0/Dockerfile) - Varnish: **7.5.0** Release: **1.0**
  - `:7.6-1.0` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/tree/7.6-1.0/Dockerfile) - Varnish: **7.6.1** Release: **1.0**
  - `:7.7-1.2` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/tree/7.7-1.2/Dockerfile) - Varnish: **7.7.3** Release: **1.2**
  - `:8.0-1.2` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/tree/8.0-1.2/Dockerfile) - Varnish: **8.0.2** Release: **1.2**
  - `:9.1-1.0` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/tree/9.1-1.0/Dockerfile) - Varnish: **9.1.0** Release: **1.0**
  - `:9.1-2.0` [*Dockerfile*](https://github.com/eea/eea.docker.varnish/tree/9.1-2.0/Dockerfile) - Varnish: **9.1.0** Release: **2.0**

See [older versions](https://github.com/eea/eea.docker.varnish/releases)

### Changes

 - [CHANGELOG.md](https://github.com/eea/eea.docker.varnish/blob/master/CHANGELOG.md)

## Base docker image

 - [hub.docker.com](https://registry.hub.docker.com/u/eeacms/varnish)

## Source code

  - [github.com](http://github.com/eea/eea.docker.varnish)


## Installation

1. Install [Docker](https://www.docker.com/).

## Variables

* `VARNISH_HTTP_PORT` - varnish http port (default `6081`)
* `VARNISH_HTTPS_PORT` - varnish ssl port
* `VARNISH_SIZE` - varnish cache size (fallback: `CACHE_SIZE`)
* `VARNISH_WORK_DIR` - writable directory used to render the runtime VCL files
  (default: `/tmp/varnish`, falling back to `/var/lib/varnish/vcl`)
* `VARNISH_VCL_FILE` - path to the VCL file used by varnishd
  (default: `<VARNISH_WORK_DIR>/default.vcl` when VCL rendering is needed)
* `AUTOKILL_CRON` - **deprecated / ignored**. The image now runs as non-root
  user `1000:1000` and no longer ships `cron`; a warning is printed and you
  should schedule container restarts externally (e.g. from Kubernetes/Rancher).
* `VARNISH_CFG_CONTENT` - Multiline variable that will be written in the `default.vcl` file

## Non-root and read-only root filesystem

Since release `9.1-2.0` Varnish runs as user/group `1000:1000`, with no
privileged capabilities, and supports a read-only root filesystem (`--read-only`).
Varnish needs writable directories for its work/state data and for runtime VCL
rendering, so mount volumes (owned by `1000:1000`) on:

* `/var/lib/varnish` - Varnish work dir (shared memory, secret, state)
* `/tmp` - runtime working directory (or set `VARNISH_WORK_DIR` to another writable path)

If no writable directory is available for VCL rendering, the container exits
with an error. Note that because the root filesystem may be read-only,
`VARNISH_CFG_CONTENT`, `/varnish-config` templates and `VARNISH_*` placeholder
substitution are rendered at startup into `/tmp/varnish` (or `VARNISH_WORK_DIR`),
not into `/etc/varnish`.

## Usage

### Using `VARNISH_CFG_CONTENT`

See [docker-compose.yml](https://github.com/eea/eea.docker.varnish/blob/9.x/docker-compose.yml).

### Extend the image with a custom varnish.vcl file

The `default.vcl` file provided with this image is bare and only contains
the marker to specify the VCL version. If you plan on using a more
elaborate base configuration in your container and you want it shipped with
your image, you can extend the image in a Dockerfile, like this:

    FROM eeacms/varnish
    COPY varnish.vcl /etc/varnish/default.vcl

and then run

    $ docker build -t varnish-custom /path/to/Dockerfile

## How to add docker environment variables in varnish.vcl

1. Choose relevant variable name, starting with `VARNISH_` - eg. `VARNISH_EXAMPLE`

2. Add default value in Dockerfile 

      ENV VARNISH_EXAMPLE="GET"

3. Add variable in `<>` in varnish.vcl

      set req.http.X-Varnish-Routed = "<VARNISH_EXAMPLE>";

4. Add description in `Readme.md`

### Using a read-only volume for the vcl template files - `/varnish-config`

The volume `/varnish-config` stores the read-only vcl template configuration files.
At startup they are copied with the same structure to the runtime VCL directory
(`/tmp/varnish` by default, or `$VARNISH_WORK_DIR`), where the `VARNISH_*`
placeholder substitution is done, and Varnish is pointed to that rendered VCL.
The original files are not modified, so the volume can safely be mounted `:ro`.

### Rancher integration

Use `dynamic.director` to integrate varnish in rancher DNS - if a backend containers are changed, it knows to get the latest list of IPs automatically.

      new cluster = dynamic.director(port = "<VARNISH_BACKEND_PORT>", ttl = <VARNISH_DNS_TTL>);

`vmod_dynamic` is not part of the official varnish 9 image; this image builds it from the
[libvmod-dynamic](https://github.com/nigoroll/libvmod-dynamic) `9.1` branch.

### Upgrading from varnish 7/8

The image is now Debian based instead of Alpine. If you extend it, install packages
with `apt-get` instead of `apk`, and note that `/bin/sh` is `dash`, not busybox `ash`
(for example `echo -e` is not supported, use `printf`).

Varnish 9 removed the `synthetic()` function. Assign the body directly instead -
this also works on varnish 7 and 8:

      # vcl_synth
      set resp.body = {"<html>...</html>"};
      # vcl_backend_error
      set beresp.body = {"<html>...</html>"};


### Example:

You can use [plone-varnish](https://github.com/eea/plone-varnish) as an example of usage. 

### Upgrade

    $ docker pull eeacms/varnish


## Copyright and license

The Initial Owner of the Original Code is European Environment Agency (EEA).
All Rights Reserved.

The Original Code is free software;
you can redistribute it and/or modify it under the terms of the GNU
General Public License as published by the Free Software Foundation;
either version 2 of the License, or (at your option) any later
version.


## Funding

[European Environment Agency (EU)](http://eea.europa.eu)
