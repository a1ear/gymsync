import 'common_repository.dart';
import 'models.dart';

/// Everything a coach reads and writes. RLS limits a coach to their own
/// templates and to members the owner assigned to them.
class CoachRepository {
  Future<String?> specialty() async {
    final row = await db.from('coach_details').select('specialty').eq('coach_id', myId).maybeSingle();
    return row?['specialty'] as String?;
  }

  Future<void> updateSpecialty(String value) => db
      .from('coach_details')
      .update({'specialty': value.trim().isEmpty ? null : value.trim()}).eq('coach_id', myId);

  Future<List<CoachedMember>> members() async {
    final rows = await db
        .from('member_details')
        .select('goal, height_m, member:profiles!member_details_member_id_fkey(id, full_name, username, avatar_path)')
        .eq('coach_id', myId);
    final list = rows.map(CoachedMember.fromJson).toList()
      ..sort((a, b) => a.fullName.compareTo(b.fullName));
    return list;
  }

  Future<List<WorkoutTemplate>> templates() async {
    final rows = await db
        .from('workout_templates')
        .select('id, name, notes, times_per_week, template_exercises(position, name, sets, reps, notes)')
        .eq('coach_id', myId)
        .order('updated_at', ascending: false);
    return rows.map(WorkoutTemplate.fromJson).toList();
  }

  /// Creates the template, then its exercises. If the exercises fail, the
  /// empty template is removed so no half-saved template is left behind.
  Future<void> createTemplate({
    required String name,
    String? notes,
    int? timesPerWeek,
    required List<TemplateExercise> exercises,
  }) async {
    final t = await db
        .from('workout_templates')
        .insert({
          'coach_id': myId,
          'name': name.trim(),
          'notes': (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
          'times_per_week': timesPerWeek,
        })
        .select('id')
        .single();
    final id = t['id'] as String;
    try {
      await db.from('template_exercises').insert([
        for (var i = 0; i < exercises.length; i++)
          {
            'template_id': id,
            'position': i + 1,
            'name': exercises[i].name.trim(),
            'sets': exercises[i].sets,
            'reps': exercises[i].reps,
            'notes': exercises[i].notes,
          },
      ]);
    } catch (_) {
      await db.from('workout_templates').delete().eq('id', id);
      rethrow;
    }
  }

  /// Sent workouts keep their own snapshot, so deleting a template is safe.
  Future<void> deleteTemplate(String id) => db.from('workout_templates').delete().eq('id', id);

  Future<void> sendTemplate(String templateId, String memberId) =>
      db.rpc('send_template', params: {'p_template': templateId, 'p_member': memberId});

  Future<List<Assignment>> sentAssignments() async {
    final rows = await db
        .from('workout_assignments')
        .select('id, status, snapshot, sent_at, member:profiles!workout_assignments_member_id_fkey(full_name)')
        .eq('coach_id', myId)
        .order('sent_at', ascending: false)
        .limit(50);
    return rows.map((r) => Assignment.fromJson(r, otherKey: 'member')).toList();
  }

  Future<void> sendFeedback({required String memberId, String? workoutLogId, required String message}) =>
      db.from('feedback').insert({
        'coach_id': myId,
        'member_id': memberId,
        'workout_log_id': workoutLogId,
        'message': message.trim(),
      });
}
