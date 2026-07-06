import 'api_client.dart';
import '../models/material.dart';

class MaterialService {
  final ApiClient _client;
  MaterialService(this._client);

  Future<Map<String, dynamic>> list(int workId, {int page = 1, String? type, String? status}) async {
    final params = <String, dynamic>{'page': page, 'page_size': 20};
    if (type != null) params['type'] = type;
    if (status != null) params['status'] = status;
    final res = await _client.dio.get('/works/$workId/materials', queryParameters: params);
    final data = res.data['data'];
    return {
      'list': (data['list'] as List).map((j) => MaterialItem.fromJson(j)).toList(),
      'pagination': data['pagination'],
    };
  }

  Future<List<MaterialItem>> search(int workId, String query, {String? type}) async {
    final params = <String, dynamic>{'q': query, 'scope': 'published_or_own'};
    if (type != null) params['type'] = type;
    final res = await _client.dio.get('/works/$workId/materials/search', queryParameters: params);
    return (res.data['data'] as List).map((j) => MaterialItem.fromJson(j)).toList();
  }

  Future<MaterialItem> detail(int workId, int materialId) async {
    final res = await _client.dio.get('/works/$workId/materials/$materialId');
    return MaterialItem.fromJson(res.data['data']);
  }

  Future<Map<String, dynamic>> create(int workId, Map<String, dynamic> data) async {
    final res = await _client.dio.post('/works/$workId/materials', data: data);
    return res.data['data'];
  }

  Future<List<Map<String, dynamic>>> listTimelines(int workId) async {
    final res = await _client.dio.get('/works/$workId/timelines');
    return List<Map<String, dynamic>>.from(res.data['data']);
  }

  Future<List<Map<String, dynamic>>> listAnchors(int workId) async {
    final res = await _client.dio.get('/works/$workId/anchors');
    return List<Map<String, dynamic>>.from(res.data['data']);
  }
}
