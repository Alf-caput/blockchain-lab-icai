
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
