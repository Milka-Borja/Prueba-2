/// Clase base para errores controlados en dominio y datos.
abstract class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Error de servidor']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sin conexión a internet']);
}

class LocationFailure extends Failure {
  const LocationFailure([super.message = 'No se pudo obtener la ubicación']);
}

class SensorFailure extends Failure {
  const SensorFailure([super.message = 'Sensor no disponible']);
}

class RoutingFailure extends Failure {
  const RoutingFailure([super.message = 'Error al calcular la ruta']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Datos inválidos']);
}
