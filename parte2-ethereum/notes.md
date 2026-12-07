
```bash
> docker compose up -d
[+] up 2/2
 ✔ Network parte2-ethereum_default Created                                                                                                 0.4s
 ✔ Container hucha-alice           Started                                                                                                 2.5s

```

```bash
> docker exec hucha-alice cast chain-id
11155111

```

```bash
> docker exec -it hucha-alice cast wallet new sepolia-deployer
Enter secret: 
Created new encrypted keystore file: /workspace/wallet/.foundry/keystores/sepolia-deployer
> docker exec hucha-alice cast wallet list
sepolia-deployer (Local)
> docker exec -it hucha-alice cast wallet address --account sepolia-deployer
Enter keystore password:
0xAf27E69E6de9A30521Fd78873Cd32Fe2e0d4BF63

```

https://sepolia-faucet.pk910.de/#/mine/63fe12c0-2329-488b-8760-71a947b5ec4e

```bash
> docker exec hucha-alice cast balance 0xAf27E69E6de9A30521Fd78873Cd32Fe2e0d4BF63 --ether
0.455000000000000000

```
