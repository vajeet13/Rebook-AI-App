/// Normalizes backend lists that may be a raw JSON array, `{ items: [...] }`,
/// `{ clients: [...] }`, or similar wrapped shapes after `{ success, data }` unwrap.
List<Map<String, dynamic>> mapListFrom(dynamic data) {
  if (data is List) {
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
  if (data is Map) {
    final m = Map<String, dynamic>.from(data);
    for (final key in const [
      'items',
      'clients',
      'appointments',
      'results',
    ]) {
      final v = m[key];
      if (v is List) {
        return v.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    }
  }
  return [];
}

Map<String, dynamic> mapFrom(dynamic data) =>
    Map<String, dynamic>.from(data as Map);
