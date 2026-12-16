import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/braking_event.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/sensor_reading.dart';
import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/repositories/sensor_repository.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../../domain/usecases/evaluate_braking_usecase.dart';
import '../../domain/usecases/send_chat_message_usecase.dart';
import '../../domain/usecases/send_position_usecase.dart';

class DriverController extends ChangeNotifier {
  DriverController({
    required this.vehicleId,
    required this.tripId,
    required SensorRepository sensorRepository,
    required TrackingRepository trackingRepository,
    required ChatRepository chatRepository,
    required EvaluateBrakingUseCase evaluateBrakingUseCase,
    required SendPositionUseCase sendPositionUseCase,
    required SendChatMessageUseCase sendChatMessageUseCase,
  }) : _sensorRepository = sensorRepository,
       _trackingRepository = trackingRepository,
       _chatRepository = chatRepository,
       _evaluateBrakingUseCase = evaluateBrakingUseCase,
       _sendPositionUseCase = sendPositionUseCase,
       _sendChatMessageUseCase = sendChatMessageUseCase;

  final String vehicleId;
  final String tripId;
  final SensorRepository _sensorRepository;
  final TrackingRepository _trackingRepository;
  final ChatRepository _chatRepository;
  final EvaluateBrakingUseCase _evaluateBrakingUseCase;
  final SendPositionUseCase _sendPositionUseCase;
  final SendChatMessageUseCase _sendChatMessageUseCase;

  Timer? _positionTimer;
  StreamSubscription<SensorReading>? _sensorSub;
  StreamSubscription<List<ChatMessage>>? _chatSub;

  VehiclePosition? _currentPosition;
  SensorReading? _lastReading;
  BrakingEvent? _lastBrakingEvent;
  List<ChatMessage> _messages = const [];
  bool _isTracking = false;
  String? _permissionDeniedMessage;
  String? _errorMessage;

  VehiclePosition? get currentPosition => _currentPosition;
  SensorReading? get lastReading => _lastReading;
  BrakingEvent? get lastBrakingEvent => _lastBrakingEvent;
  List<ChatMessage> get messages => _messages;
  bool get isTracking => _isTracking;
  bool get isSimulatedMode => _sensorRepository.isSimulatedMode;
  String? get permissionDeniedMessage => _permissionDeniedMessage;
  String? get errorMessage => _errorMessage;

  Future<void> startTracking({bool simulatedMode = false}) async {
    await stopTracking();
    _sensorRepository.isSimulatedMode = simulatedMode;
    _permissionDeniedMessage = null;
    _errorMessage = null;

    _chatSub = _chatRepository.watchMessages(tripId).listen(
      (messages) {
        _messages = messages;
        notifyListeners();
      },
      onError: (Object error) {
        _errorMessage = 'Error en chat: $error';
        notifyListeners();
      },
    );

    if (!simulatedMode) {
      try {
        await _trackingRepository.requestLocationPermission();
      } on LocationFailure catch (failure) {
        _permissionDeniedMessage = failure.message;
        _isTracking = false;
        notifyListeners();
        return;
      } catch (error) {
        _permissionDeniedMessage =
            'No se pudo verificar el permiso de ubicación: $error';
        _isTracking = false;
        notifyListeners();
        return;
      }

      _isTracking = true;
      notifyListeners();

      await _captureAndSendPosition();
      _positionTimer = Timer.periodic(
        const Duration(seconds: AppConstants.positionUpdateIntervalSeconds),
        (_) => _captureAndSendPosition(),
      );
    } else {
      _isTracking = true;
      notifyListeners();
    }

    _sensorSub = _sensorRepository.watchAcceleration().listen(
      (reading) async {
        _lastReading = reading;
        final pos = _currentPosition;
        if (!reading.isSimulated && pos != null) {
          final event = await _evaluateBrakingUseCase(
            reading: reading,
            vehicleId: vehicleId,
            tripId: tripId,
            latitude: pos.latitude,
            longitude: pos.longitude,
          );
          if (event != null) {
            _lastBrakingEvent = event;
          }
        }
        notifyListeners();
      },
      onError: (Object error) {
        _errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<void> _captureAndSendPosition() async {
    if (!_isTracking) return;
    try {
      final position = await _trackingRepository.getCurrentLocalPosition(
        vehicleId: vehicleId,
        tripId: tripId,
      );
      _currentPosition = position;
      _errorMessage = null;
      await _sendPositionUseCase(position);
    } catch (error) {
      _errorMessage = 'Error al enviar posición: $error';
    }
    notifyListeners();
  }

  Future<void> sendMessage(String content) async {
    final message = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      tripId: tripId,
      senderId: AppConstants.driverCode,
      senderRole: ChatSenderRole.driver,
      content: content,
      createdAt: DateTime.now(),
    );
    try {
      final saved = await _sendChatMessageUseCase(message);
      if (saved != null && !_messages.any((m) => m.id == saved.id)) {
        _messages = [..._messages, saved];
      }
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Error al enviar mensaje: $error';
    }
    notifyListeners();
  }

  void simulatePosition(VehiclePosition position) {
    _currentPosition = position;
    _sendPositionUseCase(position);
    notifyListeners();
  }

  Future<void> setSimulatedMode(bool simulated) {
    return startTracking(simulatedMode: simulated);
  }

  void updateSimulatedReading(double value) {
    _sensorRepository.emitSimulatedReading(
      SensorReading(
        value: value,
        isSimulated: true,
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<BrakingEvent?> simulateBraking([double? decelerationMs2]) async {
    final pos = _currentPosition ??= VehiclePosition(
      vehicleId: vehicleId,
      tripId: tripId,
      latitude: AppConstants.deliveryLat,
      longitude: AppConstants.deliveryLng,
      speedKmh: 0,
      heading: 0,
      timestamp: DateTime.now(),
    );
    final value = decelerationMs2 ?? (_lastReading?.value ?? 6.5);
    final reading = SensorReading(
      value: value,
      isSimulated: true,
      timestamp: DateTime.now(),
    );
    _lastReading = reading;
    _sensorRepository.emitSimulatedReading(reading);

    try {
      final event = await _evaluateBrakingUseCase(
        reading: reading,
        vehicleId: vehicleId,
        tripId: tripId,
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
      if (event != null) {
        _lastBrakingEvent = event;
      }
      _errorMessage = null;
      notifyListeners();
      return event;
    } catch (error) {
      _errorMessage = 'Error al simular frenazo: $error';
      notifyListeners();
      return null;
    }
  }

  Future<void> stopTracking() async {
    _positionTimer?.cancel();
    _positionTimer = null;
    await _sensorSub?.cancel();
    await _chatSub?.cancel();
    _sensorSub = null;
    _chatSub = null;
    _isTracking = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _positionTimer?.cancel();
    _sensorSub?.cancel();
    _chatSub?.cancel();
    super.dispose();
  }
}
