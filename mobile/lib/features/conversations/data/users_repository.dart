import '../../../core/network/nexus_api_client.dart';

/// Authenticated directory access. Search is intentionally username-prefix
/// based because that is the contract implemented by the NestJS API.
class UsersRepository {
  UsersRepository(this._api);
  final NexusApiClient _api;

  Future<List<Map<String, dynamic>>> search(String query) async {
    final normalized = query.trim();
    if (normalized.length < 2) return const [];
    final response = await _api.dio.get('/users/search', queryParameters: {'q': normalized});
    final data = response.data;
    if (data is! List) return const [];
    return data.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
  }

  Future<Map<String, dynamic>> me() async {
    final response = await _api.dio.get('/users/me');
    return Map<String, dynamic>.from(response.data as Map);
  }
}
