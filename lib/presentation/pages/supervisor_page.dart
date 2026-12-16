import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/braking_event.dart';
import '../../domain/entities/chat_message.dart';
import '../controllers/supervisor_controller.dart';
import '../widgets/chat_view.dart';
import '../widgets/eta_card.dart';
import '../widgets/supervisor_map_view.dart';

class SupervisorPage extends StatefulWidget {
  const SupervisorPage({
    super.key,
    required this.controller,
  });

  final SupervisorController controller;

  @override
  State<SupervisorPage> createState() => _SupervisorPageState();
}

class _SupervisorPageState extends State<SupervisorPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.startMonitoring();
    widget.controller.refreshEta();
  }

  @override
  void dispose() {
    widget.controller.stopMonitoring();
    super.dispose();
  }

  Future<void> _handleExit() async {
    await widget.controller.stopMonitoring();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 12, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _handleExit,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: widget.controller.refreshEta,
                      style: TextButton.styleFrom(
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text(
                        'Actualizar',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: _handleExit,
                      child: const Text(
                        'Salir',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                child: Text(
                  'Panel de Supervisor',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TabBar(
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: colorScheme.onSurface,
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    tabs: const [
                      Tab(text: 'Mapa'),
                      Tab(text: 'Chat'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: widget.controller,
                  builder: (context, _) {
                    final dangerousEvent =
                        widget.controller.latestDangerousEvent;

                    return TabBarView(
                      children: [
                        Stack(
                          children: [
                            SupervisorMapView(
                              vehiclePosition:
                                  widget.controller.vehiclePosition,
                              destination: LatLng(
                                widget.controller.destinationLat,
                                widget.controller.destinationLng,
                              ),
                              routeEta: widget.controller.routeEta,
                              brakingEvents: widget.controller.brakingEvents,
                            ),
                            Positioned(
                              top: 8,
                              left: 0,
                              right: 0,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (dangerousEvent != null)
                                    _DangerousBanner(
                                      event: dangerousEvent,
                                      onDismiss: widget
                                          .controller.dismissDangerousAlert,
                                    ),
                                  EtaCard(
                                    routeEta: widget.controller.routeEta,
                                    speedKmh: widget
                                        .controller.vehiclePosition?.speedKmh,
                                    isLoading: widget.controller.isLoadingEta,
                                    errorMessage: widget.controller.etaError,
                                    onRetry: widget.controller.refreshEta,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            if (dangerousEvent != null)
                              _DangerousBanner(
                                event: dangerousEvent,
                                onDismiss:
                                    widget.controller.dismissDangerousAlert,
                              ),
                            Expanded(
                              child: ChatView(
                                messages: widget.controller.messages,
                                currentRole: ChatSenderRole.supervisor,
                                onSend: widget.controller.sendMessage,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DangerousBanner extends StatelessWidget {
  const _DangerousBanner({
    required this.event,
    required this.onDismiss,
  });

  final BrakingEvent event;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colorScheme.error,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '⚠ Conducción peligrosa detectada: '
              '${event.decelerationMs2.toStringAsFixed(2)} m/s² '
              '(múltiples frenazos en < 60 s).',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: onDismiss,
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: colorScheme.onSurface,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Entendido',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
