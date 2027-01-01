# SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
# SPDX-License-Identifier: MIT

FROM alpine:3.25

ARG TARGETARCH=amd64
ARG PB_VERSION=0.40.6
ARG PB_SHA256_amd64=0e1f609158ed945f809f8a02ae012aa0427129c66ebb63c1aee76f2c0309373f
ARG PB_SHA256_arm64=d22c66ceb67ca92b7d767f36d826e848a276bcfa3c197ead20bf87c42208984f

RUN eval "sum=\$PB_SHA256_${TARGETARCH}" \
  && wget -T 60 -qO /tmp/pb.zip "https://github.com/pocketbase/pocketbase/releases/download/v${PB_VERSION}/pocketbase_${PB_VERSION}_linux_${TARGETARCH}.zip" \
  && echo "${sum}  /tmp/pb.zip" | sha256sum -c - \
  && unzip -q /tmp/pb.zip pocketbase -d /usr/local/bin \
  && rm /tmp/pb.zip \
  && adduser -D -u 10001 cinema \
  && mkdir /data && chown cinema /data

COPY pb_hooks /app/pb_hooks
COPY pb_migrations /app/pb_migrations

USER cinema
VOLUME /data
EXPOSE 8090
ENTRYPOINT ["pocketbase", "--dir=/data", "--hooksDir=/app/pb_hooks", "--migrationsDir=/app/pb_migrations"]
CMD ["serve", "--http=0.0.0.0:8090"]
