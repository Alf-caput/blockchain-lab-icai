# Descarga y verificación de Electrum 4.8.4
## 1. Descargar Electrum
Descargamos el código fuente y su firma GPG desde el servidor oficial:

```bash
> wget https://download.electrum.org/4.8.4/Electrum-4.8.4.tar.gz
wget https://download.electrum.org/4.8.4/Electrum-4.8.4.tar.gz.asc

--2026-12-06 19:32:24--  https://download.electrum.org/4.8.4/Electrum-4.8.4.tar.gz
Resolving download.electrum.org (download.electrum.org)... 104.21.91.204, 172.67.179.87, 2606:4700:3036::68
Connecting to download.electrum.org (download.electrum.org)|104.21.91.204|:443... connected.
HTTP request sent, awaiting response... 200 OK
Length: 12174770 (12M) [application/x-gzip]
Saving to: ‘Electrum-4.8.4.tar.gz’

Electrum-4.8.4.tar.gz               100%[==================================================================>]  11,61M  8,67MB/s    in 1,3s    

2026-12-06 19:32:26 (8,67 MB/s) - ‘Electrum-4.8.4.tar.gz’ saved [12174770/12174770]

--2026-12-06 19:32:26--  https://download.electrum.org/4.8.4/Electrum-4.8.4.tar.gz.asc
Resolving download.electrum.org (download.electrum.org)... 172.67.179.87, 104.21.91.204, 2606:4700:3033::ac43:b357, ...
Connecting to download.electrum.org (download.electrum.org)|172.67.179.87|:443... connected.
HTTP request sent, awaiting response... 200 OK
Length: 2727 (2,7K) [application/octet-stream]
Saving to: ‘Electrum-4.8.4.tar.gz.asc’

Electrum-4.8.4.tar.gz.asc           100%[==================================================================>]   2,66K  --.-KB/s    in 0s      

2026-12-06 19:32:26 (13,2 MB/s) - ‘Electrum-4.8.4.tar.gz.asc’ saved [2727/2727]

```

## 2. Descargar e importar la clave pública
Descargamos la clave pública de Thomas Voegtlin desde el repositorio oficial de Electrum:

```bash
> wget https://raw.githubusercontent.com/spesmilo/electrum/master/pubkeys/ThomasV.asc
--2026-12-06 19:32:52--  https://raw.githubusercontent.com/spesmilo/electrum/master/pubkeys/ThomasV.asc
Resolving raw.githubusercontent.com (raw.githubusercontent.com)... 185.199.108.133, 185.199.109.133, 185.199.111.133, ...
Connecting to raw.githubusercontent.com (raw.githubusercontent.com)|185.199.108.133|:443... connected.
HTTP request sent, awaiting response... 200 OK
Length: 4739 (4,6K) [text/plain]
Saving to: ‘ThomasV.asc’

ThomasV.asc                         100%[==================================================================>]   4,63K  --.-KB/s    in 0s      

2026-12-06 19:32:53 (9,94 MB/s) - ‘ThomasV.asc’ saved [4739/4739]

```

Importamos la clave en nuestro almacén local de GPG:

```bash
> gpg --import ThomasV.asc
gpg: directory '/home/alf/.gnupg' created
gpg: keybox '/home/alf/.gnupg/pubring.kbx' created
gpg: /home/alf/.gnupg/trustdb.gpg: trustdb created
gpg: key 2BD5824B7F9470E6: public key "Thomas Voegtlin (https://electrum.org) <thomasv@electrum.org>" imported
gpg: Total number processed: 1
gpg:               imported: 1

```

## 3. Comprobar el fingerprint
Consultamos la huella digital de la clave importada:

```bash
> gpg --fingerprint
/home/alf/.gnupg/pubring.kbx
----------------------------
pub   rsa4096 2011-06-15 [SC]
      6694 D8DE 7BE8 EE56 31BE  D950 2BD5 824B 7F94 70E6
uid           [ unknown] Thomas Voegtlin (https://electrum.org) <thomasv@electrum.org>
uid           [ unknown] ThomasV <thomasv1@gmx.de>
uid           [ unknown] Thomas Voegtlin <thomasv1@gmx.de>
sub   rsa4096 2011-06-15 [E]

```

El fingerprint esperado es:

```text
6694 D8DE 7BE8 EE56 31BE
D950 2BD5 824B 7F94 70E6

```

Es importante contrastar esta huella con una fuente independiente y fiable.

## 4. Verificar la firma GPG
Comprobamos que el archivo descargado corresponde a una versión firmada por el desarrollador:

```bash
> gpg --verify Electrum-4.8.4.tar.gz.asc Electrum-4.8.4.tar.gz
gpg: Signature made Sat 07 Nov 2026 04:50:40 PM CET
gpg:                using RSA key 637DB1E23370F84AFF88CCE03152347D07DA627C
gpg: Can't check signature: No public key
gpg: Signature made Sat 07 Nov 2026 02:08:06 PM CET
gpg:                using ECDSA key AA0BC6824B397BBA99776E157ED8D82B37192688
gpg: Can't check signature: No public key
gpg: Signature made Sat 07 Nov 2026 12:57:07 PM CET
gpg:                using RSA key 0EEDCFD5CAFB459067349B23CA9EEEC43DF911DC
gpg: Can't check signature: No public key
gpg: Signature made Sat 07 Nov 2026 11:58:14 AM CET
gpg:                using RSA key 6694D8DE7BE8EE5631BED9502BD5824B7F9470E6
gpg: Good signature from "Thomas Voegtlin (https://electrum.org) <thomasv@electrum.org>" [unknown]

```

El resultado incluye:

```text
Good signature from "Thomas Voegtlin (https://electrum.org) <thomasv@electrum.org>"

```

Esto confirma que la firma criptográfica es válida para la clave correspondiente.

El archivo `.asc` contiene varias firmas. GPG puede mostrar mensajes `Can't check signature: No public key` para aquellas cuyas claves públicas no están importadas. Esto no invalida la firma que sí se ha podido verificar.

También puede aparecer:

```text
WARNING: This key is not certified with a trusted signature!

```

Esto indica que GPG no tiene establecida una cadena de confianza para asociar la clave con la identidad del desarrollador. Por ello, es importante comprobar el fingerprint por un canal independiente.

## 6. Calcular el hash SHA256
Calculamos el hash SHA256 del archivo descargado:

```bash
> sha256sum Electrum-4.8.4.tar.gz
b3cbeefe37e84f62f6cec096eec28085d7a99097841eb96c9ee3e9bec20b0367  Electrum-4.8.4.tar.gz

```

El resultado permite identificar el archivo y comprobar que no ha cambiado posteriormente. Para verificar su autenticidad mediante SHA256 necesitaríamos compararlo con un hash de referencia publicado por una fuente fiable.

## 7. Resultado
La verificación de la firma ha sido satisfactoria:

- Se ha descargado Electrum 4.8.4 desde el servidor oficial.
- Se ha importado la clave pública del desarrollador.
- Se ha comprobado su fingerprint.
- GPG ha confirmado una firma válida mediante `Good signature`.

**Conclusión:** la firma de Thomas Voegtlin es criptográficamente válida para el archivo descargado y su fingerprint coincide con el esperado.
