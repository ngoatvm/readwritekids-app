import '../../../core/network/api_client.dart';
import 'learner_models.dart';

/// Server calls for consent and child profiles.
class LearnerRemoteRepository {
  final ApiClient _api;
  LearnerRemoteRepository(this._api);

  Future<ConsentStatus> consentStatus() async =>
      ConsentStatus.fromJson((await _api.get('/api/consents')).dataMap);

  Future<void> acceptConsent(String version) =>
      _api.post('/api/consents', body: {'type': 'CHILD_DATA', 'version': version});

  Future<void> revokeConsent(String consentId) => _api.post('/api/consents/$consentId/revoke', body: {});

  Future<List<ChildProfile>> children() async =>
      (await _api.get('/api/children')).dataList.map((e) => _child(Map<String, dynamic>.from(e as Map))).toList();

  Future<ChildProfile> createChild({
    required String nickname,
    required String avatar,
    required String ageBand,
    required String startLevel,
  }) async {
    final res = await _api.post('/api/children', body: {
      'nickname': nickname,
      'avatar': avatar,
      'ageBand': ageBand,
      'startLevel': startLevel,
    });
    return _child(res.dataMap);
  }

  Future<void> deleteChild(String id) => _api.delete('/api/children/$id');

  ChildProfile _child(Map<String, dynamic> j) => ChildProfile(
        id: j['id'] as String,
        nickname: j['nickname'] as String,
        avatar: j['avatar'] as String,
        ageBand: j['ageBand'] as String,
        startLevel: (j['startLevel'] ?? 'letters-new') as String,
      );
}
