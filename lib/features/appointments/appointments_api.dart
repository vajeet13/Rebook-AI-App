import '../../core/api_client.dart';
import '../../core/json_helpers.dart';

class AppointmentsApi {
  AppointmentsApi(this._c);

  final ApiClient _c;

  Future<Map<String, dynamic>> create({
    required String clientId,
    required String startsAtIso,
    required String endsAtIso,
    required String serviceId,
    required String resourceId,
  }) async {
    final raw = await _c.post(
      'appointments',
      body: {
        'clientId': clientId,
        'startsAt': startsAtIso,
        'endsAt': endsAtIso,
        'serviceId': serviceId,
        'resourceId': resourceId,
      },
    );
    return mapFrom(raw);
  }

  Future<List<Map<String, dynamic>>> list({String? status, int? limit}) async {
    final q = <String, String>{};
    if (status != null && status.isNotEmpty) q['status'] = status;
    if (limit != null) q['limit'] = '$limit';

    final raw = await _c.get(
      'appointments',
      query: q.isEmpty ? null : q,
    );
    return mapListFrom(raw);
  }

  Future<Map<String, dynamic>> complete(String appointmentId) async {
    final raw = await _c.patch(
      'appointments/$appointmentId/complete',
      body: {},
    );
    if (raw is Map) return mapFrom(raw);
    return {};
  }

  Future<Map<String, dynamic>> reschedule({
    required String appointmentId,
    required String startsAtIso,
    required String endsAtIso,
  }) async {
    final raw = await _c.patch(
      'appointments/$appointmentId',
      body: {'startsAt': startsAtIso, 'endsAt': endsAtIso},
    );
    return mapFrom(raw);
  }
}
