FROM ubuntu:24.04

RUN apt-get update && apt-get install -y \
    build-essential \
    automake \
    autoconf \
    pkg-config \
    libcurl4-openssl-dev \
    libjansson-dev \
    libssl-dev \
    libgmp-dev \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/cpuminer-multi

COPY cpuminer-multi/ .

RUN ./autogen.sh \
    && ./configure --with-crypto --with-curl \
    && make -j"$(nproc)"

ENTRYPOINT ["./cpuminer"]
