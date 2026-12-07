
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
> docker exec -it hucha-alice cast wallet new /home/foundry/.foundry/keystores sepolia-deployer
Enter secret: 
Created new encrypted keystore file: /home/foundry/.foundry/keystores/sepolia-deployer
> docker exec hucha-alice cast wallet list
sepolia-deployer (Local)
> docker exec -it hucha-alice cast wallet address --account sepolia-deployer
Enter keystore password:
0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421

```

https://sepolia-faucet.pk910.de/#/claim/5564eea0-ca1e-45c4-a4f0-368cbb83ff31

```bash
> docker exec hucha-alice cast balance 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421 --ether
0.352500000000000000

```

```bash
> docker compose exec foundry forge build --force
[⠊] Compiling...
[⠒] Compiling 23 files with Solc 0.8.28
[⠆] Solc 0.8.28 finished in 1.08s
Compiler run successful!

```

```bash
> docker exec hucha-alice forge test -vvv
No files changed, compilation skipped

Ran 7 tests for test/Nivel1.t.sol:Nivel1Test
[PASS] test_calculaFechaLimite() (gas: 8100)
[PASS] test_elOwnerEsQuienDespliega() (gas: 10193)
[PASS] test_elOwnerPuedeCambiarElObjetivo() (gas: 19501)
[PASS] test_guardaNombreYObjetivo() (gas: 16177)
[PASS] test_noSePuedeCambiarElObjetivoACero() (gas: 13649)
[PASS] test_noSePuedeCrearConObjetivoCero() (gas: 38808)
[PASS] test_otroNoPuedeCambiarElObjetivo() (gas: 17006)
Suite result: ok. 7 passed; 0 failed; 0 skipped; finished in 1.61ms (599.13µs CPU time)

Ran 8 tests for test/Nivel2.t.sol:Nivel2Test
[PASS] test_alPrincipioNoHayNada() (gas: 15675)
[PASS] test_aportarEmiteElEvento() (gas: 112973)
[PASS] test_aportarGuardaLaAportacion() (gas: 118148)
[PASS] test_elContratoNoAceptaEtherSinLlamarAAportar() (gas: 18421)
[PASS] test_noSePuedeAportarCero() (gas: 11019)
[PASS] test_objetivoAlcanzado() (gas: 171083)
[PASS] test_variasAportacionesDelMismoDonanteSeSuman() (gas: 125520)
[PASS] test_variosDonantes() (gas: 177956)
Suite result: ok. 8 passed; 0 failed; 0 skipped; finished in 2.13ms (996.15µs CPU time)

Ran 12 tests for test/Nivel3.t.sol:Nivel3Test
[PASS] test_bonus_reembolsarResisteLaReentrada() (gas: 399247)
[PASS] test_elOwnerRetiraCuandoSeAlcanzaElObjetivo() (gas: 157672)
[PASS] test_noHayReembolsoAntesDelPlazo() (gas: 112242)
[PASS] test_noHayReembolsoSiSeAlcanzoElObjetivo() (gas: 117410)
[PASS] test_noSePuedeAportarPasadoElPlazo() (gas: 22860)
[PASS] test_noSePuedeReembolsarDosVeces() (gas: 98601)
[PASS] test_noSePuedeRetirarDosVeces() (gas: 151204)
[PASS] test_noSePuedeRetirarSinAlcanzarElObjetivo() (gas: 120633)
[PASS] test_quienNoAportoNoPuedeReembolsar() (gas: 121675)
[PASS] test_reembolsoSiLaHuchaFracasa() (gas: 171756)
[PASS] test_soloElOwnerPuedeRetirar() (gas: 114417)
[PASS] test_tiempoRestante() (gas: 17109)
Suite result: ok. 12 passed; 0 failed; 0 skipped; finished in 2.34ms (1.73ms CPU time)

Ran 3 test suites in 22.14ms (6.08ms CPU time): 27 tests passed, 0 failed, 0 skipped (27 total tests)

```

```bash
> docker exec hucha-alice grep -n -A6 "constructor" src/Hucha.sol
78:    constructor(string memory _nombre, uint256 _objetivo, uint256 _duracion) {
79-        // Rechaza desplegar la hucha si el objetivo inicial es 0.
80-        if (_objetivo == 0) revert ObjetivoInvalido();
81-
82-        // Guarda el desplegador como propietario y calcula el timestamp limite.
83-        owner = msg.sender;
84-        nombre = _nombre;
--
107:    //   actual a la funcion; en el constructor es quien despliega el contrato y en llamadas
108-    //   posteriores es la cuenta o contrato que invoca la funcion.
109-    // - Diferencia entre `wei` y `ether`: `wei` es la unidad minima indivisible de ETH
110-    //   (1 ether = 10^18 wei); en Solidity se trabaja en wei para operar con enteros exactos
111-    //   sin problemas de decimales.
112-    // - Que pasa con el gas cuando una transaccion revierte: los cambios de estado se deshacen
113-    //   por completo, pero el gas consumido hasta el punto del `revert` no se devuelve (se paga

```

```bash
> docker exec -it hucha-alice forge create \
  --account sepolia-deployer \
  --broadcast \
  src/Hucha.sol:Hucha \
  --constructor-args "Viaje" 50000000000000000 2592000
[⠊] Compiling...
No files changed, compilation skipped
Enter keystore password:
Deployer: 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421
Deployed to: 0x567F6a8045C49C15Dca5325AC758bCe3d1A8C32C
Transaction hash: 0x38ad87795aac0f5364321923b879c6344450331eba650ed6fcb85cca8f4c34f8

```

```bash
> docker exec hucha-alice cast balance 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421 --ether
0.352496836640907600

```

```bash
> CONTRACT=0x567F6a8045C49C15Dca5325AC758bCe3d1A8C32C
docker exec hucha-alice cast call $CONTRACT "nombre()(string)"
docker exec hucha-alice cast call $CONTRACT "objetivo()(uint256)"
docker exec hucha-alice cast call $CONTRACT "totalRecaudado()(uint256)"
docker exec hucha-alice cast call $CONTRACT "saldo()(uint256)"
docker exec hucha-alice cast call $CONTRACT "objetivoAlcanzado()(bool)"
docker exec hucha-alice cast call $CONTRACT "retirado()(bool)"
docker exec hucha-alice cast call $CONTRACT "owner()"
"Viaje"
50000000000000000 [5e16]
0
0
false
false
0x0000000000000000000000009a18c1f1ab8ef1d8cadaff66f990c7b98b453421

```

```bash
> docker exec hucha-alice cast call $CONTRACT "retirar()" --from 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421
Error: server returned an error response: error code 3: execution reverted, data: "0x79b9a607"
> docker exec hucha-alice cast decode-error 0x79b9a607
ObjetivoNoAlcanzado()
```

```bash
> docker exec hucha-alice cast call "$CONTRACT" "totalRecaudado()"
0x0000000000000000000000000000000000000000000000000000000000000000

```

```bash
> docker exec -it hucha-alice cast send $CONTRACT "aportar()" \
  --value 0.01ether \
  --account sepolia-deployer
Enter keystore password:

blockHash            0x3cb6e10634c211cd832bf1c062fe92acb439e7f370a6007d340e0dd5fb9e7a74
blockNumber          12290239
contractAddress      
cumulativeGasUsed    90839513
effectiveGasPrice    5035349
from                 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421
gasUsed              466377
logs                 [{"address":"0xfffffffffffffffffffffffffffffffffffffffe","topics":["0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f5
5a4df523b3ef","0x0000000000000000000000009a18c1f1ab8ef1d8cadaff66f990c7b98b453421","0x000000000000000000000000567f6a8045c49c15dca5325ac758bce3d
1a8c32c"],"data":"0x000000000000000000000000000000000000000000000000002386f26fc10000","blockHash":"0x3cb6e10634c211cd832bf1c062fe92acb439e7f370
a6007d340e0dd5fb9e7a74","blockNumber":"0xbb88bf","blockTimestamp":"0x6b16f468","transactionHash":"0xa2432cd20c01f5af7c7a26a0dd5522be9c53064c918
ce038ad0a57968738de33","transactionIndex":"0x66","logIndex":"0x94","removed":false},{"address":"0x567f6a8045c49c15dca5325ac758bce3d1a8c32c","to
pics":["0x604260410b75b1e54e36497fb4a89332143066817bce767ef50db8f412e19162","0x0000000000000000000000009a18c1f1ab8ef1d8cadaff66f990c7b98b453421
"],"data":"0x000000000000000000000000000000000000000000000000002386f26fc10000","blockHash":"0x3cb6e10634c211cd832bf1c062fe92acb439e7f370a6007d3
40e0dd5fb9e7a74","blockNumber":"0xbb88bf","blockTimestamp":"0x6b16f468","transactionHash":"0xa2432cd20c01f5af7c7a26a0dd5522be9c53064c918ce038ad
0a57968738de33","transactionIndex":"0x66","logIndex":"0x95","removed":false}]
logsBloom            0x000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000080000000000000000000
00000000000000000000000000000008000000000000000000000000000000000000000000000010004000002000000100000000000001000000000000000010000000000000000
00000000000000000000000000000000008000000000000000000000000000000000000000000000000000000000000000000000000000000000000000020000200000000000800
0000000400000000000000008000000000000000400000000000000000000000000000080000000000000000000000000400000000
root                 
status               1 (success)
transactionHash      0xa2432cd20c01f5af7c7a26a0dd5522be9c53064c918ce038ad0a57968738de33
transactionIndex     102
type                 2
blobGasPrice         
blobGasUsed          
to                   0x567F6a8045C49C15Dca5325AC758bCe3d1A8C32C

```

```bash
> CONTRACT=0x567F6a8045C49C15Dca5325AC758bCe3d1A8C32C
docker exec hucha-alice cast call $CONTRACT "nombre()(string)"
docker exec hucha-alice cast call $CONTRACT "objetivo()(uint256)"
docker exec hucha-alice cast call $CONTRACT "totalRecaudado()(uint256)"
docker exec hucha-alice cast call $CONTRACT "saldo()(uint256)"
docker exec hucha-alice cast call $CONTRACT "objetivoAlcanzado()(bool)"
docker exec hucha-alice cast call $CONTRACT "retirado()(bool)"
docker exec hucha-alice cast call $CONTRACT "owner()"
"Viaje"
50000000000000000 [5e16]
10000000000000000 [1e16]
10000000000000000 [1e16]
false
false
0x0000000000000000000000009a18c1f1ab8ef1d8cadaff66f990c7b98b453421

```

```bash
> docker exec hucha-alice cast call $CONTRACT "retirar()" --from 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421
Error: server returned an error response: error code 3: execution reverted, data: "0x79b9a607"

```

```bash
> docker exec -it hucha-alice cast send $CONTRACT "aportar()" \
  --value 0.05ether \
  --account sepolia-deployer
Enter keystore password:

blockHash            0x5d45286a2743441b57d6622e1d7d9361e20a757fb2aa3cec02ae5f4946fcfd22
blockNumber          12290262
contractAddress      
cumulativeGasUsed    63326479
effectiveGasPrice    23016
from                 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421
gasUsed              50122
logs                 [{"address":"0xfffffffffffffffffffffffffffffffffffffffe","topics":["0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f5
5a4df523b3ef","0x0000000000000000000000009a18c1f1ab8ef1d8cadaff66f990c7b98b453421","0x000000000000000000000000567f6a8045c49c15dca5325ac758bce3d
1a8c32c"],"data":"0x00000000000000000000000000000000000000000000000000b1a2bc2ec50000","blockHash":"0x5d45286a2743441b57d6622e1d7d9361e20a757fb2
aa3cec02ae5f4946fcfd22","blockNumber":"0xbb88d6","blockTimestamp":"0x6b16f588","transactionHash":"0xc6853dcfadfe0d082cf4d2cda1ab356a94f8ac8127c
c122c822c203ec9dfe8b3","transactionIndex":"0x4f","logIndex":"0x79","removed":false},{"address":"0x567f6a8045c49c15dca5325ac758bce3d1a8c32c","to
pics":["0x604260410b75b1e54e36497fb4a89332143066817bce767ef50db8f412e19162","0x0000000000000000000000009a18c1f1ab8ef1d8cadaff66f990c7b98b453421
"],"data":"0x00000000000000000000000000000000000000000000000000b1a2bc2ec50000","blockHash":"0x5d45286a2743441b57d6622e1d7d9361e20a757fb2aa3cec0
2ae5f4946fcfd22","blockNumber":"0xbb88d6","blockTimestamp":"0x6b16f588","transactionHash":"0xc6853dcfadfe0d082cf4d2cda1ab356a94f8ac8127cc122c82
2c203ec9dfe8b3","transactionIndex":"0x4f","logIndex":"0x7a","removed":false}]
logsBloom            0x000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000080000000000000000000
00000000000000000000000000000008000000000000000000000000000000000000000000000010004000002000000100000000000001000000000000000010000000000000000
00000000000000000000000000000000008000000000000000000000000000000000000000000000000000000000000000000000000000000000000000020000200000000000800
0000000400000000000000008000000000000000400000000000000000000000000000080000000000000000000000000400000000
root                 
status               1 (success)
transactionHash      0xc6853dcfadfe0d082cf4d2cda1ab356a94f8ac8127cc122c822c203ec9dfe8b3
transactionIndex     79
type                 2
blobGasPrice         
blobGasUsed          
to                   0x567F6a8045C49C15Dca5325AC758bCe3d1A8C32C

```

```bash
> docker exec hucha-alice cast balance 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421 --ether
0.292494487116339075

```

```bash
> docker exec -it hucha-alice cast send $CONTRACT "retirar()" \
  --account sepolia-deployer
Enter keystore password:

blockHash            0x18c574f628e7e75fbe7ee109fb231a9ec016fc376bd20962ef6c181287056e01
blockNumber          12290290
contractAddress      
cumulativeGasUsed    61691282
effectiveGasPrice    25879
from                 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421
gasUsed              143279
logs                 [{"address":"0x567f6a8045c49c15dca5325ac758bce3d1a8c32c","topics":["0x0f03616d91da279c94798e7c7e176bf320a7e4722e68b134c8f8
3dbc0bf43a4b","0x0000000000000000000000009a18c1f1ab8ef1d8cadaff66f990c7b98b453421"],"data":"0x0000000000000000000000000000000000000000000000000
0d529ae9e860000","blockHash":"0x18c574f628e7e75fbe7ee109fb231a9ec016fc376bd20962ef6c181287056e01","blockNumber":"0xbb88f2","blockTimestamp":"0x
6b16f6d8","transactionHash":"0xd957f00fc6aaffd3cec00df616f75cb6ec74d63397cc06443701049fa8567e70","transactionIndex":"0x46","logIndex":"0x7b","r
emoved":false},{"address":"0xfffffffffffffffffffffffffffffffffffffffe","topics":["0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f55a4df52
3b3ef","0x000000000000000000000000567f6a8045c49c15dca5325ac758bce3d1a8c32c","0x0000000000000000000000009a18c1f1ab8ef1d8cadaff66f990c7b98b453421
"],"data":"0x00000000000000000000000000000000000000000000000000d529ae9e860000","blockHash":"0x18c574f628e7e75fbe7ee109fb231a9ec016fc376bd20962e
f6c181287056e01","blockNumber":"0xbb88f2","blockTimestamp":"0x6b16f6d8","transactionHash":"0xd957f00fc6aaffd3cec00df616f75cb6ec74d63397cc064437
01049fa8567e70","transactionIndex":"0x46","logIndex":"0x7c","removed":false}]
logsBloom            0x000001000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000
00000000000000000000000000000008000000000000000000000000000000000000008000000010000000002000000100000000000001000000000000000010000000000000000
00000000000000000000000000000000008000000000000000000000000000000000000000000400000000000000000000000000000000000000000000000000200000000000800
0000000400000000000000008000000000000000400000000000000000000000000000080000000000000000000000000400000000
root                 
status               1 (success)
transactionHash      0xd957f00fc6aaffd3cec00df616f75cb6ec74d63397cc06443701049fa8567e70
transactionIndex     70
type                 2
blobGasPrice         
blobGasUsed          
to                   0x567F6a8045C49C15Dca5325AC758bCe3d1A8C32C

```

```bash
> docker exec hucha-alice cast balance 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421 --ether
0.352494483408421834

```

```bash
> docker exec hucha-alice cast call $CONTRACT "nombre()(string)"
docker exec hucha-alice cast call $CONTRACT "objetivo()(uint256)"
docker exec hucha-alice cast call $CONTRACT "totalRecaudado()(uint256)"
docker exec hucha-alice cast call $CONTRACT "saldo()(uint256)"
docker exec hucha-alice cast call $CONTRACT "objetivoAlcanzado()(bool)"
docker exec hucha-alice cast call $CONTRACT "retirado()(bool)"
docker exec hucha-alice cast call $CONTRACT "owner()"

"Viaje"
50000000000000000 [5e16]
60000000000000000 [6e16]
0
true
true
0x0000000000000000000000009a18c1f1ab8ef1d8cadaff66f990c7b98b453421

```
