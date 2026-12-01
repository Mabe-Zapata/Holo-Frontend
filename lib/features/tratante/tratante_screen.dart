import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/sesion.dart';
import 'lista_alertas.dart';
import 'tarjeta_resumen.dart';

/// Vista del tratante (HU-18, RF-30).
///
/// Ensambla `ListaAlertas` (FE-10) y `TarjetaResumen` (FE-11) con los datos de
/// `GET /tratante/paciente`, y genera un resumen nuevo con `POST /resumen`.
/// Nunca muestra la conversación.
class TratanteScreen extends StatefulWidget {
  const TratanteScreen({super.key, this.api});

  /// Permite inyectar el cliente en pruebas; por defecto usa la sesión activa.
  final ApiClient? api;

  @override
  State<TratanteScreen> createState() => _TratanteEstado();
}

class _TratanteEstado extends State<TratanteScreen> {
  late final ApiClient _api =
      widget.api ?? ApiClient(usuarioId: Sesion.usuarioId);

  Map<String, dynamic>? _vista;
  bool _cargando = true;
  bool _generando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final datos =
          await _api.get('/tratante/paciente') as Map<String, dynamic>;
      if (mounted) setState(() => _vista = datos);
    } catch (e) {
      if (mounted) setState(() => _error = mensajeDeError(e));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _generarResumen() async {
    setState(() {
      _generando = true;
      _error = null;
    });
    try {
      final resumen = await _api.post('/resumen') as Map<String, dynamic>;
      if (mounted) setState(() => _vista = {..._vista!, 'resumen': resumen});
    } catch (e) {
      if (mounted) setState(() => _error = mensajeDeError(e));
    } finally {
      if (mounted) setState(() => _generando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Vista del tratante')),
      body: _cargando
          ? const Center(child: Text('Cargando…'))
          : _vista == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error ?? 'No hay datos disponibles.',
                        textAlign: TextAlign.center),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _Bloque(
                      titulo: 'Paciente',
                      hijo: Text(
                        (_vista!['nombre'] ?? _vista!['paciente_id'])
                            .toString(),
                        style: tema.textTheme.titleLarge,
                      ),
                    ),
                    _Bloque(
                      titulo: 'Alertas',
                      hijo: ListaAlertas(
                        alertas: [
                          for (final a
                              in (_vista!['alertas'] as List<dynamic>?) ??
                                  const [])
                            a as Map<String, dynamic>,
                        ],
                      ),
                    ),
                    _Bloque(
                      titulo: 'Resumen semanal',
                      hijo: TarjetaResumen(
                          resumen: _vista!['resumen'] as Map<String, dynamic>?),
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _error!,
                          style: tema.textTheme.bodySmall
                              ?.copyWith(color: tema.colorScheme.error),
                        ),
                      ),
                    FilledButton(
                      onPressed: _generando ? null : _generarResumen,
                      child: Text(
                          _generando ? 'Generando…' : 'Generar resumen nuevo'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Herramienta de apoyo. Los resúmenes se interpretan con criterio profesional y no son un diagnóstico.',
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
    );
  }
}

class _Bloque extends StatelessWidget {
  const _Bloque({required this.titulo, required this.hijo});

  final String titulo;
  final Widget hijo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(titulo, style: tema.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 10),
          hijo,
        ],
      ),
    );
  }
}
