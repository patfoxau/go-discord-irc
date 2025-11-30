ARG GOLANG_VERSION=1.24
FROM golang:$GOLANG_VERSION AS builder

WORKDIR /build

# Let's cache modules retrieval - those don't change so often
COPY go.mod .
COPY go.sum .
RUN go mod download

COPY . .
RUN go build

WORKDIR /dist
RUN cp /build/go-discord-irc ./go-discord-irc

RUN ldd go-discord-irc | tr -s '[:blank:]' '\n' | grep '^/' | \
    xargs -I % sh -c 'mkdir -p $(dirname ./%); cp % ./%;'
RUN mkdir -p lib64 && cp /lib64/ld-linux-x86-64.so.2 lib64/

FROM scratch

COPY --chown=0:0 --from=builder /dist /

WORKDIR /data

CMD ["/go-discord-irc", "--config", "config.yml"]

