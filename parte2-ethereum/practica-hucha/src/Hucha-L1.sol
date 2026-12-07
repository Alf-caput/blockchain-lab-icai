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
    error Unauthorized();
    error ObjetivoInvalido();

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
}
