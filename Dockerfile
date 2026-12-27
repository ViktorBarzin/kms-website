# syntax=docker/dockerfile:1.29@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
ARG HUGO_VERSION=0.139.0@sha256:e64f71c80d9e9fc8593b8e91c65cbeeabf71f1b06eb129847cd9c6d8c01798be
ARG NGINX_VERSION=1.31-alpine@sha256:25a0ee122bb000ec1286aa01f6dd34c8e01fb1a2c730e723398c513093cdc2c8

FROM hugomods/hugo:${HUGO_VERSION} AS build
ARG SCRIPT_VERSION=dev
WORKDIR /src
COPY . .
RUN hugo --minify --gc --destination /out && \
    sed -i "s/__KMS_VERSION__/${SCRIPT_VERSION}/g" /out/scripts/*.ps1

FROM nginx:${NGINX_VERSION}
LABEL org.opencontainers.image.source="https://forgejo.viktorbarzin.me/viktor/kms-website" \
      org.opencontainers.image.description="kms.viktorbarzin.me — KMS activation reference"

# Strip default config so the bundled simple one stays
RUN rm -f /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /out /usr/share/nginx/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/ >/dev/null 2>&1 || exit 1
