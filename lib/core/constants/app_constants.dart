/// Constantes globales de la aplicación.
///
/// Usa únicamente servicios gratuitos (OSRM y OpenStreetMap) y Supabase
/// sin autenticación (identificación por códigos de traslado).
class AppConstants {
  const AppConstants._();

  // Punto de entrega (Quito, Ecuador)
  static const double deliveryLat = -0.2105;
  static const double deliveryLng = -78.4910;

  // Identificadores del traslado (sin Supabase Auth)
  static const String tripId = 'traslado-001';
  static const String driverCode = 'COND-01';
  static const String supervisorCode = 'SUP-01';

  // Servicios gratuitos de ruteo y mapas
  static const String osrmBaseUrl = 'https://router.project-osrm.org';
  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // Configuración de Supabase (solo Base de Datos + Realtime, sin Auth)
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://azgioaeawbhvmowhtbon.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_UZgrB4M6k9xydw1UXeZ-_w_VG2V_6_D',
  );

  // Tablas de Supabase
  static const String vehiclePositionsTable = 'vehicle_positions';
  static const String brakingEventsTable = 'braking_events';
  static const String chatMessagesTable = 'chat_messages';

  // Umbrales de sensores y frecuencia de envío
  static const double harshBrakingThresholdMs2 = 4.5;
  static const int positionUpdateIntervalSeconds = 15;
}
