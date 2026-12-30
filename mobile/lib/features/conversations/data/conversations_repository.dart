import '../../../core/network/nexus_api_client.dart';

class ConversationsRepository {
  ConversationsRepository(this._api);
  final NexusApiClient _api;
  Future<List<Map<String, dynamic>>> list({int limit = 30}) async {
    final response = await _api.dio.get('/conversations', queryParameters: {'limit': limit});
    final data = response.data;
    if (data is List) return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    if (data is Map && data['items'] is List) return (data['items'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    return const [];
  }
  Future<Map<String, dynamic>> createDirect(String peerUserId) async => Map<String, dynamic>.from((await _api.dio.post('/conversations/direct', data: {'peerUserId': peerUserId})).data as Map);
  Future<Map<String, dynamic>> sendMessage(String conversationId, {required String clientMessageId, required String ciphertextBase64}) async => Map<String, dynamic>.from((await _api.dio.post('/conversations/$conversationId/messages', data: {'clientMessageId': clientMessageId, 'ciphertextBase64': ciphertextBase64, 'protocolVersion': 1, 'kind': 'TEXT'})).data as Map);
  Future<List<Map<String, dynamic>>> messages(String conversationId, {int limit = 50, int? afterSequence}) async {
    final response = await _api.dio.get('/conversations/$conversationId/messages', queryParameters: {'limit': limit, if (afterSequence != null) 'afterSequence': afterSequence});
    final data = response.data;
    if (data is List) return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    if (data is Map && data['items'] is List) return (data['items'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    return const [];
  }
}
