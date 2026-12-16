import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/braking_event.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/route_eta.dart';
import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/braking_repository.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../../domain/usecases/get_eta_usecase.dart';
import '../../domain/usecases/send_chat_message_usecase.dart';

class SupervisorController extends ChangeNotifier {
  SupervisorController({
    required this.vehicleId,
    required this.tripId,
    required this.destinationLat,
    required this.destinationLng,
    required TrackingRepository trackingRepository,
    required BrakingRepository brakingRepository,
    required ChatRepository chatRepository,
    required GetEtaUseCase getEtaUseCase,
    required SendChatMessageUseCase sendChatMessageUseCase,
  }) : _trackingRepository = trackingRepository,
       _brakingRepository = brakingRepository,
       _chatRepository = chatRepository,
       _getEtaUseCase = getEtaUseCase,
       _sendChatMessageUseCase = sendChatMessageUseCase;

  final String vehicleId;
  final String tripId;
  final double destinationLat;
  final double destinationLng;

  final TrackingRepository _trackingRepository;
  final BrakingRepository _brakingRepository;
  final ChatRepository _chatRepository;
  final GetEtaUseCase _getEtaUseCase;
  final SendChatMessageUseCase _sendChatMessageUseCase;

  StreamSubscription<VehiclePosition>? _positionSub;
  StreamSubscription<List<BrakingEvent>>? _brakingSub;
  StreamSubscription<List<ChatMessage>>? _chatSub;

  VehiclePosition? _vehiclePosition;
  RouteEta? _routeEta;
  List<BrakingEvent> _brakingEvents = const [];
  List<ChatMessage> _messages = const [];
  BrakingEvent? _latestDangerousEvent;
  String? _lastAlertedEventId;
  bool _isLoadingEta = false;
  String? _etaError;
  String? _errorMessage;

  VehiclePosition? get vehiclePosition => _vehiclePosition;
  RouteEta? get routeEta => _routeEta;
  List<BrakingEvent> get brakingEvents => _brakingEvents;
  List<ChatMessage> get messages => _messages;
  BrakingEvent? get latestDangerousEvent => _latestDangerousEvent;
  bool get isLoadingEta => _isLoadingEta;
  String? get etaError => _etaError;
  String? get errorMessage => _errorMessage;

  void startMonitoring() {
    _positionSub?.cancel();
    _brakingSub?.cancel();
    _chatSub?.cancel();

    _positionSub = _trackingRepository
        .watchRemotePositions(tripId)
        .listen(
          (position) {
            _vehiclePosition = position;
            notifyListeners();
            refreshEta();
          },
          onError: (Object error) {
            _errorMessage = error.toString();
            notifyListeners();
          },
        );

    _brakingSub = _brakingRepository
        .watchBrakingEvents(tripId)
        .listen((events) {
          _brakingEvents = events;
          for (final event in events) {
            if (event.isDangerous) {
              if (event.id != _lastAlertedEventId) {
                _lastAlertedEventId = event.id;
                _latestDangerousEvent = event;
              }
              break;
            }
          }
          notifyListeners();
        });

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
  }

  void dismissDangerousAlert() {
    _latestDangerousEvent = null;
    notifyListeners();
  }

  Future<void> stopMonitoring() async {
    await _positionSub?.cancel();
    await _brakingSub?.cancel();
    await _chatSub?.cancel();
    _positionSub = null;
    _brakingSub = null;
    _chatSub = null;
    _vehiclePosition = null;
    _routeEta = null;
    _brakingEvents = const [];
    _messages = const [];
    _latestDangerousEvent = null;
    _lastAlertedEventId = null;
    _isLoadingEta = false;
    _etaError = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> refreshEta() async {
    final origin = _vehiclePosition;
    if (origin == null) {
      _etaError = 'No se pudo calcular el tiempo de llegada';
      notifyListeners();
      return;
    }

    _isLoadingEta = true;
    _etaError = null;
    notifyListeners();

    try {
      _routeEta = await _getEtaUseCase(
        originLat: origin.latitude,
        originLng: origin.longitude,
        destinationLat: destinationLat,
        destinationLng: destinationLng,
      );
      _etaError = null;
    } catch (_) {
      _etaError = 'No se pudo calcular el tiempo de llegada';
    } finally {
      _isLoadingEta = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String content) async {
    final message = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      tripId: tripId,
      senderId: AppConstants.supervisorCode,
      senderRole: ChatSenderRole.supervisor,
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

  @override
  void dispose() {
    _positionSub?.cancel();
    _brakingSub?.cancel();
    _chatSub?.cancel();
    super.dispose();
  }
}
