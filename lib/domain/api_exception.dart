/// Error de red con un mensaje listo para mostrar al usuario.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  /// Código HTTP si el servidor respondió (null si no hubo respuesta).
  final int? statusCode;

  @override
  String toString() => message;
}
