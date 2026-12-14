import 'package:flutter_test/flutter_test.dart';
import 'package:gymsync/data/models.dart';

void main() {
  test('assignment reads the frozen snapshot, not the live template', () {
    final a = Assignment.fromJson({
      'id': 'e1',
      'status': 'pending',
      'sent_at': '2026-12-14T02:00:00Z',
      'snapshot': {
        'name': 'Leg day',
        'notes': null,
        'times_per_week': 2,
        'exercises': [
          {'position': 1, 'name': 'Squat', 'sets': 5, 'reps': 5, 'notes': null},
          {'position': 2, 'name': 'Plank', 'sets': null, 'reps': null, 'notes': '60s'},
        ],
      },
      'coach': {'full_name': 'Marco Reyes'},
    }, otherKey: 'coach');

    expect(a.name, 'Leg day');
    expect(a.otherPartyName, 'Marco Reyes');
    expect(a.exercises.map((e) => e.name), ['Squat', 'Plank']);
    expect(a.exercises.first.setsReps, '5 sets × 5 reps');
    expect(a.exercises.last.setsReps, '');
  });

  test('a log without an assignment is a free workout', () {
    final log = WorkoutLog.fromJson({'id': 'l1', 'performed_on': '2026-12-14', 'notes': null, 'assignment': null});
    expect(log.title, 'Free workout');
    expect(log.performedOn, DateTime(2026, 12, 14));
  });

  test('template exercises are ordered by position', () {
    final t = WorkoutTemplate.fromJson({
      'id': 't1',
      'name': 'Push',
      'notes': null,
      'times_per_week': null,
      'template_exercises': [
        {'position': 2, 'name': 'Dips', 'sets': 3, 'reps': 10, 'notes': null},
        {'position': 1, 'name': 'Bench', 'sets': 3, 'reps': 8, 'notes': null},
      ],
    });
    expect(t.exercises.map((e) => e.name), ['Bench', 'Dips']);
  });

  test('numeric columns arrive as int or double and both parse', () {
    expect(Measurement.fromJson({'id': 'm', 'measured_on': '2026-12-01', 'weight_kg': 58}).weightKg, 58.0);
    expect(Measurement.fromJson({'id': 'm', 'measured_on': '2026-12-01', 'weight_kg': 58.4}).weightKg, 58.4);
  });

  test('profile role maps from the database enum', () {
    final p = Profile.fromJson({
      'id': 'u',
      'gym_id': 'g',
      'role': 'coach',
      'username': 'marco',
      'full_name': 'Marco Reyes',
      'birthday': null,
      'sex': null,
      'avatar_path': null,
      'deactivated_at': null,
    });
    expect(p.role, AppRole.coach);
  });

  test('log from an assignment the viewer cannot read is still assigned', () {
    final log = WorkoutLog.fromJson({
      'id': 'l1',
      'performed_on': '2026-12-01',
      'notes': null,
      'assignment_id': 'a-from-old-coach',
      'assignment': null,
    });
    expect(log.title, 'Assigned workout');
  });
}
