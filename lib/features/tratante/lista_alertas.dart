import 'package:material_ui/material_ui.dart';

import '../../core/tema.dart';

/// Alertas de riesgo del paciente, tal como las devuelve `GET /tratante/paciente` (FE-10, HU-16).
///
/// Muestra fecha, nivel y el mensaje que originó cada alerta. Sin alertas, indica el estado vacío.
class ListaAlertas extends StatelessWidget {
  const ListaAlertas({super.key, required this.alertas});

  /// Cada alerta trae `nivel`, `mensaje` y `fecha`.
  final List<Map<String, dynamic>> alertas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (alertas.isEmpty) {
      return Text('Sin alertas recientes.', style: tema.textTheme.bodySmall);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final alerta in alertas) _FilaAlerta(alerta: alerta)],
    );
  }
}

class _FilaAlerta extends StatelessWidget {
  const _FilaAlerta({required this.alerta});

  final Map<String, dynamic> alerta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nivel ${alerta['nivel']} · ${alerta['fecha']}',
            style: tema.textTheme.labelLarge?.copyWith(color: HoloTema.marca),
          ),
          Text(
            alerta['mensaje'] as String,
            style: tema.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
