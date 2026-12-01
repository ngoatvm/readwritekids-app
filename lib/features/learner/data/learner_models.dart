import '../../lessons/data/lesson_models.dart';

/// Child profile. Nickname only (data minimisation).
class ChildProfile {
  final String id;
  final String nickname;
  final String avatar;
  final String ageBand; // '3-4' | '5-6' | '7-9'
  final String startLevel; // 'letters-new' | 'letters-some'

  const ChildProfile({
    required this.id,
    required this.nickname,
    required this.avatar,
    required this.ageBand,
    required this.startLevel,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nickname': nickname,
        'avatar': avatar,
        'ageBand': ageBand,
        'startLevel': startLevel,
      };

  factory ChildProfile.fromJson(Map<String, dynamic> j) => ChildProfile(
        id: j['id'] as String,
        nickname: j['nickname'] as String,
        avatar: j['avatar'] as String,
        ageBand: j['ageBand'] as String,
        startLevel: j['startLevel'] as String,
      );
}

/// Caregiver consent record.
class Consent {
  final DateTime at;
  final String version;
  const Consent({required this.at, required this.version});

  Map<String, dynamic> toJson() => {'at': at.toIso8601String(), 'version': version};

  factory Consent.fromJson(Map<String, dynamic> j) => Consent(
        at: DateTime.parse(j['at'] as String),
        version: j['version'] as String,
      );
}

/// A result waiting to be synced. [id] is the server-side idempotency key.
class OutboxEvent {
  final String id;
  final String type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final bool synced;

  const OutboxEvent({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.synced = false,
  });

  OutboxEvent markSynced() => OutboxEvent(
        id: id,
        type: type,
        payload: payload,
        createdAt: createdAt,
        synced: true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'payload': payload,
        'createdAt': createdAt.toIso8601String(),
        'synced': synced,
      };

  factory OutboxEvent.fromJson(Map<String, dynamic> j) => OutboxEvent(
        id: j['id'] as String,
        type: j['type'] as String,
        payload: Map<String, dynamic>.from(j['payload'] as Map),
        createdAt: DateTime.parse(j['createdAt'] as String),
        synced: j['synced'] as bool,
      );
}

/// One consent record from the server.
class ConsentRecord {
  final String id;
  final String version;
  final DateTime acceptedAt;
  final DateTime? revokedAt;

  const ConsentRecord({required this.id, required this.version, required this.acceptedAt, this.revokedAt});

  factory ConsentRecord.fromJson(Map<String, dynamic> j) => ConsentRecord(
        id: j['id'] as String,
        version: j['version'] as String,
        acceptedAt: DateTime.parse(j['acceptedAt'] as String),
        revokedAt: j['revokedAt'] == null ? null : DateTime.parse(j['revokedAt'] as String),
      );
}

/// Consent as the server sees it: the notice version in force and what was accepted.
class ConsentStatus {
  final String currentVersion;
  final bool hasCurrentConsent;
  final List<ConsentRecord> records;

  const ConsentStatus({required this.currentVersion, required this.hasCurrentConsent, required this.records});

  factory ConsentStatus.fromJson(Map<String, dynamic> j) => ConsentStatus(
        currentVersion: j['currentVersion'] as String,
        hasCurrentConsent: j['hasCurrentConsent'] == true,
        records: (j['consents'] as List? ?? [])
            .map((e) => ConsentRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  /// The active (not withdrawn) record for the version in force.
  ConsentRecord? get activeCurrent {
    for (final r in records) {
      if (r.version == currentVersion && r.revokedAt == null) return r;
    }
    return null;
  }
}

/// A child's results parked on this device while another child is the active learner.
class ChildData {
  final List<LessonAttempt> attempts;
  final Map<String, SkillState> skills;
  const ChildData({this.attempts = const [], this.skills = const {}});
}

/// A caregiver account can have up to this many children.
const kMaxChildren = 6;

/// Whether stored data has been read yet. The router shows a splash while [unknown].
enum LearnerStatus { unknown, ready }

/// Everything the app remembers about the child on this device. It is a cache: the server
/// holds the master copy, and lessons keep working when there is no connection.
class LearnerState {
  final LearnerStatus status;

  /// Caregiver account these records belong to. A different caregiver signing in on this
  /// device starts clean, so one family never sees another's data.
  final String? ownerId;
  final Consent? consent;
  /// The child who is learning now.
  final ChildProfile? child;

  /// Every child on the account, as last seen from the server.
  final List<ChildProfile> children;

  /// Results for the active child. Other children's are parked in [perChild].
  final List<LessonAttempt> attempts;
  final Map<String, SkillState> skills;
  final Map<String, ChildData> perChild;

  /// Unsent results for any child. Each event's payload carries its child's id.
  final List<OutboxEvent> outbox;
  final bool muted;

  const LearnerState({
    required this.status,
    this.ownerId,
    this.consent,
    this.child,
    this.children = const [],
    this.attempts = const [],
    this.skills = const {},
    this.perChild = const {},
    this.outbox = const [],
    this.muted = false,
  });

  const LearnerState.unknown() : this(status: LearnerStatus.unknown);
  const LearnerState.empty() : this(status: LearnerStatus.ready);

  bool get onboarded => consent != null && child != null;

  bool get letterADone => attempts.any((a) => a.lessonId == 'letter-a');

  Outcome? get letterAOutcome {
    for (final a in attempts.reversed) {
      if (a.lessonId == 'letter-a') return a.outcome;
    }
    return null;
  }

  int get pendingSync => outbox.where((e) => !e.synced).length;

  LearnerState copyWith({
    String? ownerId,
    Consent? consent,
    bool clearConsent = false,
    ChildProfile? child,
    bool clearChild = false,
    List<ChildProfile>? children,
    List<LessonAttempt>? attempts,
    Map<String, SkillState>? skills,
    Map<String, ChildData>? perChild,
    List<OutboxEvent>? outbox,
    bool? muted,
  }) =>
      LearnerState(
        status: LearnerStatus.ready,
        ownerId: ownerId ?? this.ownerId,
        consent: clearConsent ? null : (consent ?? this.consent),
        child: clearChild ? null : (child ?? this.child),
        children: children ?? this.children,
        attempts: attempts ?? this.attempts,
        skills: skills ?? this.skills,
        perChild: perChild ?? this.perChild,
        outbox: outbox ?? this.outbox,
        muted: muted ?? this.muted,
      );

  /// Clears the active child's results and profile. Keeps the account's other children,
  /// unsent results, owner, consent and sound setting.
  LearnerState withoutActiveChild() => LearnerState(
        status: LearnerStatus.ready,
        ownerId: ownerId,
        consent: consent,
        children: children,
        perChild: perChild,
        outbox: outbox,
        muted: muted,
      );

  bool hasUnsent(String childId) => outbox.any((e) => !e.synced && e.payload['childId'] == childId);
}
