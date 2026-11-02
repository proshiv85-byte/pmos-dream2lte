FROM alpine:latest
RUN apk add --no-cache python3 git sudo openssl kpartx losetup multipath-tools coreutils procps tar xz e2fsprogs util-linux
RUN adduser -D -u 1000 tot && echo 'tot ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/tot
USER tot
