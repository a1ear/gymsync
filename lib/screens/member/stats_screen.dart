import 'package:flutter/material.dart';

import '../../data/common_repository.dart';
import '../../data/member_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../../widgets/progress_charts.dart';

/// Charts of the member's own weight and workouts. Also used by coaches,
/// with [memberId] set to one of their members (RLS allows only those).
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, this.memberId, this.title = 'My progress', this.footer});

  final String? memberId;
  final String title;
  final Widget Function(BuildContext, List<WorkoutLog>)? footer;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late Future<(List<Measurement>, List<WorkoutLog>)> _future = _load();

  Future<(List<Measurement>, List<WorkoutLog>)> _load() async {
    final repo = MemberRepository();
    final m = repo.measurements(memberId: widget.memberId);
    final l = repo.logs(memberId: widget.memberId);
    return (await m, await l);
  }

  void _reload() => setState(() { _future = _load(); });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return ErrorRetry(message: friendlyError(snap.error!), onRetry: _reload);
          final (measurements, logs) = snap.data!;
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ProgressView(measurements: measurements, logs: logs),
                if (widget.footer != null) ...[
                  const SizedBox(height: 28),
                  widget.footer!(context, logs),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
