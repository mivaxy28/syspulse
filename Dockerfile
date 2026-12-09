# Стадия 1: статическая сборка бинарника
FROM golang:1.21 AS build
WORKDIR /src
COPY go.mod main.go ./
RUN mkdir -p /out && \
    CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o /out/syspulse . && \
    ls -lh /out/syspulse

# Стадия 2: упаковка в .deb (dpkg-deb есть в базовом образе Ubuntu)
FROM ubuntu:22.04 AS package
WORKDIR /src
COPY main.go ./
COPY scripts/build-deb.sh scripts/build-deb.sh
COPY --from=build /out/syspulse /tmp/syspulse
RUN OUT=/out sh scripts/build-deb.sh /tmp/syspulse
