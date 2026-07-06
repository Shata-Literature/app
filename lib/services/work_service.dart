import 'api_client.dart';
import '../models/work.dart';

class WorkService {
  final ApiClient _client;
  WorkService(this._client);

  Future<Map<String, dynamic>> list({int page = 1, String? keyword, String? category, String? sort}) async {
    final params = <String, dynamic>{'page': page, 'page_size': 20};
    if (keyword != null && keyword.isNotEmpty) params['keyword'] = keyword;
    if (category != null) params['category'] = category;
    if (sort != null) params['sort'] = sort;
    final res = await _client.dio.get('/works', queryParameters: params);
    final data = res.data['data'];
    return {
      'list': (data['list'] as List).map((j) => Work.fromJson(j)).toList(),
      'pagination': data['pagination'],
    };
  }

  Future<Work> detail(int id) async {
    final res = await _client.dio.get('/works/$id');
    return Work.fromJson(res.data['data']);
  }

  Future<List<Map<String, dynamic>>> members(int workId) async {
    final res = await _client.dio.get('/works/$workId/members');
    return List<Map<String, dynamic>>.from(res.data['data']);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final res = await _client.dio.post('/works', data: data);
    return res.data['data'];
  }

  Future<void> delete(int id) async {
    await _client.dio.delete('/works/$id');
  }

  Future<void> apply(int workId) async {
    await _client.dio.post('/works/$workId/members/apply');
  }

  Future<List<Work>> listMyMemberWorks() async {
    final res = await _client.dio.get('/user/works', queryParameters: {'page_size': 50});
    return (res.data['data']['list'] as List).map((j) => Work.fromJson(j)).toList();
  }
}
