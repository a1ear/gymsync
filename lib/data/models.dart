// Plain data classes for the rows the app reads. Parsing lives here so the
// screens never touch raw maps.

DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String);
double? _num(Object? v) => v == null ? null : (v as num).toDouble();

enum AppRole { member, coach, owner }

class Profile {
  Profile({
    required this.id,
    required this.gymId,
    required this.role,
    required this.username,
    required this.fullName,
    this.birthday,
    this.sex,
    this.avatarPath,
    this.deactivatedAt,
  });

  final String id;
  final String gymId;
  final AppRole role;
  final String username;
  final String fullName;
  final DateTime? birthday;
  final String? sex;
  final String? avatarPath;
  final DateTime? deactivatedAt;

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        id: j['id'] as String,
        gymId: j['gym_id'] as String,
        role: AppRole.values.byName(j['role'] as String),
        username: j['username'] as String,
        fullName: j['full_name'] as String,
        birthday: _date(j['birthday']),
        sex: j['sex'] as String?,
        avatarPath: j['avatar_path'] as String?,
        deactivatedAt: _date(j['deactivated_at']),
      );
}

class MemberDetails {
  MemberDetails({this.coachId, this.coachName, this.heightM, this.goal});

  final String? coachId;
  final String? coachName;
  final double? heightM;
  final String? goal;

  factory MemberDetails.fromJson(Map<String, dynamic> j) => MemberDetails(
        coachId: j['coach_id'] as String?,
        coachName: (j['coach'] as Map<String, dynamic>?)?['full_name'] as String?,
        heightM: _num(j['height_m']),
        goal: j['goal'] as String?,
      );
}

class Exercise {
  Exercise({required this.name, this.sets, this.reps, this.notes});

  final String name;
  final int? sets;
  final int? reps;
  final String? notes;

  factory Exercise.fromJson(Map<String, dynamic> j) => Exercise(
        name: j['name'] as String,
        sets: j['sets'] as int?,
        reps: j['reps'] as int?,
        notes: j['notes'] as String?,
      );

  String get setsReps =>
      [if (sets != null) '$sets sets', if (reps != null) '$reps reps'].join(' × ');
}

/// A workout a coach sent. [snapshot] is frozen at send time, so editing the
/// template later never changes what the member already received.
class Assignment {
  Assignment({
    required this.id,
    required this.status,
    required this.name,
    required this.exercises,
    required this.sentAt,
    this.notes,
    this.timesPerWeek,
    this.otherPartyName,
  });

  final String id;
  final String status; // pending | accepted | rejected
  final String name;
  final String? notes;
  final int? timesPerWeek;
  final List<Exercise> exercises;
  final DateTime sentAt;

  /// Coach name when a member reads it, member name when a coach reads it.
  final String? otherPartyName;

  factory Assignment.fromJson(Map<String, dynamic> j, {String? otherKey}) {
    final s = j['snapshot'] as Map<String, dynamic>;
    return Assignment(
      id: j['id'] as String,
      status: j['status'] as String,
      name: s['name'] as String,
      notes: s['notes'] as String?,
      timesPerWeek: s['times_per_week'] as int?,
      exercises: ((s['exercises'] as List?) ?? [])
          .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList(),
      sentAt: DateTime.parse(j['sent_at'] as String),
      otherPartyName: otherKey == null
          ? null
          : (j[otherKey] as Map<String, dynamic>?)?['full_name'] as String?,
    );
  }
}

class WorkoutLog {
  WorkoutLog({required this.id, required this.performedOn, this.workoutName, this.notes, this.assigned = false});

  final String id;
  final DateTime performedOn;
  final String? workoutName;
  final String? notes;

  /// From an assignment, even one this viewer can't read (an earlier coach's).
  final bool assigned;

  factory WorkoutLog.fromJson(Map<String, dynamic> j) {
    final a = j['assignment'] as Map<String, dynamic>?;
    return WorkoutLog(
      id: j['id'] as String,
      performedOn: DateTime.parse(j['performed_on'] as String),
      workoutName: (a?['snapshot'] as Map<String, dynamic>?)?['name'] as String?,
      notes: j['notes'] as String?,
      assigned: j['assignment_id'] != null,
    );
  }

  String get title => workoutName ?? (assigned ? 'Assigned workout' : 'Free workout');
}

class Measurement {
  Measurement({required this.id, required this.measuredOn, required this.weightKg});

  final String id;
  final DateTime measuredOn;
  final double weightKg;

  factory Measurement.fromJson(Map<String, dynamic> j) => Measurement(
        id: j['id'] as String,
        measuredOn: DateTime.parse(j['measured_on'] as String),
        weightKg: _num(j['weight_kg'])!,
      );
}

class FeedbackItem {
  FeedbackItem({required this.id, required this.message, required this.createdAt, this.coachName, this.workoutName});

  final String id;
  final String message;
  final DateTime createdAt;
  final String? coachName;
  final String? workoutName;

  factory FeedbackItem.fromJson(Map<String, dynamic> j) {
    final log = j['workout_log'] as Map<String, dynamic>?;
    final a = log?['assignment'] as Map<String, dynamic>?;
    return FeedbackItem(
      id: j['id'] as String,
      message: j['message'] as String,
      createdAt: DateTime.parse(j['created_at'] as String),
      coachName: (j['coach'] as Map<String, dynamic>?)?['full_name'] as String?,
      workoutName: (a?['snapshot'] as Map<String, dynamic>?)?['name'] as String?,
    );
  }
}

class AppNotification {
  AppNotification({required this.id, required this.title, required this.createdAt, this.body, this.readAt});

  final String id;
  final String title;
  final String? body;
  final DateTime createdAt;
  final DateTime? readAt;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        title: j['title'] as String,
        body: j['body'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
        readAt: _date(j['read_at']),
      );
}

class TemplateExercise {
  TemplateExercise({required this.name, this.sets, this.reps, this.notes});

  String name;
  int? sets;
  int? reps;
  String? notes;
}

class WorkoutTemplate {
  WorkoutTemplate({required this.id, required this.name, required this.exercises, this.notes, this.timesPerWeek});

  final String id;
  final String name;
  final String? notes;
  final int? timesPerWeek;
  final List<Exercise> exercises;

  factory WorkoutTemplate.fromJson(Map<String, dynamic> j) {
    final ex = ((j['template_exercises'] as List?) ?? [])
        .cast<Map<String, dynamic>>()
      ..sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));
    return WorkoutTemplate(
      id: j['id'] as String,
      name: j['name'] as String,
      notes: j['notes'] as String?,
      timesPerWeek: j['times_per_week'] as int?,
      exercises: ex.map(Exercise.fromJson).toList(),
    );
  }
}

/// A member as their coach sees them.
class CoachedMember {
  CoachedMember({required this.id, required this.fullName, required this.username, this.goal, this.heightM, this.avatarPath});

  final String id;
  final String fullName;
  final String username;
  final String? goal;
  final double? heightM;
  final String? avatarPath;

  factory CoachedMember.fromJson(Map<String, dynamic> j) {
    final p = j['member'] as Map<String, dynamic>;
    return CoachedMember(
      id: p['id'] as String,
      fullName: p['full_name'] as String,
      username: p['username'] as String,
      avatarPath: p['avatar_path'] as String?,
      goal: j['goal'] as String?,
      heightM: _num(j['height_m']),
    );
  }
}
