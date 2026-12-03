FROM alpine AS build

ARG DIRVISH_GIT_REF
ARG DIRVISH_VERSION

RUN DIRVISH_DIR="dirvish_$(echo "${DIRVISH_VERSION}" | tr '.' '_')" && \
    wget -q "https://github.com/dirvish/dirvish/archive/${DIRVISH_GIT_REF}.tar.gz" -O dirvish.tar.gz && \
    mkdir -p /dirvish && \
    tar -xzf dirvish.tar.gz --strip-components=2 -C /dirvish "dirvish-${DIRVISH_GIT_REF}/${DIRVISH_DIR}"

FROM alpine

ENV PERL_MM_USE_DEFAULT=1

COPY --from=build /dirvish /tmp/dirvish
COPY dirvish/installer.sh /tmp/installer.sh
COPY dirvish/master.conf /etc/dirvish/master.conf
COPY docker/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN apk update && \
    apk add --no-cache busybox-suid findutils openssh-client perl perl-utils perl-time-parsedate rsync tzdata && \
    apk add --no-cache --virtual .build-deps expect make && \
    cpan install CPAN && \
    cpan install Time::Period && \
    /tmp/installer.sh && \
    apk del .build-deps && \
    rm -rf /root/.cache /tmp/* /var/cache/apk/* /var/tmp/*

RUN rm -rf /var/spool/cron/crontabs && \
    mkdir -p /var/spool/cron/crontabs && \
    cat <<EOF > /var/spool/cron/crontabs/root
0 0 * * * { dirvish-runall && dirvish-expire; } >> /var/log/cron/cron.log 2>&1
EOF

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["crond", "-f"]
