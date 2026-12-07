// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Hucha - niveles 1 y 2: estado, propietario y aportaciones.
contract Hucha {
    error Unauthorized();
    error ObjetivoInvalido();
    error CantidadCero();

    // =====================================================================
    // NIVEL 1: estado y propietario
    // =====================================================================

    /// @notice Cuenta que desplego el contrato. Es la unica que puede cambiar el objetivo.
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

    // ---------------------------------------------------------------------
    // NIVEL 1
    // ---------------------------------------------------------------------

    /// @param _nombre Nombre de la hucha.
    /// @param _objetivo Cantidad a recaudar, en wei. Debe ser mayor que 0.
    /// @param _duracion Segundos durante los que se admiten aportaciones, contados desde el despliegue.
    constructor(string memory _nombre, uint256 _objetivo, uint256 _duracion) {
        if (_objetivo == 0) revert ObjetivoInvalido();

        owner = msg.sender;
        nombre = _nombre;
        objetivo = _objetivo;
        fechaLimite = block.timestamp + _duracion;
    }

    /// @dev Permite ejecutar la funcion solo si quien llama es el owner.
    modifier onlyOwner() {
        if (msg.sender != owner) revert Unauthorized();
        _;
    }

    /// @notice Cambia el objetivo. Solo el owner. El nuevo objetivo debe ser mayor que 0.
    function cambiarObjetivo(uint256 nuevoObjetivo) external onlyOwner {
        if (nuevoObjetivo == 0) revert ObjetivoInvalido();
        objetivo = nuevoObjetivo;
    }

    // ---------------------------------------------------------------------
    // NIVEL 2
    // ---------------------------------------------------------------------

    /// @notice Aporta el ether enviado con la llamada (msg.value) a la hucha.
    /// @dev Revierte si no se envia nada. Si es la primera aportacion de esta cuenta,
    ///      la añade a `donantes`. Actualiza `aportaciones` y `totalRecaudado` y emite `Aportacion`.
    function aportar() external payable {
        if (msg.value == 0) revert CantidadCero();

        if (aportaciones[msg.sender] == 0) {
            donantes.push(msg.sender);
        }

        aportaciones[msg.sender] += msg.value;
        totalRecaudado += msg.value;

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
}
