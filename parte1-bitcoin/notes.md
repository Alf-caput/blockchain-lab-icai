

```bash
> docker compose run --rm -it electrum-wallet --offline create
Container parte1-bitcoin-electrum-wallet-run-5ea2dea0665f Creating 
Container parte1-bitcoin-electrum-wallet-run-5ea2dea0665f Created 
{
    "msg": "Please keep your seed in a safe place; if you lose it, you will not be able to restore your wallet.",
    "path": "/workspace/.electrum/wallets/default_wallet",
    "seed": "text cabin dismiss hamster involve immune heart include autumn curtain figure type"
}

```

# Electrum as a docker compose service
## 1. Build the image:
```bash
> docker compose build electrum-wallet
[+] Building 7.5s (12/12) FINISHED                                                                                                             
 => [internal] load local bake definitions                                                                                                0.0s
 => => reading from stdin 706B                                                                                                            0.0s
 => [internal] load build definition from Dockerfile                                                                                      0.2s
 => => transferring dockerfile: 664B                                                                                                      0.0s
 => [internal] load metadata for docker.io/library/ubuntu:24.04                                                                           1.0s
 => [internal] load .dockerignore                                                                                                         0.2s
 => => transferring context: 2B                                                                                                           0.0s
 => [1/5] FROM docker.io/library/ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391                     0.0s
 => [internal] load build context                                                                                                         0.2s
 => => transferring context: 45B                                                                                                          0.0s
 => CACHED [2/5] RUN apt-get update && apt-get install -y --no-install-recommends     ca-certificates     libsecp256k1-dev     python3    0.0s
 => CACHED [3/5] COPY Electrum-4.8.4.tar.gz /tmp/electrum.tar.gz                                                                          0.0s
 => CACHED [4/5] RUN mkdir -p /opt/electrum     && tar -xzf /tmp/electrum.tar.gz --strip-components=1 -C /opt/electrum     && rm /tmp/el  0.0s
 => [5/5] RUN printf '#!/bin/sh\nexec python3 /opt/electrum/run_electrum "$@"\n'     > /usr/local/bin/electrum     && chmod +x /usr/loca  2.7s
 => exporting to image                                                                                                                    1.0s
 => => exporting layers                                                                                                                   0.6s
 => => writing image sha256:cbc7081db84689c9926a447b3131472d7ff1cc0e047e3be6ffd5ab5a8e2a807f                                              0.1s
 => => naming to docker.io/library/parte1-bitcoin-electrum-wallet                                                                         0.1s
 => resolving provenance for metadata file                                                                                                0.0s
[+] build 1/1
 ✔ Image parte1-bitcoin-electrum-wallet Built                                                                                              7.7s

```

## 2. Start the daemon
```bash
> docker compose up -d electrum-wallet
[+] up 1/1
 ✔ Container electrum-wallet Running                                                                                                       0.0s
> docker ps
CONTAINER ID   IMAGE                            COMMAND                  CREATED          STATUS         PORTS     NAMES
4024c3665685   parte1-bitcoin-electrum-wallet   "python3 /opt/electr…"   18 seconds ago   Up 4 seconds             electrum-wallet

```

## 3. Run CLI commands
```bash
> docker exec electrum-wallet electrum getinfo
{
    "auto_connect": true,
    "blockchain_height": 979084,
    "connected": true,
    "fee_estimates": {
        "10": 142,
        "1008": 106,
        "144": 120,
        "2": 143,
        "25": 142,
        "5": 142
    },
    "network": "mainnet",
    "path": "/workspace/.electrum",
    "server": "ecdsa.net",
    "server_height": 979084,
    "spv_nodes": 7,
    "version": "4.8.4"
}

```

## 4. Stop the daemon when finished

```bash
> docker compose down
[+] down 2/2
 ✔ Container electrum-wallet      Removed                                                                                                 11.6s
 ✔ Network parte1-bitcoin_default Removed                                                                                                  0.4s
> docker ps
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES

```

# Leveraging wallets with electrum
## Available wallets
```bash
> docker exec electrum-wallet electrum list_wallets
[]

```
## Create a wallet
```bash
> docker exec electrum-wallet electrum create
{
    "msg": "Please keep your seed in a safe place; if you lose it, you will not be able to restore your wallet.",
    "path": "/workspace/.electrum/wallets/default_wallet",
    "seed": "robot comfort vicious hero gravity glass hint lift stomach actual hotel insane"
}

```

We can load it

```bash
> docker exec electrum-wallet electrum -w /workspace/.electrum/wallets/default_wallet load_wallet
/workspace/.electrum/wallets/default_wallet
> docker exec electrum-wallet electrum list_wallets
[
    {
        "path": "/workspace/.electrum/wallets/default_wallet",
        "synchronized": true,
        "unlocked": true
    }
]

```

And close it
```bash
> docker exec electrum-wallet electrum -w /workspace/.electrum/wallets/default_wallet close_wallet
true
> docker exec electrum-wallet electrum list_wallets
[]

```

## Retrieve an address and save as QR
```bash
> docker exec electrum-wallet electrum getunusedaddress
bc1qehr65xdazegdzl9tcfl0y3pzch03w8fqdaxf4g
> qrencode -o address.png 'bc1qehr65xdazegdzl9tcfl0y3pzch03w8fqdaxf4g'
> ls
address.png  build  compose.yaml  notas.md  runtime
```

## Export private keys
```bash
> docker exec electrum-wallet electrum getprivatekeys bc1qehr65xdazegdzl9tcfl0y3pzch03w8fqdaxf4g
WARNING: ALL your private keys are secret.
Exposing a single private key can compromise your entire wallet!
In particular, DO NOT use 'redeem private key' services proposed by third parties.
p2wpkh:L3B8PviPw51uU7tSfgisw4bMmTft3TKueSnzBuj8QEBSqUcEWTFG

```

All available

```bash
> docker exec electrum-wallet electrum listaddresses \
  | docker exec -i electrum-wallet electrum getprivatekeys -
WARNING: ALL your private keys are secret.
Exposing a single private key can compromise your entire wallet!
In particular, DO NOT use 'redeem private key' services proposed by third parties.
[
    "p2wpkh:L3B8PviPw51uU7tSfgisw4bMmTft3TKueSnzBuj8QEBSqUcEWTFG",
    "p2wpkh:L3NWVe8EBpHVfV8sHMnYavp3EocsopZy6xmi9ooaPHahKob9ukkZ",
    "p2wpkh:L1y63Us9V1z2RnPRiTLWtAH7d1U39vstkkMBZzhKaS2f9gATd5hc",
    "p2wpkh:L3wM7vN4QCxvVB4gVEdovEoH1ohutWE5LeXVZ4n8N3vpAwuZ7aAC",
    "p2wpkh:L46DSWGZT9UcgcGy164VyKnNsvb49BeGtf5aagyEpP48mA2CKraX",
    "p2wpkh:L2zVheRYpznvV132nLPa1ZfD6CwgEw36hM2gSfJzbnJ853oeAP8Y",
    "p2wpkh:L4wfKdjMsysLH1HpSheQF9BKAVzGz75f2bikgP4DyBGiJNnbdWVn",
    "p2wpkh:L54a1HrBEnBjfAP4nXJ97uPgoUH7tCgVVLoo1xtb4pcgJJi6ATX2",
    "p2wpkh:L5D2hJvDXoeYCcJtmhPCDnnxiDWL8ZVCWZqnuzDnjsVKm7mWuBSt",
    "p2wpkh:L3mBXKH6F75Q2mnxbgviaQdPwG49yPDrFfNdYCWoknwASzFBimcw",
    "p2wpkh:L1eNxHWk5GApMwDjTR2fac9fBTjpLfjn64cTf63K7cZfiy1d75rt",
    "p2wpkh:KzAT4MqLfUbKhbvMxN8A86DTbQXq1wZnYpoXkouD4dYuGnXpQ1yf",
    "p2wpkh:L4h2R9ZqGE7t1mdw39w2NkauDPaaKgc1kevbyBF2tTs9GtZHCDgr",
    "p2wpkh:L5TTTP7q9gTYikP5EAJRvqPuDwisr8HKHR7be26F42MqTAvuvyxP",
    "p2wpkh:L4dhkY7jSEMXNirzJ7cyJckvt9DnRvwo6fm2ra3gMUgjeKSZobot",
    "p2wpkh:L1LXyPrnPJem9pV7nCrMgKkBmG9Jcz8QFxzp8cSXoiWrkZeg2fKz",
    "p2wpkh:KyUrSW8E2Y5Uacrq1Nk4hi89cZrSrpPsCWY7HNmpqVEjLmw5eqqG",
    "p2wpkh:L3vjnJCAb8Au56FYjsvTq4RgwipDD8d1AxH4pBrxFg9eoFxKv6Dm",
    "p2wpkh:L2X6uKbGXnD88zqFQCpKLQKuH6rQqwQiG4NHT2oKRV1JuEdrLLdQ",
    "p2wpkh:KzvsyDnFCSSdkK8EpoAhsv1iRd8opBP9WHmZsgwxFnNZfJDuGWAv",
    "p2wpkh:KyCdx3qVkBQ4PpT6uMY8RGZ5RFXY3r8YJxjyojNrtFJqaPFYRULU",
    "p2wpkh:L2Y2AwFGSKBMcjxmToiVNEoEn6UYkW58xD45jLVY5BegfBPQLC2g",
    "p2wpkh:KwxRnsYTggykWRaBbAbExPmhbGUH5WuJ4vPC7KM7H8V6oVSGMik3",
    "p2wpkh:L5gY3a39cpAfKsQunNS8acXtvJmjkc6WrU5uYAxAaP4KiQd214pM",
    "p2wpkh:L2oV97kZwnNbSYYFDZdGNXQj7AKbpNnxUyVRjuZZV8knQXgufSnY",
    "p2wpkh:L5mRfRSQ9GYQ5cWLo6f69vQ32iRbFNnriTb6sPWRmfcB5bXHbRGT",
    "p2wpkh:L53vBexQycnsauFsRyvUacp2Xd19aPwPh9bCQBqmMzffm5FaSjkU",
    "p2wpkh:L2Mv3oq8GZ8wu2JtyvmN7uZMHR8rVqapCEjfC8Fn48fnuVifdbeM",
    "p2wpkh:L36MdNU7YN1yZtbFZ6u9wgtjNh8CGyD56qHooP7aPQguNzJ4RJAs",
    "p2wpkh:Kwe5P8ZXp9QHSrZc1LotTdU8fEmUXHG6TqYpYmDFdbMwabCxFM5x"
]

```

# Cpuminer-multi as a docker compose service 
```bash 
> docker compose build cpuminer-multi
[+] Building 3.6s (12/12) FINISHED                                                                                                             
 => [internal] load local bake definitions                                                                                                0.0s
 => => reading from stdin 700B                                                                                                            0.0s
 => [internal] load build definition from Dockerfile                                                                                      0.2s
 => => transferring dockerfile: 476B                                                                                                      0.0s
 => [internal] load metadata for docker.io/library/ubuntu:24.04                                                                           1.1s
 => [internal] load .dockerignore                                                                                                         0.2s
 => => transferring context: 2B                                                                                                           0.0s
 => [1/5] FROM docker.io/library/ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391                     0.0s
 => [internal] load build context                                                                                                         0.3s
 => => transferring context: 21.01kB                                                                                                      0.0s
 => CACHED [2/5] RUN apt-get update && apt-get install -y     build-essential     automake     autoconf     pkg-config     libcurl4-open  0.0s
 => CACHED [3/5] WORKDIR /opt/cpuminer-multi                                                                                              0.0s
 => CACHED [4/5] COPY cpuminer-multi/ .                                                                                                   0.0s
 => CACHED [5/5] RUN ./autogen.sh     && ./configure --with-crypto --with-curl     && make -j"$(nproc)"                                   0.0s
 => exporting to image                                                                                                                    0.2s
 => => exporting layers                                                                                                                   0.0s
 => => writing image sha256:cc03cfc93f16942a6af14bad97f905f1401c62d26b25481c6ae812dff8459468                                              0.1s
 => => naming to docker.io/library/parte1-bitcoin-cpuminer-multi                                                                          0.0s
 => resolving provenance for metadata file                                                                                                0.0s
[+] build 1/1
 ✔ Image parte1-bitcoin-cpuminer-multi Built                                                                                               3.8s

```

# Mining in stratum.sololuck.io with cpuminer-multi
Select an address

```bash
> docker exec electrum-wallet electrum getunusedaddress
bc1qehr65xdazegdzl9tcfl0y3pzch03w8fqdaxf4g

```

Run cpuminer-multi with parameters: 
- -a sha256d: selects the SHA-256 double-hash mining algorithm.
- -o: sets the pool’s Stratum server address and port.
- -u: supplies the pool username, which here is your payout address. Some pools also allow a worker name, such as address.worker1.
- -p x: supplies the pool password; x is a placeholder accepted by some pools.

```bash
> docker compose run --rm cpuminer-multi \
  -a sha256d \
  -o stratum+tcp://stratum.sololuck.io:3335 \
  -u bc1qehr65xdazegdzl9tcfl0y3pzch03w8fqdaxf4g \
  -p x
[+]  1/1te 1/1
 ✔ Container electrum-wallet Running                                                                                                       0.0s
Container parte1-bitcoin-cpuminer-multi-run-2f3101a7f60a Creating 
Container parte1-bitcoin-cpuminer-multi-run-2f3101a7f60a Created 
** cpuminer-multi 1.3.7 by tpruvot@github **
BTC donation address: 1FhDPLPpw18X4srecguG3MxJYe4a1JsZnd (tpruvot)

[2026-12-07 00:23:20] Starting Stratum on stratum+tcp://stratum.sololuck.io:3335
[2026-12-07 00:23:20] 4 miner threads started, using 'sha256d' algorithm.
[2026-12-07 00:23:24] Stratum difficulty set to 4000
[2026-12-07 00:23:24] sha256d block 979088, diff 145088938867954.281
[2026-12-07 00:23:25] CPU #2: 6071 kH/s
[2026-12-07 00:23:25] CPU #1: 5901 kH/s
[2026-12-07 00:23:25] CPU #3: 5934 kH/s
[2026-12-07 00:23:25] CPU #0: 5632 kH/s
[2026-12-07 00:23:38] Stratum difficulty set to 1
[2026-12-07 00:24:24] CPU #0: 5702 kH/s
[2026-12-07 00:24:26] CPU #1: 5850 kH/s
[2026-12-07 00:24:26] CPU #2: 5997 kH/s
[2026-12-07 00:24:26] CPU #3: 5857 kH/s
[2026-12-07 00:25:14] CPU #1: 5853 kH/s
[2026-12-07 00:25:15] accepted: 1/1 (diff 1.282), 23409 kH/s yes!
[2026-12-07 00:25:25] CPU #0: 5659 kH/s
[2026-12-07 00:25:26] CPU #2: 5958 kH/s
[2026-12-07 00:25:27] CPU #3: 5764 kH/s
[2026-12-07 00:26:15] CPU #1: 5724 kH/s
[2026-12-07 00:26:25] CPU #0: 5618 kH/s
[2026-12-07 00:26:26] CPU #3: 5802 kH/s
[2026-12-07 00:26:27] CPU #2: 5889 kH/s
^C[2026-12-07 00:26:49] SIGINT received, exiting
```

That run appears to have connected and mined successfully:

- 4 miner threads started means it used four CPU threads.
- accepted: 1/1 means the pool accepted one share. It doesn’t mean a Bitcoin block was found.

