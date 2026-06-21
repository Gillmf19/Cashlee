import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movimiento.dart';

/// Centralized HTTP client for the MockAPI `movimientos` resource.
class ApiService {
  static const String _baseUrl =
      'https://6a36e2e7766b831960f9922c.mockapi.io/cashlee/movimientos';

  /// Fetches all movements from `GET /movimientos`.
  Future<List<Movimiento>> getMovimientos() async {
    final response = await http.get(Uri.parse(_baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Movimiento.fromJson(e)).toList();
    }
    throw Exception('Error al obtener movimientos (${response.statusCode})');
  }

  /// Fetches one movement by id from `GET /movimientos/{id}`.
  Future<Movimiento> getMovimientoById(String id) async {
    final response = await http.get(Uri.parse('$_baseUrl/$id'));
    if (response.statusCode == 200) {
      return Movimiento.fromJson(jsonDecode(response.body));
    }
    throw Exception('Movimiento no encontrado (${response.statusCode})');
  }

  /// Creates a movement with `POST /movimientos`.
  Future<Movimiento> createMovimiento(Movimiento movimiento) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(movimiento.toJson()),
    );
    if (response.statusCode == 201) {
      return Movimiento.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al crear movimiento (${response.statusCode})');
  }

  /// Replaces an existing movement with `PUT /movimientos/{id}`.
  Future<Movimiento> updateMovimiento(String id, Movimiento movimiento) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(movimiento.toJson()),
    );
    if (response.statusCode == 200) {
      return Movimiento.fromJson(jsonDecode(response.body));
    }
    throw Exception('Error al actualizar movimiento (${response.statusCode})');
  }

  /// Deletes a movement with `DELETE /movimientos/{id}`.
  Future<void> deleteMovimiento(String id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Error al eliminar movimiento (${response.statusCode})');
    }
  }
}
