FROM node:20-alpine AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build
RUN for page in dist/public/*.html; do \
    [ "${page##*/}" = index.html ] && continue; \
    cp "$page" "${page%.html}"; \
  done

FROM joseluisq/static-web-server:2.44.4@sha256:9816c7236b4ff2b591f0866870943efd56887803bf6fd4e7d7195790933b58d9 AS static-server

FROM scratch

COPY --from=static-server /static-web-server /static-web-server
COPY --chown=65534:65534 --from=build /app/dist/public /public
COPY sws.toml /sws.toml

USER 65534:65534
EXPOSE 8080

ENTRYPOINT ["/static-web-server"]
CMD ["--config-file", "/sws.toml"]
