import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/task_model.dart';

class ApiService {
  static const String _baseUrl = 'https://api.dev.kpi-drive.ru';
  static const String _bearerToken = '5c3964b8e3ee4755f2cc0febb851e2f8';
  static const String _authUserId = '40';
  static const String _periodStart = '2026-04-01';
  static const String _periodEnd = '2026-09-30';
  static const String _periodKey = 'month';

  Future<List<TaskModel>> fetchTasks() async {
    final url = Uri.parse('$_baseUrl/_api/indicators/get_mo_indicators');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_bearerToken',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          "period_start": _periodStart,
          "period_end": _periodEnd,
          "period_key": _periodKey,
          "requested_mo_id": "42",
          "behaviour_key": "task,kpi_task",
          "with_result": "false",
          "response_fields": "name,indicator_to_mo_id,parent_id,order",
          "auth_user_id": _authUserId,
        },
      );
      if (response.statusCode == 200) {
        final dynamic decoded = json.decode(response.body);
        final List<dynamic> data = decoded["DATA"]["rows"] ?? [];
        return data.map((json) => TaskModel.fromJson(json)).toList();
      } else {
        throw Exception('Ошибка сервера: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }

  Future<bool> saveTaskField({
    required int indicatorToMoId,
    required String fieldName,
    required String fieldValue,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/_api/indicators/save_indicator_instance_field',
    );

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $_bearerToken',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'period_start': _periodStart,
          'period_end': _periodEnd,
          'period_key': _periodKey,
          'indicator_to_mo_id': indicatorToMoId.toString(),
          'field_name': fieldName,
          'field_value': fieldValue,
          'auth_user_id': _authUserId,
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Ошибка сохранения: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Ошибка сети: $e');
    }
  }
}
