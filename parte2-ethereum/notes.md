
```bash
> for participant in alice bob carol; do
  address="$(jq -r '.data[0].address' "data/$participant/wallet.json")"
  
  docker compose exec -T anvil sh -lc \                          
    "cast send $address --value 10ether --rpc-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"

  echo "Enviados 10 ETH a $participant ($address)"
done
```

```bash
> for participant in alice bob carol; do
  address="$(jq -r '.data[0].address' "data/$participant/wallet.json")"
  balance="$(docker compose exec -T "$participant" sh -lc \
    "cast balance $address --rpc-url http://anvil:8545 --ether")"
  echo "$participant: $balance ETH"
done
alice: 10.000000000000000000 ETH
bob: 10.000000000000000000 ETH
carol: 10.000000000000000000 ETH

```

```bash
> docker compose up -d
[+] up 1/1
 ✔ Container hucha-alice Started                                                                      14.3s~/ICAI/moodle/criptografia/blockchai
> docker compose exec alice sh -lc 'cast chain-id --rpc-url "$SEPOLIA_RPC_URL"'
11155111

```

https://sepolia-faucet.pk910.de/#/mine/63fe12c0-2329-488b-8760-71a947b5ec4e

```bash
> docker compose exec -it alice cast wallet new sepolia-deployer
Enter secret: 
Created new encrypted keystore file: /workspace/wallet/.foundry/keystores/sepolia-deployer
> docker compose up -d
[+] up 1/1
> docker compose exec alice sh -lc 'ls -la /workspace/wallet'
total 12
drwxr-xr-x 3 foundry foundry 4096 Dec  7 01:22 .
drwxr-xr-x 4 root    root    4096 Dec  7 01:30 ..
drwxr-xr-x 3 foundry foundry 4096 Dec  7 01:22 .foundry
> docker compose exec alice sh -lc 'cast wallet list'
sepolia-deployer (Local)
> docker compose exec alice sh -lc 'cast wallet address --account sepolia-deployer'
Enter keystore password:
> docker compose exec alice sh -lc 'cast balance 0xAf27E69E6de9A30521Fd78873Cd32Fe2e0d4BF63 --rpc-url "$SEPOLIA_RPC_URL" --ether'
0.217500000000000000


```
