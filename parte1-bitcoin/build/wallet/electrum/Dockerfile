FROM ubuntu:24.04

ENV HOME=/workspace

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    libsecp256k1-dev \
    python3 \
    python3-cryptography \
    tar \
    && rm -rf /var/lib/apt/lists/*

COPY Electrum-4.8.4.tar.gz /tmp/electrum.tar.gz

RUN mkdir -p /opt/electrum \
    && tar -xzf /tmp/electrum.tar.gz --strip-components=1 -C /opt/electrum \
    && rm /tmp/electrum.tar.gz

RUN printf '#!/bin/sh\nexec python3 /opt/electrum/run_electrum "$@"\n' \
    > /usr/local/bin/electrum \
    && chmod +x /usr/local/bin/electrum

ENTRYPOINT ["python3", "/opt/electrum/run_electrum"]
