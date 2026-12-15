ARG VARNISH_IMAGE=varnish:9.1.0

FROM ${VARNISH_IMAGE} AS vmod-dynamic

ARG VMOD_DYNAMIC_COMMIT=4eba23942b618826109db7e5cb880d950f8d6e39

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      "varnish-dev=$(dpkg-query -W -f='${Version}' varnish)" \
      autoconf automake ca-certificates curl gcc libtool make pkg-config python3-docutils \
 && SKIP_CHECK=1 install-vmod "https://github.com/nigoroll/libvmod-dynamic/archive/${VMOD_DYNAMIC_COMMIT}.tar.gz"

FROM ${VARNISH_IMAGE}

LABEL org.opencontainers.image.authors="EEA: IDM2 A-Team <eea-edw-a-team-alerts@googlegroups.com>" \
      org.opencontainers.image.source="https://github.com/eea/eea.docker.varnish"

COPY --from=vmod-dynamic /usr/lib/varnish/vmods/libvmod_dynamic.so /usr/lib/varnish/vmods/
COPY --chmod=0755 src/*.sh /

ENV VARNISH_HTTP_PORT=6081

USER 1000:1000

EXPOSE 6081 8443

HEALTHCHECK --interval=1m --timeout=3s \
  CMD ["/docker-healthcheck.sh"]

ENTRYPOINT ["/docker-entrypoint.sh"]

CMD ["-p", "default_ttl=3600", "-p", "default_grace=3600"]
