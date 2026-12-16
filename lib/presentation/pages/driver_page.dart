import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../domain/entities/chat_message.dart';
import '../controllers/driver_controller.dart';
import '../widgets/chat_view.dart';
import '../widgets/sensor_mode_banner.dart';
import 'simulator_page.dart';

class DriverPage extends StatefulWidget {
  const DriverPage({
    super.key,
    required this.controller,
  });

  final DriverController controller;

  @override
  State<DriverPage> createState() => _DriverPageState();
}

class _DriverPageState extends State<DriverPage> {
  static const _tnum = [FontFeature.tabularFigures()];

  @override
  void initState() {
    super.initState();
    if (!widget.controller.isTracking) {
      widget.controller.startTracking(simulatedMode: false);
    }
  }

  @override
  void dispose() {
    widget.controller.stopTracking();
    super.dispose();
  }

  Future<void> _handleExit() async {
    await widget.controller.stopTracking();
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
        appBar: AppBar(
          title: const Text('Modo Conductor'),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SimulatorPage(controller: widget.controller),
                    ),
                  );
                },
                icon: Icon(
                  Icons.science_outlined,
                  color: colorScheme.primary,
                ),
                tooltip: 'Simulador',
              ),
            ),
            TextButton(
              onPressed: _handleExit,
              child: const Text(
                'Salir',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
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
                    Tab(text: 'Viaje'),
                    Tab(text: 'Chat'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.controller,
                builder: (context, _) {
                  final pos = widget.controller.currentPosition;
                  final reading = widget.controller.lastReading;
                  final lastBraking = widget.controller.lastBrakingEvent;
                  final deniedMessage =
                      widget.controller.permissionDeniedMessage;

                  return TabBarView(
                    children: [
                      Column(
                        children: [
                          SensorModeBanner(
                            isSimulatedMode: widget.controller.isSimulatedMode,
                          ),
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                8,
                                16,
                                20,
                              ),
                              children: [
                                if (deniedMessage != null) ...[
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFFF59E0B),
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_off_outlined,
                                              color: Color(0xFF92400E),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Ubicación requerida',
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: const Color(
                                                      0xFF92400E,
                                                    ),
                                                  ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          deniedMessage,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: const Color(0xFF78350F),
                                              ),
                                        ),
                                        const SizedBox(height: 12),
                                        OutlinedButton(
                                          onPressed: () =>
                                              widget.controller.startTracking(
                                                simulatedMode: false,
                                              ),
                                          child: const Text('Conceder permiso'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: Container(
                                    color: colorScheme.primary,
                                    padding: const EdgeInsets.all(22),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Positioned(
                                          right: -46,
                                          top: -28,
                                          bottom: -28,
                                          child: CustomPaint(
                                            size: const Size(190, 190),
                                            painter: _CardRadarPainter(),
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Acelerómetro en vivo',
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    color: Colors.white
                                                        .withValues(
                                                          alpha: 0.92,
                                                        ),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              reading != null
                                                  ? reading.value
                                                      .toStringAsFixed(2)
                                                  : '0.00',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 48,
                                                height: 1.05,
                                                fontWeight: FontWeight.w800,
                                                fontFeatures: _tnum,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'm/s²',
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                    color: Colors.white
                                                        .withValues(
                                                          alpha: 0.9,
                                                        ),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x0D181332),
                                        blurRadius: 16,
                                        offset: Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 8,
                                    ),
                                    leading: Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: colorScheme.secondaryContainer,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.my_location,
                                        color: colorScheme.onSecondaryContainer,
                                      ),
                                    ),
                                    title: Text(
                                      'Posición GPS (envío cada 15 s)',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        pos != null
                                            ? '${pos.latitude.toStringAsFixed(5)}, '
                                                '${pos.longitude.toStringAsFixed(5)} · '
                                                '${pos.speedKmh.toStringAsFixed(1)} km/h'
                                            : 'Esperando señal GPS...',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontFeatures: _tnum,
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (lastBraking != null) ...[
                                  const SizedBox(height: 14),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFDECEC),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: colorScheme.error,
                                        width: 1.4,
                                      ),
                                    ),
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 18,
                                            vertical: 6,
                                          ),
                                      leading: Icon(
                                        Icons.warning_amber_rounded,
                                        color: colorScheme.error,
                                        size: 28,
                                      ),
                                      title: Text(
                                        lastBraking.isDangerous
                                            ? 'Alerta: conducción peligrosa'
                                            : 'Frenazo detectado',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: colorScheme.error,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${lastBraking.decelerationMs2.toStringAsFixed(2)} m/s² '
                                        '(${lastBraking.severity.name})',
                                        style: const TextStyle(
                                          fontFeatures: _tnum,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                if (widget.controller.errorMessage != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    widget.controller.errorMessage!,
                                    style: TextStyle(color: colorScheme.error),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                            child: SafeArea(
                              top: false,
                              child: FilledButton(
                                onPressed: _handleExit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: colorScheme.onSurface,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(52),
                                ),
                                child: const Text('Salir'),
                              ),
                            ),
                          ),
                        ],
                      ),
                      ChatView(
                        messages: widget.controller.messages,
                        currentRole: ChatSenderRole.driver,
                        onSend: widget.controller.sendMessage,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardRadarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.52, size.height * 0.5);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.2);

    for (final radius in [22.0, 48.0, 74.0, 100.0]) {
      canvas.drawCircle(center, radius, ringPaint);
    }

    final dotPaint = Paint()..color = const Color(0xFF6EE7B7);
    canvas.drawCircle(center, 8, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
