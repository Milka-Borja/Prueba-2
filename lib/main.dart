import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/app_constants.dart';
import 'data/datasources/location_datasource.dart';
import 'data/datasources/motion_sensor_datasource.dart';
import 'data/datasources/osrm_routing_datasource.dart';
import 'data/datasources/supabase_datasource.dart';
import 'data/repositories/braking_repository_impl.dart';
import 'data/repositories/chat_repository_impl.dart';
import 'data/repositories/routing_repository_impl.dart';
import 'data/repositories/sensor_repository_impl.dart';
import 'data/repositories/tracking_repository_impl.dart';
import 'domain/usecases/evaluate_braking_usecase.dart';
import 'domain/usecases/get_eta_usecase.dart';
import 'domain/usecases/send_chat_message_usecase.dart';
import 'domain/usecases/send_position_usecase.dart';
import 'presentation/controllers/driver_controller.dart';
import 'presentation/controllers/supervisor_controller.dart';
import 'presentation/pages/driver_page.dart';
import 'presentation/pages/role_selection_page.dart';
import 'presentation/pages/supervisor_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    // ignore: deprecated_member_use
    anonKey: AppConstants.supabaseAnonKey,
  );

  runApp(const TrasladoAutosApp());
}

class TrasladoAutosApp extends StatefulWidget {
  const TrasladoAutosApp({super.key});

  @override
  State<TrasladoAutosApp> createState() => _TrasladoAutosAppState();
}

class _TrasladoAutosAppState extends State<TrasladoAutosApp> {
  static const _defaultVehicleId = AppConstants.driverCode;
  static const _defaultTripId = AppConstants.tripId;
  static const _defaultDestinationLat = AppConstants.deliveryLat;
  static const _defaultDestinationLng = AppConstants.deliveryLng;

  late final MotionSensorDatasource _motionSensorDatasource;
  late final LocationDatasource _locationDatasource;
  late final OsrmRoutingDatasource _osrmRoutingDatasource;
  late final SupabaseDatasource _supabaseDatasource;

  late final SensorRepositoryImpl _sensorRepository;
  late final TrackingRepositoryImpl _trackingRepository;
  late final BrakingRepositoryImpl _brakingRepository;
  late final RoutingRepositoryImpl _routingRepository;
  late final ChatRepositoryImpl _chatRepository;

  late final DriverController _driverController;
  late final SupervisorController _supervisorController;

  @override
  void initState() {
    super.initState();

    _motionSensorDatasource = MotionSensorDatasource();
    _locationDatasource = LocationDatasource();
    _osrmRoutingDatasource = OsrmRoutingDatasource();
    _supabaseDatasource = SupabaseDatasource();

    _sensorRepository = SensorRepositoryImpl(_motionSensorDatasource);
    _trackingRepository = TrackingRepositoryImpl(
      locationDatasource: _locationDatasource,
      supabaseDatasource: _supabaseDatasource,
    );
    _brakingRepository = BrakingRepositoryImpl(_supabaseDatasource);
    _routingRepository = RoutingRepositoryImpl(_osrmRoutingDatasource);
    _chatRepository = ChatRepositoryImpl(_supabaseDatasource);

    _driverController = DriverController(
      vehicleId: _defaultVehicleId,
      tripId: _defaultTripId,
      sensorRepository: _sensorRepository,
      trackingRepository: _trackingRepository,
      chatRepository: _chatRepository,
      evaluateBrakingUseCase: EvaluateBrakingUseCase(
        _brakingRepository,
        _chatRepository,
      ),
      sendPositionUseCase: SendPositionUseCase(_trackingRepository),
      sendChatMessageUseCase: SendChatMessageUseCase(_chatRepository),
    );

    _supervisorController = SupervisorController(
      vehicleId: _defaultVehicleId,
      tripId: _defaultTripId,
      destinationLat: _defaultDestinationLat,
      destinationLng: _defaultDestinationLng,
      trackingRepository: _trackingRepository,
      brakingRepository: _brakingRepository,
      chatRepository: _chatRepository,
      getEtaUseCase: GetEtaUseCase(_routingRepository),
      sendChatMessageUseCase: SendChatMessageUseCase(_chatRepository),
    );
  }

  @override
  void dispose() {
    _driverController.dispose();
    _supervisorController.dispose();
    _motionSensorDatasource.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryIndigo = Color(0xFF4F3BF7);
    const primaryTint = Color(0xFFEFEFFF);
    const mintAccent = Color(0xFF10B981);
    const errorCrimson = Color(0xFFC81E45);
    const scaffoldBg = Color(0xFFF7F7FC);
    const inkPrimary = Color(0xFF181332);
    const inkMuted = Color(0xFF5C5873);

    const colorScheme = ColorScheme.light(
      primary: primaryIndigo,
      onPrimary: Colors.white,
      primaryContainer: primaryTint,
      onPrimaryContainer: primaryIndigo,
      secondary: mintAccent,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD1FAE5),
      onSecondaryContainer: Color(0xFF065F46),
      error: errorCrimson,
      onError: Colors.white,
      surface: Colors.white,
      onSurface: inkPrimary,
      onSurfaceVariant: inkMuted,
      outline: Color(0xFFE5E5F2),
    );

    return MaterialApp(
      title: 'Traslado de Autos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: scaffoldBg,
        fontFamily: 'Plus Jakarta Sans',
        fontFamilyFallback: const ['Manrope', 'sans-serif'],
        appBarTheme: const AppBarTheme(
          backgroundColor: scaffoldBg,
          foregroundColor: inkPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: inkPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primaryIndigo,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryIndigo,
            side: const BorderSide(color: primaryIndigo, width: 1.4),
            minimumSize: const Size.fromHeight(50),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: primaryTint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(color: primaryIndigo, width: 1.4),
          ),
        ),
      ),
      home: Builder(
        builder: (context) {
          return RoleSelectionPage(
            onSelectDriver: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DriverPage(controller: _driverController),
                ),
              );
            },
            onSelectSupervisor: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      SupervisorPage(controller: _supervisorController),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
