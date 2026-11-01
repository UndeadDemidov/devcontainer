# hitmaker 2.5.1
# https://github.com/zeb-link/hitmaker/tree/v2.5.1
# Static binary, same flags as scripts/build-release.sh. Config stays on the host.

FROM golang:1.26.8-alpine AS build

RUN apk add --no-cache ca-certificates

ARG VERSION=2.5.1

RUN mkdir -p /out/home \
    && CGO_ENABLED=0 GOBIN=/out \
        go install -trimpath \
            -ldflags "-s -w -X main.version=${VERSION}" \
            "github.com/zeb-link/hitmaker/v2/cmd/hitmaker@v${VERSION}" \
    && cp /etc/ssl/certs/ca-certificates.crt /out/ca-certificates.crt \
    && chown 65534:65534 /out/home

FROM scratch

COPY --from=build /out/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=build /out/hitmaker /hitmaker
COPY --from=build /out/home /home/hitmaker

ENV HOME=/home/hitmaker
USER 65534:65534
WORKDIR /home/hitmaker
ENTRYPOINT ["/hitmaker"]
