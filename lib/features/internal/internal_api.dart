import '../../core/api_client.dart';

/// Optional dashboard calls (same Bearer as Postman); may return 403.
class InternalApi {
  InternalApi(this._c);

  final ApiClient _c;

  Future<dynamic> triggerConfirmationCalls() async {
    return _c.post('internal/trigger-confirmation-calls');
  }

  Future<dynamic> triggerBolnaCall(String appointmentId) async {
    return _c.post('internal/trigger-bolna-call/$appointmentId', body: <String, dynamic>{});
  }

  Future<dynamic> bolnaExecution(String appointmentId) async {
    return _c.get('internal/bolna-executions/$appointmentId');
  }
}
