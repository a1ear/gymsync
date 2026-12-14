import 'package:supabase_flutter/supabase_flutter.dart';

import 'common_repository.dart';
import 'models.dart';

/// Everything a member reads and writes. Every query filters to the signed-in
/// member for speed and clarity, but RLS is what actually enforces it.
class MemberRepository {
  static const _logSelect = 'id, performed_on, notes, assignment_id, assignment:workout_assignments(snapshot)';

  Future<MemberDetails> details() async {
    final row = await db
        .from('member_details')
        .select('coach_id, height_m, goal, coach:profiles!member_details_coach_id_fkey(full_name)')
        .eq('member_id', myId)
        .single();
    return MemberDetails.fromJson(row);
  }

  Future<void> updateGoal(String goal) =>
      db.from('member_details').update({'goal': goal.trim().isEmpty ? null : goal.trim()}).eq('member_id', myId);

  Future<List<Assignment>> assignments() async {
    final rows = await db
        .from('workout_assignments')
        .select('id, status, snapshot, sent_at, coach:profiles!workout_assignments_coach_id_fkey(full_name)')
        .eq('member_id', myId)
        .neq('status', 'rejected')
        .order('sent_at', ascending: false);
    return rows.map((r) => Assignment.fromJson(r, otherKey: 'coach')).toList();
  }

  /// Accept or reject a pending workout. RLS allows this once, while pending.
  /// RLS skips rows it won't allow instead of erroring, so check one changed.
  Future<void> answer(String assignmentId, {required bool accept}) async {
    final rows = await db
        .from('workout_assignments')
        .update({'status': accept ? 'accepted' : 'rejected'})
        .eq('id', assignmentId)
        .select('id');
    if (rows.isEmpty) {
      throw const PostgrestException(message: 'This workout was already answered.');
    }
  }

  /// One row per workout done. The date defaults to today in the gym's timezone.
  Future<void> logWorkout({String? assignmentId, String? notes}) => db.from('workout_logs').insert({
        'member_id': myId,
        'assignment_id': assignmentId,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      });

  Future<List<WorkoutLog>> logs({String? memberId}) async {
    final rows = await db
        .from('workout_logs')
        .select(_logSelect)
        .eq('member_id', memberId ?? myId)
        .order('performed_on', ascending: false)
        .order('created_at', ascending: false);
    return rows.map(WorkoutLog.fromJson).toList();
  }

  Future<List<Measurement>> measurements({String? memberId}) async {
    final rows = await db
        .from('body_measurements')
        .select('id, measured_on, weight_kg')
        .eq('member_id', memberId ?? myId)
        .order('measured_on', ascending: true); // oldest first, for the chart
    return rows.map(Measurement.fromJson).toList();
  }

  /// Records today's weight; a second entry the same day replaces the first.
  Future<void> logWeight(double kg) async {
    try {
      await db.from('body_measurements').insert({'member_id': myId, 'weight_kg': kg});
    } on PostgrestException catch (e) {
      if (e.code != '23505') rethrow;
      // shortcut: today's row is the newest one; we can't name "today" here
      // without the gym's timezone, and member_id may not be in an upsert.
      final latest = await db
          .from('body_measurements')
          .select('id')
          .eq('member_id', myId)
          .order('measured_on', ascending: false)
          .limit(1)
          .single();
      await db.from('body_measurements').update({'weight_kg': kg}).eq('id', latest['id'] as String);
    }
  }

  Future<List<FeedbackItem>> feedback() async {
    final rows = await db
        .from('feedback')
        .select('id, message, created_at, coach:profiles!feedback_coach_id_fkey(full_name), '
            'workout_log:workout_logs(assignment:workout_assignments(snapshot))')
        .eq('member_id', myId)
        .order('created_at', ascending: false);
    return rows.map(FeedbackItem.fromJson).toList();
  }

  Future<void> sendReport({required String gymId, required String type, required String description}) =>
      db.from('member_reports').insert({
        'member_id': myId,
        'gym_id': gymId,
        'report_type': type,
        'description': description.trim(),
      });
}
