import '../../../core/network/api_client.dart';
import '../../learner/data/learner_models.dart';
import 'sync_models.dart';

/// Progress upload and the caregiver progress view.
class SyncRepository {
  final ApiClient _api;
  SyncRepository(this._api);

  /// Uploads queued lesson results. Safe to repeat: the server ignores attempts it has.
  Future<SyncResult> sync(String childId, List<OutboxEvent> events) async {
    final res = await _api.post('/api/children/$childId/sync', body: {
      'events': [for (final e in events) {'id': e.id, 'type': e.type, 'payload': _payload(e.payload)}],
    });
    return SyncResult.fromJson(res.dataMap);
  }

  Future<ProgressResponse> progress(String childId) async =>
      ProgressResponse.fromJson((await _api.get('/api/children/$childId/progress')).dataMap);

  /// Only the fields the server reads. The server works out the outcome itself.
  Map<String, dynamic> _payload(Map<String, dynamic> attempt) => {
        'id': attempt['id'],
        'lessonId': attempt['lessonId'],
        'startedAt': attempt['startedAt'],
        'finishedAt': attempt['finishedAt'],
        'steps': [
          for (final s in (attempt['steps'] as List))
            {
              'stepId': (s as Map)['stepId'],
              'items': s['items'],
              'errors': s['errors'],
              'hints': s['hints'],
            },
        ],
      };
}
