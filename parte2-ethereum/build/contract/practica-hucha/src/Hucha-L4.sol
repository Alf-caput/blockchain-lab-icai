// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Hucha - una hucha colectiva (mini crowdfunding).
/// @notice Completa este contrato nivel a nivel siguiendo docs/ENUNCIADO.md.
///         Cada funcion tiene un comentario con lo que debe hacer. Donde pone `revert("TODO ...")`
///         borra esa linea y escribe tu codigo. Ejecuta los tests de cada nivel para comprobarlo:
///           forge test --match-path test/Nivel1.t.sol -vv
///         Regla para toda la practica: los reverts tienen que devolver custom errors. No utilizar require
///         con mensajes de texto. El unico error obligatorio es `Unauthorized`, que comprueban los tests.
contract Hucha {
    // Custom errors declarados sin parametros para ahorrar gas frente a require con strings.
    error Unauthorized();
    error ObjetivoInvalido();
    error CantidadCero();
    error PlazoVencido();
    error PlazoNoVencido();
    error ObjetivoNoAlcanzado();
    error ObjetivoYaAlcanzado();
    error YaRetirado();
    error SinAportacion();
    error TransferenciaFallida();
    error DireccionInvalida();

    // =====================================================================
    // NIVEL 1: estado y propietario
    // =====================================================================

    /// @notice Cuenta que desplego el contrato. Es la unica que puede retirar el dinero.
    address public owner;

    /// @notice Nombre de la hucha, por ejemplo "Viaje fin de master".
    string public nombre;

    /// @notice Cantidad que se quiere recaudar, en wei.
    uint256 public objetivo;

    /// @notice Momento (timestamp en segundos) a partir del cual ya no se admiten aportaciones.
    uint256 public fechaLimite;

    // =====================================================================
    // NIVEL 2: recibir dinero y llevar la cuenta
    // =====================================================================

    /// @notice Cuanto ha aportado cada cuenta, en wei.
    mapping(address => uint256) public aportaciones;

    /// @notice Lista de cuentas que han aportado alguna vez (cada una aparece una sola vez).
    address[] public donantes;

    /// @notice Suma de todas las aportaciones vigentes, en wei.
    uint256 public totalRecaudado;

    /// @notice Se emite cada vez que alguien aporta.
    event Aportacion(address indexed donante, uint256 cantidad);

    // =====================================================================
    // NIVEL 3: sacar el dinero con reglas
    // =====================================================================

    /// @notice true cuando el owner ya ha retirado el dinero.
    bool public retirado;

    /// @notice Se emite cuando el owner retira los fondos recaudados.
    event Retirada(address indexed owner, uint256 cantidad);

    /// @notice Se emite cuando un donante recupera su aportacion tras fracasar el objetivo en plazo.
    event Reembolso(address indexed donante, uint256 cantidad);

    // ---------------------------------------------------------------------
    // NIVEL 1
    // ---------------------------------------------------------------------

    /// @param _nombre Nombre de la hucha.
    /// @param _objetivo Cantidad a recaudar, en wei. Debe ser mayor que 0.
    /// @param _duracion Segundos durante los que se admiten aportaciones, contados desde el despliegue.
    /// @dev Guarda el owner (quien despliega), el nombre, el objetivo y calcula fechaLimite.
    constructor(string memory _nombre, uint256 _objetivo, uint256 _duracion) {
        // Rechaza desplegar la hucha si el objetivo inicial es 0.
        if (_objetivo == 0) revert ObjetivoInvalido();

        // Guarda el desplegador como propietario y calcula el timestamp limite.
        owner = msg.sender;
        nombre = _nombre;
        objetivo = _objetivo;
        fechaLimite = block.timestamp + _duracion;
    }

    /// @dev Permite ejecutar la funcion solo si quien llama es el owner.
    modifier onlyOwner() {
        // Exige que el llamante coincida con owner; en caso contrario revierte con Unauthorized.
        if (msg.sender != owner) revert Unauthorized();
        // Continua con la ejecucion del cuerpo de la funcion protegida.
        _;
    }

    /// @notice Cambia el objetivo. Solo el owner. El nuevo objetivo debe ser mayor que 0.
    function cambiarObjetivo(uint256 nuevoObjetivo) external onlyOwner {
        // Evita establecer un nuevo objetivo nulo.
        if (nuevoObjetivo == 0) revert ObjetivoInvalido();
        // Actualiza el objetivo en storage.
        objetivo = nuevoObjetivo;
    }

    // Preguntas del Nivel 1:
    // - Que es `msg.sender`: es la direccion (`address`) que ha iniciado o enviado la llamada
    //   actual a la funcion; en el constructor es quien despliega el contrato y en llamadas
    //   posteriores es la cuenta o contrato que invoca la funcion.
    // - Diferencia entre `wei` y `ether`: `wei` es la unidad minima indivisible de ETH
    //   (1 ether = 10^18 wei); en Solidity se trabaja en wei para operar con enteros exactos
    //   sin problemas de decimales.
    // - Que pasa con el gas cuando una transaccion revierte: los cambios de estado se deshacen
    //   por completo, pero el gas consumido hasta el punto del `revert` no se devuelve (se paga
    //   por el computo ejecutado y solo se reembolsa el gas sobrante no gastado).
    // - Por que utilizamos custom errors en vez de `require` con strings y que ventaja tienen:
    //   los custom errors se codifican como un selector de 4 bytes en lugar de almacenar y
    //   copiar cadenas de texto, ahorrando gas en despliegue y en reverts y permitiendo
    //   parametros tipados.

    // ---------------------------------------------------------------------
    // NIVEL 2
    // ---------------------------------------------------------------------

    /// @notice Aporta el ether enviado con la llamada (msg.value) a la hucha.
    /// @dev Revierte si no se envia nada o si ya ha pasado fechaLimite. Si es la primera aportacion
    ///      de esta cuenta, la añade a `donantes`. Actualiza `aportaciones` y `totalRecaudado` y emite `Aportacion`.
    function aportar() external payable {
        // Rechaza llamadas sin ether.
        if (msg.value == 0) revert CantidadCero();
        // Rechaza aportaciones una vez vencido el plazo.
        if (block.timestamp >= fechaLimite) revert PlazoVencido();

        // Registra al donante solo la primera vez que aporta.
        if (aportaciones[msg.sender] == 0) {
            donantes.push(msg.sender);
        }

        // Actualiza la aportacion individual y el acumulado total.
        aportaciones[msg.sender] += msg.value;
        totalRecaudado += msg.value;

        // Registra el movimiento en los logs del contrato.
        emit Aportacion(msg.sender, msg.value);
    }

    /// @notice Numero de cuentas distintas que han aportado.
    function numDonantes() external view returns (uint256) {
        return donantes.length;
    }

    /// @notice true si lo recaudado llega al objetivo.
    function objetivoAlcanzado() public view returns (bool) {
        return totalRecaudado >= objetivo;
    }

    /// @notice Ether que custodia el contrato ahora mismo, en wei.
    function saldo() external view returns (uint256) {
        return address(this).balance;
    }

    // Preguntas del Nivel 2:
    // - Por que `donantes` es un array y `aportaciones` un mapping: el mapping permite leer y
    //   actualizar la cantidad de cada direccion en O(1), pero no se puede iterar ni conocer
    //   su tamano; el array `donantes` guarda la lista de cuentas unicas para obtener su
    //   numero (`donantes.length`) o recorrerlas.
    // - Para que sirven los eventos si no cambian el estado: escriben registros en los logs de
    //   la transaccion con menor coste de gas que el storage, permitiendo que aplicaciones
    //   externas, indexadores, scripts o tests escuchen y consulten el historial de actividad.
    // - Diferencia entre `totalRecaudado` y `saldo()`: `totalRecaudado` es una variable de
    //   estado contable con las aportaciones vigentes (y se resta al reembolsar), mientras que
    //   `saldo()` consulta `address(this).balance`, es decir, el ether real que guarda el contrato.

    // ---------------------------------------------------------------------
    // NIVEL 3
    // ---------------------------------------------------------------------

    /// @notice Segundos que faltan para fechaLimite, o 0 si ya ha pasado.
    function tiempoRestante() external view returns (uint256) {
        // Evita underflow devolviendo 0 cuando el timestamp actual alcanza o supera fechaLimite.
        if (block.timestamp >= fechaLimite) return 0;
        return fechaLimite - block.timestamp;
    }

    /// @notice El owner se lleva todo el ether de la hucha.
    /// @dev Solo el owner. Solo si se ha alcanzado el objetivo. Solo una vez.
    ///      Marca `retirado`, envia el ether al owner y emite `Retirada`.
    function retirar() external onlyOwner {
        // Comprueba que no se haya retirado antes y que se haya llegado al objetivo.
        if (retirado) revert YaRetirado();
        if (!objetivoAlcanzado()) revert ObjetivoNoAlcanzado();

        // Efectos (CEI): marca como retirado y lee el saldo antes de transferir.
        uint256 cantidad = address(this).balance;
        retirado = true;

        emit Retirada(owner, cantidad);

        // Interaccion externa: envia todo el saldo al owner.
        (bool ok, ) = payable(owner).call{value: cantidad}("");
        if (!ok) revert TransferenciaFallida();
    }

    /// @notice Un donante recupera su aportacion si la hucha ha fracasado.
    /// @dev Solo si ya ha pasado fechaLimite y NO se ha alcanzado el objetivo.
    ///      Revierte si quien llama no tiene nada que recuperar.
    ///      Pone su aportacion a 0, resta de totalRecaudado y le envia el ether siguiendo el patron CEI. Emite `Reembolso`.
    function reembolsar() external {
        // Comprueba plazo vencido, objetivo no alcanzado y saldo aportado por el llamante.
        if (block.timestamp < fechaLimite) revert PlazoNoVencido();
        if (objetivoAlcanzado()) revert ObjetivoYaAlcanzado();

        uint256 cantidad = aportaciones[msg.sender];
        if (cantidad == 0) revert SinAportacion();

        // Efectos (CEI): anula la aportacion y descuenta del total antes de enviar ether.
        aportaciones[msg.sender] = 0;
        totalRecaudado -= cantidad;

        // Interaccion externa: devuelve el ether al donante.
        (bool ok, ) = payable(msg.sender).call{value: cantidad}("");
        if (!ok) revert TransferenciaFallida();

        emit Reembolso(msg.sender, cantidad);
    }

    // Preguntas del Nivel 3:
    // - De donde sale `block.timestamp` y quien lo decide: es el timestamp Unix (en segundos)
    //   del bloque actual en la EVM; lo fija el validador/productor del bloque dentro de los
    //   margenes validos del protocolo (debe ser mayor o igual que el del bloque padre y no
    //   desviarse demasiado del reloj real de la red).
    // - Por que `retirar()` necesita la marca `retirado` si el saldo ya se queda a 0: deja un
    //   estado explicito e inequivoco de que el retiro ya se ejecuto (evitando ambiguedades si
    //   entrara mas ether por cualquier motivo o se consultara el estado del contrato) y refuerza
    //   el control de un solo uso en la fase de Checks/Effects.
    // - Que es el patron CEI y que ataque evita: Checks-Effects-Interactions ordena validar
    //   condiciones primero, actualizar variables de estado despues y realizar llamadas externas al
    //   final; evita ataques de reentrancia (reentrancy), donde un contrato externo llamado al
    //   enviar ether reentra en la funcion antes de que el estado se haya actualizado.
    // - Que pasaria si en `reembolsar()` no lo siguieras: si se enviara ether antes de poner
    //   `aportaciones[msg.sender] = 0` y restar de `totalRecaudado`, un contrato donante
    //   malicioso podria reentrar en `reembolsar()` viendo aun su saldo pendiente y vaciar
    //   fondos de otros donantes.
    
    // ---------------------------------------------------------------------
    // NIVEL 4 (Funcion custom)
    // ---------------------------------------------------------------------

    /// @notice Transfiere la propiedad de la hucha a una nueva direccion valida.
    /// @dev Solo el owner. Revierte si `nuevoOwner` es la direccion cero.
    function transferirOwner(address nuevoOwner) external onlyOwner {
        // Evita dejar la hucha sin propietario valido (address(0)).
        if (nuevoOwner == address(0)) revert DireccionInvalida();
        // Actualiza el propietario en storage.
        owner = nuevoOwner;
    }
}
