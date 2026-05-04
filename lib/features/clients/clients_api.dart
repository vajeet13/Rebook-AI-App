import '../../core/api_client.dart';
import '../../core/json_helpers.dart';

class ClientsApi {
  ClientsApi(this._c);

  final ApiClient _c;

  Future<Map<String, dynamic>> create({
    required String firstName,
    required String lastName,
    required String phone,
    String? email,
    String? notes,
  }) async {
    final raw = await _c.post(
      'clients',
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        if (email != null && email.isNotEmpty) 'email': email,
        if (notes != null) 'notes': notes,
      },
    );
    return mapFrom(raw);
  }

  Future<List<Map<String, dynamic>>> list() async {
    final raw = await _c.get('clients');
    return mapListFrom(raw);
  }
}
