class WialonException implements Exception {
  final int errorCode;
  final String message;

  WialonException({required this.errorCode, required this.message});

  @override
  String toString() => 'WialonException (Code $errorCode): $message';
}

String getWialonErrorMessage(int code) {
  switch (code) {
    case 1:
      return 'Sesión inválida o expirada.';
    case 2:
      return 'Nombre de servicio inválido.';
    case 3:
      return 'Resultado de operación inválido.';
    case 4:
      return 'Entrada inválida o parámetros incorrectos.';
    case 5:
      return 'Error al ejecutar la acción.';
    case 6:
      return 'Error desconocido en el servidor de Wialon.';
    case 7:
      return 'Acceso denegado (token inválido o sin permisos).';
    case 8:
      return 'Token o credenciales de Wialon inválidas.';
    case 9:
      return 'El servidor de autorización no está disponible.';
    case 10:
      return 'Límite de peticiones simultáneas alcanzado.';
    case 1001:
      return 'No hay mensajes para el intervalo seleccionado.';
    case 1002:
      return 'El elemento ya existe o hay restricciones de facturación.';
    case 1003:
      return 'Límite de peticiones excedido o servicio no disponible temporalmente.';
    case 1011:
      return 'Tu IP de conexión cambió o la sesión ha expirado.';
    default:
      return 'Error inesperado de la API de Wialon (Código: $code).';
  }
}
