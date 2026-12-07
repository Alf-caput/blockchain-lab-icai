// ============================================================
// Memoria de la práctica: Bitcoin (minado) + Ethereum (Hucha)
// Compilar con: typst compile memoria.typ
// Ficheros necesarios junto a este: carpeta img/ y Hucha.sol
// ============================================================

#let autor = {
  let linea = read(".env").split("\n").find(l => l.trim().starts-with("AUTOR="))
  if linea != none {
    linea.slice("AUTOR=".len()).trim().replace("\"", "").replace("'", "")
  } else {
    "name"
  }
}
#let asignatura = "Blockchain: Bitcoin y Ethereum"
#let fecha = "7 de diciembre de 2026"

#set document(title: "Memoria de la práctica: minado en Bitcoin y smart contract en Sepolia", author: autor)
#set page(paper: "a4", margin: (x: 2.5cm, y: 2.5cm), numbering: "1", footer: context [
  #set text(size: 9pt, fill: luma(110))
  #asignatura #h(1fr) #counter(page).display("1")
])
#set text(font: "New Computer Modern", size: 11pt, lang: "es")
#set par(justify: true, leading: 0.7em)
#show raw: set text(font: "DejaVu Sans Mono", size: 8pt)
#show raw.where(block: true): it => block(
  width: 100%,
  fill: luma(245),
  stroke: 0.5pt + luma(210),
  inset: 8pt,
  radius: 3pt,
  breakable: true,
  it,
)
#show figure.caption: set text(size: 9.5pt)
#show link: set text(fill: rgb("#1a5fb4"))

// --- Numeración: "Parte 1." para nivel 1, "1.1" para nivel 2 ---
#set heading(numbering: (..n) => {
  let v = n.pos()
  if v.len() == 1 { "Parte " + str(v.at(0)) + "." } else { v.map(str).join(".") }
})
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  v(0.5cm)
  block(width: 100%, stroke: (bottom: 1pt + luma(150)), inset: (bottom: 6pt), text(20pt, weight: "bold", it))
  v(0.4cm)
}
#show heading.where(level: 2): set text(14pt)
#show heading.where(level: 2): set block(above: 1.4em, below: 0.8em)
#show heading.where(level: 3): set text(11.5pt)

// ----------------------------- PORTADA -----------------------------
#page(numbering: none, footer: none)[
  #v(4cm)
  #align(center)[
    #text(13pt, fill: luma(100))[#asignatura]
    #v(0.6cm)
    #text(26pt, weight: "bold")[Memoria de la práctica]
    #v(0.3cm)
    #text(16pt)[Minado en la red Bitcoin \ y smart contract en Ethereum Sepolia]
    #v(2cm)
    #line(length: 6cm, stroke: 0.8pt + luma(150))
    #v(1cm)
    #text(13pt)[#autor] \
    #text(11pt, fill: luma(100))[#fecha]
  ]
]

// ----------------------------- ÍNDICE -----------------------------
#page(numbering: none)[
  #outline(title: [Índice], depth: 2, indent: auto)
  #v(0.8cm)
  #outline(title: [Índice de figuras], target: figure.where(kind: image))
]
#counter(page).update(1)

// ============================ PARTE 1 ============================
= Minado en la red Bitcoin

== Objetivo y enfoque
El objetivo de esta parte es entender cómo funciona el mecanismo de minado de la red pública más importante: crear un monedero de Bitcoin, conectarse a una _pool_ mediante el protocolo Stratum y minar con la CPU usando `cpuminer`.

El enunciado propone trabajar con Windows (o macOS ARM) y la interfaz gráfica de Electrum. En este caso se ha trabajado sobre Linux y con *Docker Compose*, de modo que cada herramienta (Electrum y cpuminer-multi) corre como un servicio aislado y reproducible. Esto implica que, en lugar de capturas de las ventanas de Electrum, la evidencia son las salidas de la línea de comandos (recogidas en el @anexo-electrum y el @anexo-miner) y el código QR de la dirección.

== Descarga y verificación de Electrum 4.8.4
Antes de ejecutar un gestor de monederos conviene comprobar que el software no ha sido manipulado. Se descargó el código fuente `Electrum-4.8.4.tar.gz` y su firma `.asc` desde `download.electrum.org`, y la clave pública de Thomas Voegtlin desde el repositorio oficial del proyecto. Después:

+ Se importó la clave en un almacén GPG local y se consultó su _fingerprint_: `6694 D8DE 7BE8 EE56 31BE D950 2BD5 824B 7F94 70E6`.
+ Se verificó la firma con `gpg --verify`. El fichero `.asc` contenía varias firmas; solo se comprobó la clave de Thomas Voegtlin, que resultó *Good signature*. Las demás aparecen como _No public key_ porque no se importaron sus claves, lo que no invalida la verificada.
+ Se calculó el SHA-256 del tarball (`b3cbeefe…c20b0367`) para identificar el fichero exacto utilizado.

GPG advierte de que la clave no está certificada por una cadena de confianza propia. Por eso es importante contrastar el fingerprint por un canal independiente. La conclusión es que la firma es criptográficamente válida para el archivo descargado. Los comandos y salidas completos están en el @anexo-verificacion.

== Electrum como servicio Docker
La imagen se construye sobre Ubuntu 24.04, instala Python y `libsecp256k1` y descomprime el tarball verificado en `/opt/electrum`. Un pequeño script `/usr/local/bin/electrum` actúa de lanzador. El ciclo de uso es:

+ `docker compose build electrum-wallet` construye la imagen.
+ `docker compose up -d electrum-wallet` arranca el _daemon_.
+ Los comandos se ejecutan con `docker exec electrum-wallet electrum <comando>`.
+ `docker compose down` detiene y elimina el contenedor y la red.

Con `electrum getinfo` se comprobó que el daemon estaba conectado a la red principal (`mainnet`), sincronizado en la altura de bloque 979084 y con el servidor `ecdsa.net`. Además devuelve estimaciones de comisión para distintos objetivos de confirmación.

== Tipos de semilla en Bitcoin
En el contexto de Electrum se distinguen principalmente:

- *Semilla Electrum.* Es el formato propio de Electrum. Lleva un número de versión codificado en un prefijo del hash de la frase, lo que permite saber qué tipo de monedero se debe reconstruir. Existen variantes _standard_ (direcciones legacy P2PKH), _segwit_ (direcciones nativas `bc1…`, con comisiones más bajas; es la opción por defecto) y _2FA_ (monedero multifirma 2 de 3 con un servicio de verificación en dos pasos).
- *Semilla BIP39.* Es el estándar más extendido, compatible con la mayoría de monederos y dispositivos hardware. Su ventaja es la interoperabilidad. Como no codifica el tipo de monedero, al restaurarla hay que indicar la ruta de derivación (_derivation path_).
- *Frase de paso opcional (_seed extension_).* En ambos casos se puede añadir una palabra extra que modifica las claves derivadas, de modo que la frase de 12 palabras por sí sola no basta para acceder a los fondos.

El monedero creado en esta práctica usa el tipo por defecto de Electrum (_segwit_), lo que explica que las direcciones empiecen por `bc1q…` y que las claves privadas se exporten con el prefijo `p2wpkh:`.

== Creación del monedero y dirección de recepción
Con `electrum create` se generó un monedero estándar con una semilla nueva de 12 palabras, guardado en `/workspace/.electrum/wallets/default_wallet`. La semilla es lo único que permite recuperar los fondos, por lo que se debe guardar fuera de línea y *no se reproduce en este documento*. También se comprobó el ciclo `load_wallet`, `list_wallets` y `close_wallet`.

La dirección de recepción se obtuvo con `electrum getunusedaddress` y se convirtió en QR con `qrencode`:

#align(center)[
  #figure(
    image("img/qr-direccion.png", width: 4cm, scaling: "pixelated"),
    caption: [Código QR de la dirección de recepción. \ `bc1qehr65xdazegdzl9tcfl0y3pzch03w8fqdaxf4g`],
  )
]

== Exportación de claves privadas
El equivalente a la opción _Cartera → Llave privada → Exportar_ de la interfaz gráfica es `electrum getprivatekeys`, que admite una dirección concreta o todas las del monedero (30 en este caso) encadenando `listaddresses`. Electrum advierte de que exponer una sola clave privada puede comprometer todo el monedero. Por ese motivo las claves *no se incluyen* en esta memoria. Se deja constancia de que cada clave sale con el formato `p2wpkh:<clave en WIF>`.

== Elección de la pool y minado con cpuminer-multi
Una _pool_ evita tener que ejecutar un nodo completo: el nodo es de la pool y el minero solo se conecta a él por Stratum, enviando _shares_ que demuestran el trabajo realizado. Se eligió *`stratum.sololuck.io:3335`*, una pool de tipo _solo_ que no requiere registro: el nombre de usuario es la propia dirección de pago.

`cpuminer-multi` 1.3.7 se compiló dentro de otra imagen Docker (`autogen.sh`, `configure --with-crypto --with-curl` y `make`) y se lanzó como servicio con estos parámetros:

- `-a sha256d`: algoritmo de doble SHA-256 de Bitcoin.
- `-o stratum+tcp://stratum.sololuck.io:3335`: servidor Stratum de la pool.
- `-u bc1qehr…f4g`: usuario, que aquí es la dirección de cobro.
- `-p x`: contraseña ficticia aceptada por la pool.

La salida (@anexo-miner) muestra el comportamiento esperado:

- Se iniciaron *4 hilos* de minado, con unos 5,6 a 6,0 MH/s cada uno. El total declarado en el momento del share fue de unos *23,4 MH/s*.
- La pool fijó primero una dificultad de 4000 y poco después la ajustó a 1 (dificultad variable según el rendimiento del minero).
- El minero trabajaba sobre el bloque 979088, con dificultad de red de aproximadamente $1,45 times 10^14$.
- Se aceptó *1 share de 1* (`accepted: 1/1`). Esto prueba que la conexión y el trabajo son válidos, *pero no significa que se haya minado un bloque de Bitcoin*.
- Tras unos tres minutos y medio se detuvo con Ctrl+C (`SIGINT received`).

=== ¿Por qué no se ha obtenido ningún bitcoin?
Con esa dificultad, el _hashrate_ de la red es del orden de $d dot 2^32 / 600 approx 1 times 10^21$ H/s. Con 23,4 MH/s la probabilidad de encontrar un bloque es de aproximadamente $2 times 10^(-14)$ por bloque. Como la pool es de tipo solo, solo se cobra si se encuentra un bloque completo, por lo que la práctica sirve para entender el mecanismo, no para obtener beneficio. Minar con CPU en Bitcoin es hoy totalmente inviable frente a los ASIC.

// ============================ PARTE 2 ============================
= Smart contract «Hucha» en Ethereum Sepolia

== Objetivo
La segunda parte consiste en completar, probar y desplegar en la testnet *Sepolia* un contrato en Solidity que funciona como una hucha colectiva: varias personas aportan ether para un objetivo común; si se alcanza, el _owner_ retira el dinero, y si no se alcanza en plazo, cada donante recupera lo suyo. El código debe superar todos los tests unitarios.

== Entorno de trabajo
Se utilizó la suite *Foundry* ejecutada en un contenedor (`hucha-alice`) levantado con `docker compose up -d`. La red utilizada fue Sepolia, a la que ha sido posible conectarse a través del nodo publicnode, que foundry nos permite definir en una variable de entorno: ETH_RPC_URL=https://ethereum-sepolia-rpc.publicnode.com

Con `cast chain-id` se confirmó que la red de destino era Sepolia (chain id `11155111`).

== Cuenta de despliegue
En lugar de manejar una clave privada en claro, con foundry se creó un _keystore_ cifrado con contraseña mediante `cast wallet new`, de nombre `sepolia-deployer`. Su dirección es:

#align(center)[`0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421`]

Esta cuenta sirve para firmar tanto el despliegue como las interacciones posteriores, ya que `cast` y `forge` piden la contraseña del keystore cada vez que firman.

== Obtención de fondos
Los fondos se consiguieron en el _faucet_ de minería *PoW Faucet* de pk910 (`sepolia-faucet.pk910.de`). Su funcionamiento enlaza con la primera parte: en lugar de regalar ether, el usuario «mina» en el navegador durante una sesión y recibe una recompensa proporcional al trabajo aportado. Se introdujo la dirección de la cuenta de despliegue, se superó la verificación y se inició la sesión de minado:

#figure(
  image("img/faucet-inicio.png", width: 85%),
  caption: [Inicio de sesión en el faucet con la dirección de la cuenta `sepolia-deployer`.],
)

#figure(
  image("img/faucet-minando.png", width: 85%),
  caption: [Sesión de minado en curso: 4 _workers_, unos 27 H/s y una recompensa acumulada de 0,05 SepETH.],
)

#figure(
  image("img/faucet-recompensa.png", width: 85%),
  caption: [Reclamación confirmada en el bloque 12289966: 0,05 SepETH enviados a la cuenta.],
)

Tras un par de reclamaciones, `cast balance` mostró un saldo de *0,3525 SepETH*, suficiente para el despliegue y las pruebas.



== El contrato
El código completo (`Hucha.sol`) está en el @anexo-contrato. Se organiza en niveles:

- *Nivel 1: estado y propietario.* El constructor recibe nombre, objetivo (en wei) y duración (en segundos), rechaza un objetivo nulo y calcula `fechaLimite = block.timestamp + _duracion`. El modificador `onlyOwner` protege `cambiarObjetivo`.
- *Nivel 2: recibir dinero.* `aportar()` es `payable`, rechaza importes nulos y aportaciones fuera de plazo, registra al donante la primera vez que aporta, actualiza `aportaciones` y `totalRecaudado` y emite el evento `Aportacion`.
- *Nivel 3: sacar el dinero con reglas.* `retirar()` solo la puede ejecutar el owner, solo una vez y solo si se alcanzó el objetivo. `reembolsar()` solo funciona si el plazo venció y el objetivo no se alcanzó.
- *Nivel 4: función personalizada.* `transferirOwner(address)` permite ceder la propiedad de la hucha y rechaza la dirección cero.

Decisiones de diseño que conviene destacar:

- *Custom errors en lugar de `require` con texto.* Un error personalizado se codifica como un selector de 4 bytes, lo que ahorra gas en despliegue y en reverts. Más abajo se ve cómo se decodifica uno de ellos.
- *Patrón Checks-Effects-Interactions (CEI).* Tanto en `retirar()` como en `reembolsar()` primero se validan las condiciones, después se actualiza el estado (`retirado = true`, `aportaciones[msg.sender] = 0`, `totalRecaudado -= cantidad`) y solo al final se envía el ether con `call`. Así se evita la reentrancia: sin ese orden, un contrato donante malicioso podría volver a llamar a `reembolsar()` mientras su saldo sigue registrado y vaciar fondos de otros. El test `test_bonus_reembolsarResisteLaReentrada` lo comprueba.
- *`mapping` más `array`.* El `mapping` da acceso directo a lo aportado por cada cuenta, pero no se puede recorrer; el array `donantes` guarda las cuentas únicas para conocer su número.
- *`totalRecaudado` frente a `saldo()`.* El primero es contabilidad interna (baja al reembolsar); el segundo es el balance real del contrato (`address(this).balance`).

A continuación se responden las preguntas planteadas en los tres primeros niveles del contrato:

- *Nivel 1:*
  - *¿Qué es `msg.sender`?* Es la dirección (`address`) que ha iniciado o enviado la llamada actual a la función; en el constructor es quien despliega el contrato y en llamadas posteriores es la cuenta o contrato que invoca la función.
  - *Diferencia entre `wei` y `ether`:* `wei` es la unidad mínima indivisible de ETH ($1 "ether" = 10^18 "wei"$); en Solidity se trabaja en wei para operar con enteros exactos sin problemas de decimales.
  - *¿Qué pasa con el gas cuando una transacción revierte?* Los cambios de estado se deshacen por completo, pero el gas consumido hasta el punto del `revert` no se devuelve (se paga por el cómputo ejecutado y solo se reembolsa el gas sobrante no gastado).
  - *¿Por qué utilizamos custom errors en vez de `require` con strings y qué ventaja tienen?* Los custom errors se codifican como un selector de 4 bytes en lugar de almacenar y copiar cadenas de texto, ahorrando gas en despliegue y en reverts y permitiendo parámetros tipados.
- *Nivel 2:*
  - *¿Por qué `donantes` es un array y `aportaciones` un mapping?* El mapping permite leer y actualizar la cantidad de cada dirección en $O(1)$, pero no se puede iterar ni conocer su tamaño; el array `donantes` guarda la lista de cuentas únicas para obtener su número (`donantes.length`) o recorrerlas.
  - *¿Para qué sirven los eventos si no cambian el estado?* Escriben registros en los logs de la transacción con menor coste de gas que el storage, permitiendo que aplicaciones externas, indexadores, scripts o tests escuchen y consulten el historial de actividad.
  - *Diferencia entre `totalRecaudado` y `saldo()`:* `totalRecaudado` es una variable de estado contable con las aportaciones vigentes (y se resta al reembolsar), mientras que `saldo()` consulta `address(this).balance`, es decir, el ether real que guarda el contrato.
- *Nivel 3:*
  - *¿De dónde sale `block.timestamp` y quién lo decide?* Es el timestamp Unix (en segundos) del bloque actual en la EVM; lo fija el validador/productor del bloque dentro de los márgenes válidos del protocolo (debe ser mayor o igual que el del bloque padre y no desviarse demasiado del reloj real de la red).
  - *¿Por qué `retirar()` necesita la marca `retirado` si el saldo ya se queda a 0?* Deja un estado explícito e inequívoco de que el retiro ya se ejecutó (evitando ambigüedades si entrara más ether por cualquier motivo o se consultara el estado del contrato) y refuerza el control de un solo uso en la fase de Checks/Effects.
  - *¿Qué es el patrón CEI y qué ataque evita?* Checks-Effects-Interactions ordena validar condiciones primero, actualizar variables de estado después y realizar llamadas externas al final; evita ataques de reentrancia (reentrancy), donde un contrato externo llamado al enviar ether reentra en la función antes de que el estado se haya actualizado.
  - *¿Qué pasaría si en `reembolsar()` no lo siguieras?* Si se enviara ether antes de poner `aportaciones[msg.sender] = 0` y restar de `totalRecaudado`, un contrato donante malicioso podría reentrar en `reembolsar()` viendo aún su saldo pendiente y vaciar fondos de otros donantes.

== Compilación y tests
`forge build --force` compiló el contrato con Solc 0.8.28 sin errores, y `forge test -vvv` ejecutó las tres baterías de pruebas, con *27 tests superados y 0 fallos*:

#align(center)[
  #table(
    columns: (auto, auto, 1fr),
    align: (left, center, left),
    stroke: 0.5pt + luma(180),
    inset: 6pt,
    table.header([*Batería*], [*Tests*], [*Qué comprueba*]),
    [`Nivel1.t.sol`], [7], [Estado inicial, owner, fecha límite y cambio de objetivo con permisos.],
    [`Nivel2.t.sol`], [8], [Aportaciones, suma por donante, eventos y rechazo de ether sin llamar a `aportar()`.],
    [`Nivel3.t.sol`], [12], [Retirada, reembolsos, plazos, doble retirada/reembolso y resistencia a reentrada.],
    table.hline(),
    [*Total*], [*27*], [],
  )
]

== Despliegue en Sepolia
El contrato se desplegó con `forge create`, firmando con el keystore:

#align(center)[
  #table(
    columns: (auto, 1fr),
    align: (left, left),
    stroke: 0.5pt + luma(180),
    inset: 6pt,
    [*Nombre*], [«Viaje»],
    [*Objetivo*], [0,05 ETH (`50000000000000000` wei)],
    [*Duración*], [30 días (`2592000` s)],
    [*Dirección del contrato*], [`0x567F6a8045C49C15Dca5325AC758bCe3d1A8C32C`],
    [*Transacción de despliegue*],
    [#text(size: 6.3pt, raw("0x38ad87795aac0f5364321923b879c6344450331eba650ed6fcb85cca8f4c34f8"))],

    [*Desplegador / owner*], [`0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421`],
    [*Coste del despliegue*], [aprox. 0,0000032 ETH (saldo de 0,352500 a 0,352497)],
  )
]

Tras el despliegue se consultaron los getters con `cast call` y se comprobó el estado inicial: nombre «Viaje», objetivo `5e16`, `totalRecaudado` y `saldo` a 0, `objetivoAlcanzado` y `retirado` en `false`, y el owner igual a la cuenta de despliegue.

== Pruebas sobre la red real
Se ejecutaron algunos escenarios posibles en el ciclo de vida de la hucha:

+ *Retirada prematura.* Una simulación con `cast call retirar()` revirtió con el dato `0x79b9a607`. `cast decode-error` lo tradujo a `ObjetivoNoAlcanzado()`, que es el comportamiento esperado.
+ *Primera aportación de 0,01 ETH.* Transacción exitosa. El estado pasó a `totalRecaudado = 1e16`, `saldo = 1e16` y `objetivoAlcanzado = false`. Un nuevo intento de retirada volvió a fallar.
+ *Segunda aportación de 0,05 ETH.* Con 0,06 ETH recaudados se superó el objetivo de 0,05.
+ *Retirada.* Esta vez `retirar()` se ejecutó con éxito: el owner recuperó los 0,06 ETH (su saldo volvió a 0,3525 SepETH, menos las comisiones). El estado final fue `retirado = true`, `saldo = 0`, `objetivoAlcanzado = true`. El `totalRecaudado` permanece en 0,06 ETH porque, por diseño, solo se descuenta en los reembolsos.

#align(center)[
  #table(
    columns: (auto, auto, auto, auto, auto),
    align: (left, center, right, right, right),
    stroke: 0.5pt + luma(180),
    inset: 6pt,
    table.header([*Operación*], [*Bloque*], [*Valor*], [*Gas usado*], [*Hash (inicio)*]),
    [`aportar()`], [12290239], [0,01 ETH], [466 377], [`0xa2432cd2…`],
    [`aportar()`], [12290262], [0,05 ETH], [50 122], [`0xc6853dcf…`],
    [`retirar()`], [12290290], [0 ETH], [143 279], [`0xd957f00f…`],
  )
]

La primera aportación consume bastante más gas porque inicializa por primera vez varias posiciones de almacenamiento (el mapping, el array de donantes y el total). La segunda reutiliza esas posiciones y es mucho más barata. Los hashes completos están en el @anexo-foundry.

El explorador de bloques confirma las tres transacciones sobre el contrato, con los métodos `Aportar` y `Retirar`:

#figure(
  image("img/etherscan.png", width: 100%),
  caption: [Etherscan (Sepolia): las tres transacciones del contrato `0x567F…8C32C`.],
)

== Conclusiones de la parte 2
El contrato supera los 27 tests, se desplegó correctamente en Sepolia y su comportamiento en la red real coincide con el de los tests: rechaza la retirada mientras no se alcanza el objetivo, acepta aportaciones, y permite al owner retirar una sola vez cuando se supera. El uso de custom errors y del patrón CEI hace el contrato más barato y más seguro.

// ============================ ANEXOS ============================
#set heading(numbering: (..n) => {
  let v = n.pos()
  let letra = numbering("A", v.at(0))
  if v.len() == 1 { "Anexo " + letra + "." } else { letra + "." + v.slice(1).map(str).join(".") }
})
#counter(heading).update(0)

= Verificación de Electrum <anexo-verificacion>
Descarga, importación de clave y verificación de firma (salidas abreviadas).

```bash
wget https://download.electrum.org/4.8.4/Electrum-4.8.4.tar.gz
wget https://download.electrum.org/4.8.4/Electrum-4.8.4.tar.gz.asc
wget https://raw.githubusercontent.com/spesmilo/electrum/master/pubkeys/ThomasV.asc

gpg --import ThomasV.asc
gpg: key 2BD5824B7F9470E6: public key "Thomas Voegtlin (https://electrum.org) <thomasv@electrum.org>" imported

gpg --fingerprint
pub   rsa4096 2011-06-15 [SC]
      6694 D8DE 7BE8 EE56 31BE  D950 2BD5 824B 7F94 70E6

gpg --verify Electrum-4.8.4.tar.gz.asc Electrum-4.8.4.tar.gz
gpg: Signature made Sat 07 Nov 2026 11:58:14 AM CET
gpg:                using RSA key 6694D8DE7BE8EE5631BED9502BD5824B7F9470E6
gpg: Good signature from "Thomas Voegtlin (https://electrum.org) <thomasv@electrum.org>" [unknown]

```

= Electrum en Docker Compose <anexo-electrum>

```bash
docker compose build electrum-wallet
docker compose up -d electrum-wallet
docker exec electrum-wallet electrum getinfo
{
    "auto_connect": true,
    "blockchain_height": 979084,
    "connected": true,
    "network": "mainnet",
    "path": "/workspace/.electrum",
    "server": "ecdsa.net",
    "server_height": 979084,
    "spv_nodes": 7,
    "version": "4.8.4"
}
docker compose down
```

Gestión del monedero (la semilla y las claves privadas se han omitido):

```bash
docker exec electrum-wallet electrum list_wallets
[]

docker exec electrum-wallet electrum create
{
    "msg": "<omitido>",
    "path": "/workspace/.electrum/wallets/default_wallet",
    "seed": "<omitida>"
}

docker exec electrum-wallet electrum -w /workspace/.electrum/wallets/default_wallet load_wallet
docker exec electrum-wallet electrum -w /workspace/.electrum/wallets/default_wallet close_wallet

docker exec electrum-wallet electrum getunusedaddress
bc1qehr65xdazegdzl9tcfl0y3pzch03w8fqdaxf4g

mkdir -p ./artifacts && qrencode -o ./artifacts/address.png 'bc1qehr65xdazegdzl9tcfl0y3pzch03w8fqdaxf4g'

# Exportar la clave privada de una dirección, o de todas
docker exec electrum-wallet electrum getprivatekeys <direccion>
docker exec electrum-wallet electrum listaddresses \
  | docker exec -i electrum-wallet electrum getprivatekeys -

WARNING: ALL your private keys are secret.
Exposing a single private key can compromise your entire wallet!
In particular, DO NOT use 'redeem private key' services proposed by third parties.
[
    "p2wpkh:<omitido>",
    ...
]
```

= Minado con cpuminer-multi <anexo-miner>

```bash
docker compose build cpuminer-multi

docker compose run --rm cpuminer-multi \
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

= Foundry y despliegue en Sepolia <anexo-foundry>

```bash
docker compose up -d
docker exec hucha-alice cast chain-id
11155111

# Keystore cifrado y dirección
docker exec -it hucha-alice cast wallet new /home/foundry/.foundry/keystores sepolia-deployer
docker exec -it hucha-alice cast wallet address --account sepolia-deployer
0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421

docker exec hucha-alice cast balance 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421 --ether
0.352500000000000000

# Compilar y probar
docker compose exec foundry forge build --force
docker exec hucha-alice forge test -vvv
Ran 3 test suites: 27 tests passed, 0 failed, 0 skipped (27 total tests)

# Despliegue
docker exec -it hucha-alice forge create \
  --account sepolia-deployer \
  --broadcast \
  src/Hucha.sol:Hucha \
  --constructor-args "Viaje" 50000000000000000 2592000
Deployer: 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421
Deployed to: 0x567F6a8045C49C15Dca5325AC758bCe3d1A8C32C
Transaction hash: 0x38ad87795aac0f5364321923b879c6344450331eba650ed6fcb85cca8f4c34f8
```

Consulta del estado y ciclo de vida:

```bash
CONTRACT=0x567F6a8045C49C15Dca5325AC758bCe3d1A8C32C
docker exec hucha-alice cast call $CONTRACT "nombre()(string)"
docker exec hucha-alice cast call $CONTRACT "objetivo()(uint256)"
docker exec hucha-alice cast call $CONTRACT "totalRecaudado()(uint256)"
docker exec hucha-alice cast call $CONTRACT "saldo()(uint256)"
docker exec hucha-alice cast call $CONTRACT "objetivoAlcanzado()(bool)"
docker exec hucha-alice cast call $CONTRACT "retirado()(bool)"

# Retirada prematura (simulada): revierte
docker exec hucha-alice cast call $CONTRACT "retirar()" --from 0x9A18c1F1aB8EF1D8CAdaFf66F990C7B98b453421
Error: ... execution reverted, data: "0x79b9a607"
docker exec hucha-alice cast decode-error 0x79b9a607
ObjetivoNoAlcanzado()

# Aportaciones
docker exec -it hucha-alice cast send $CONTRACT "aportar()" --value 0.01ether --account sepolia-deployer
# tx 0xa2432cd20c01f5af7c7a26a0dd5522be9c53064c918ce038ad0a57968738de33  (bloque 12290239, gas 466377)
docker exec -it hucha-alice cast send $CONTRACT "aportar()" --value 0.05ether --account sepolia-deployer
# tx 0xc6853dcfadfe0d082cf4d2cda1ab356a94f8ac8127cc122c822c203ec9dfe8b3  (bloque 12290262, gas 50122)

# Retirada
docker exec -it hucha-alice cast send $CONTRACT "retirar()" --account sepolia-deployer
# tx 0xd957f00fc6aaffd3cec00df616f75cb6ec74d63397cc06443701049fa8567e70  (bloque 12290290, gas 143279)
```

Estado final: `totalRecaudado = 6e16`, `saldo = 0`, `objetivoAlcanzado = true`, `retirado = true`.

= Código del contrato: Hucha.sol <anexo-contrato>
#raw(read("Hucha.sol"), lang: "solidity", block: true)
