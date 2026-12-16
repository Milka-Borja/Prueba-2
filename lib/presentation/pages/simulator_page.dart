import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../controllers/driver_controller.dart';
import '../widgets/sensor_mode_banner.dart';

class SimulatorPage extends StatefulWidget {
  const SimulatorPage({super.key, required this.controller});

  final DriverController controller;

  @override
  State<SimulatorPage> createState() => _SimulatorPageState();
}

class _SimulatorPageState extends State<SimulatorPage> {
  static const _tnum = [FontFeature.tabularFigures()];

  double _value = 5.5;
  bool _switching = false;
  bool _simulating = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller.isSimulatedMode) {
      _value = widget.controller.lastReading?.value ?? _value;
    }
  }

  Future<void> _changeMode(bool simulated) async {
    setState(() => _switching = true);
    try {
      await widget.controller.setSimulatedMode(simulated);
      if (mounted && simulated) {
        widget.controller.updateSimulatedReading(_value);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cambiar el sensor: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _switching = false);
    }
  }

  Future<void> _handleSimulateBraking() async {
    setState(() => _simulating = true);
    final event = await widget.controller.simulateBraking(_value);
    if (!mounted) return;
    setState(() => _simulating = false);

    final colorScheme = Theme.of(context).colorScheme;
    final error = widget.controller.errorMessage;

    if (error != null) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(Icons.error_outline, color: colorScheme.error, size: 32),
          title: const Text('Error en la simulación'),
          content: Text(error),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
      return;
    }

    if (event == null) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(Icons.info_outline, color: colorScheme.primary, size: 32),
          title: const Text('Sin frenazo brusco'),
          content: Text(
            'La lectura (${_value.toStringAsFixed(1)} m/s²) está por debajo '
            'del umbral (${AppConstants.harshBrakingThresholdMs2} m/s²). '
            'Sube el deslizador para simular un frenazo.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          event.isDangerous
              ? Icons.warning_amber_rounded
              : Icons.check_circle_outline,
          color: event.isDangerous ? colorScheme.error : colorScheme.primary,
          size: 36,
        ),
        title: Text(
          event.isDangerous
              ? '¡Conducción peligrosa simulada!'
              : 'Simulación registrada',
        ),
        content: Text(
          event.isDangerous
              ? 'Se registró un frenazo de ${event.decelerationMs2.toStringAsFixed(2)} m/s² '
                  'en menos de 60 s desde el anterior. Se envió la alerta al supervisor y al chat.'
              : 'Se registró el frenazo simulado de '
                  '${event.decelerationMs2.toStringAsFixed(2)} m/s² en Supabase '
                  '(evento aislado, sin alerta al supervisor).',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Simulador de frenazos')),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final simulated = widget.controller.isSimulatedMode;
          final canSimulate = simulated && !_switching && !_simulating;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SensorModeBanner(isSimulatedMode: simulated),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D181332),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        title: const Text(
                          'Modo Simulado',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Activa para inyectar lecturas virtuales sin hardware',
                        ),
                        activeThumbColor: Colors.white,
                        activeTrackColor: colorScheme.primary,
                        value: simulated,
                        onChanged: _switching ? null : _changeMode,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D181332),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Intensidad de desaceleración',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                _value.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: _tnum,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'm/s²',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Umbral de frenazo brusco: '
                            '${AppConstants.harshBrakingThresholdMs2} m/s²',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontFeatures: _tnum,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Slider(
                            value: _value,
                            min: 0,
                            max: 10,
                            activeColor: colorScheme.primary,
                            inactiveColor: colorScheme.outline,
                            onChanged: canSimulate
                                ? (value) {
                                    setState(() => _value = value);
                                    widget.controller.updateSimulatedReading(
                                      value,
                                    );
                                  }
                                : null,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed:
                                canSimulate ? _handleSimulateBraking : null,
                            icon: _simulating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.warning_amber_rounded),
                            label: Text(
                              _simulating ? 'Registrando...' : 'Simular frenazo',
                            ),
                          ),
                        ],
                      ),
                    ),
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
            ],
          );
        },
      ),
    );
  }
}
