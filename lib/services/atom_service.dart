import 'api_client.dart';
import '../models/atom.dart';

class AtomService {
  final ApiClient _client;
  AtomService(this._client);

  Future<Map<String, dynamic>> list(int workId, {int page = 1, String? keyword}) async {
    final params = <String, dynamic>{'page': page, 'page_size': 20};
    if (keyword != null && keyword.isNotEmpty) params['keyword'] = keyword;
    final res = await _client.dio.get('/works/$workId/atoms', queryParameters: params);
    final data = res.data['data'];
    return {
      'list': (data['list'] as List).map((j) => NarrativeAtom.fromJson(j)).toList(),
      'pagination': data['pagination'],
    };
  }

  Future<NarrativeAtom> detail(int workId, int atomId) async {
    final res = await _client.dio.get('/works/$workId/atoms/$atomId');
    return NarrativeAtom.fromJson(res.data['data']);
  }

  Future<Map<String, dynamic>> submit(int workId, Map<String, dynamic> data) async {
    final res = await _client.dio.post('/works/$workId/atoms', data: data);
    return res.data['data'];
  }

  Future<Map<String, dynamic>> listMy({int page = 1, int? workId, String? status}) async {
    final params = <String, dynamic>{'page': page, 'page_size': 20};
    if (workId != null) params['work_id'] = workId;
    if (status != null) params['status'] = status;
    final res = await _client.dio.get('/user/atoms', queryParameters: params);
    final data = res.data['data'];
    return {
      'list': (data['list'] as List).map((j) => NarrativeAtom.fromJson(j)).toList(),
      'pagination': data['pagination'],
    };
  }

  Future<NarrativeAtom> getMy(int id) async {
    final res = await _client.dio.get('/user/atoms/$id');
    return NarrativeAtom.fromJson(res.data['data']);
  }

  Future<void> deleteMy(int id) async {
    await _client.dio.delete('/user/atoms/$id');
  }

  Future<Map<String, dynamic>> resubmit(int id, Map<String, dynamic> data) async {
    final res = await _client.dio.post('/user/atoms/$id/resubmit', data: data);
    return res.data['data'];
  }

  Future<List> listInvitations({String? status = 'pending'}) async {
    final res = await _client.dio.get('/user/invitations', queryParameters: {'status': status});
    return res.data['data'];
  }

  Future<void> acceptInvitation(int id) async {
    await _client.dio.put('/user/invitations/$id/accept');
  }

  Future<void> rejectInvitation(int id, {String? reason}) async {
    await _client.dio.put('/user/invitations/$id/reject', data: {'reason': reason});
  }
}
