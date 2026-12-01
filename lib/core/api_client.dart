import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_simulado.dart';
import 'config.dart';

/// Error devuelto por el backend, con su código HTTP y el campo `detail`.
class ApiException implements Exception {
  ApiException(this.codigo, this.mensaje);

  final int codigo;
  final String mensaje;

  @override
  String toString() => 'ApiException($codigo): $mensaje';
}

/// Texto para la persona cuando una petición falla: el detalle del backend o
/// un aviso de conexión, nunca un error técnico.
String mensajeDeError(Object error) => error is ApiException
    ? error.mensaje
    : 'No hay conexión con Holo. Intenta de nuevo.';

/// Único punto de comunicación con el backend.
///
/// El contrato de cada endpoint está documentado en la carpeta `odds/` del
/// repositorio del backend.
abstract class ApiClient {
  factory ApiClient({required String usuarioId, http.Client? cliente}) {
    if (Config.usarSimulacion) {
      return ApiSimulado(usuarioId: usuarioId);
    }
    return _ApiHttp(usuarioId: usuarioId, cliente: cliente);
  }

  String get usuarioId;

  Future<dynamic> get(String ruta);

  Future<dynamic> post(String ruta, [Map<String, dynamic>? cuerpo]);
}

class _ApiHttp implements ApiClient {
  _ApiHttp({required this.usuarioId, http.Client? cliente})
      : _cliente = cliente ?? http.Client();

  @override
  final String usuarioId;
  final http.Client _cliente;

  Map<String, String> get _cabeceras => {
        'Content-Type': 'application/json',
        'X-Usuario-Id': usuarioId,
      };

  Uri _uri(String ruta) => Uri.parse('${Config.apiBaseUrl}$ruta');

  @override
  Future<dynamic> get(String ruta) async {
    final respuesta = await _cliente.get(_uri(ruta), headers: _cabeceras);
    return _procesar(respuesta);
  }

  @override
  Future<dynamic> post(String ruta, [Map<String, dynamic>? cuerpo]) async {
    final respuesta = await _cliente.post(
      _uri(ruta),
      headers: _cabeceras,
      body: jsonEncode(cuerpo ?? <String, dynamic>{}),
    );
    return _procesar(respuesta);
  }

  dynamic _procesar(http.Response respuesta) {
    final texto = utf8.decode(respuesta.bodyBytes);
    final dynamic datos = texto.isEmpty ? null : jsonDecode(texto);
    if (respuesta.statusCode >= 200 && respuesta.statusCode < 300) {
      return datos;
    }
    // Formato único del backend (BE-14): {"error": {"codigo": ..., "mensaje": ...}}.
    final error = datos is Map ? datos['error'] : null;
    final detalle = error is Map && error['mensaje'] != null
        ? error['mensaje'].toString()
        : 'Error inesperado';
    throw ApiException(respuesta.statusCode, detalle);
  }
}
