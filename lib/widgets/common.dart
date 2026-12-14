import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/common_repository.dart';
import '../theme.dart';

final dateFmt = DateFormat.yMMMd();

void showMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
}

/// Runs a write, shows the server's verdict, and reports success.
Future<bool> runAction(BuildContext context, Future<void> Function() action, {String? success}) async {
  try {
    await action();
    if (context.mounted && success != null) showMessage(context, success);
    return true;
  } catch (e) {
    if (context.mounted) showMessage(context, friendlyError(e), error: true);
    return false;
  }
}

/// Loads data once, with loading, error (with retry) and empty states,
/// plus pull-to-refresh.
class AsyncList<T> extends StatefulWidget {
  const AsyncList({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.emptyText,
    this.header,
  });

  final Future<List<T>> Function() load;
  final Widget Function(BuildContext, T, VoidCallback reload) itemBuilder;
  final String emptyText;
  final Widget? header;

  @override
  State<AsyncList<T>> createState() => _AsyncListState<T>();
}

class _AsyncListState<T> extends State<AsyncList<T>> {
  late Future<List<T>> _future = widget.load();

  void _reload() => setState(() { _future = widget.load(); });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return ErrorRetry(message: friendlyError(snap.error!), onRetry: _reload);
        }
        final items = snap.data!;
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.header != null) widget.header!,
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Text(widget.emptyText, textAlign: TextAlign.center),
                )
              else
                for (final item in items) widget.itemBuilder(context, item, _reload),
            ],
          ),
        );
      },
    );
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

/// Shows a private avatar through a short-lived signed link.
class Avatar extends StatefulWidget {
  const Avatar({super.key, required this.path, required this.name, this.radius = 24});

  final String? path;
  final String name;
  final double radius;

  @override
  State<Avatar> createState() => _AvatarState();
}

class _AvatarState extends State<Avatar> {
  // Signed URLs last an hour; reuse them so the image cache keeps hitting.
  static final _urls = <String, (DateTime, Future<String?>)>{};

  late Future<String?> _url = _lookup();

  Future<String?> _lookup() {
    final path = widget.path;
    if (path == null) return Future.value(null);
    final hit = _urls[path];
    if (hit != null && DateTime.now().difference(hit.$1).inMinutes < 50) return hit.$2;
    final f = CommonRepository().avatarUrl(path);
    _urls[path] = (DateTime.now(), f);
    return f;
  }

  @override
  void didUpdateWidget(Avatar old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) _url = _lookup();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.name;
    final radius = widget.radius;
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    return FutureBuilder<String?>(
      future: _url,
      builder: (context, snap) => CircleAvatar(
        radius: radius,
        foregroundImage: snap.data == null ? null : NetworkImage(snap.data!),
        child: Text(initial, style: TextStyle(fontSize: radius * 0.8)),
      ),
    );
  }
}

/// Scales to 0.97 while pressed, so a tap feels heard before the page
/// changes. Skipped when the system asks for reduced motion.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.onTap, required this.child, this.semanticLabel});

  final VoidCallback onTap;
  final Widget child;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down && !still ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

/// iOS Settings-style group: one white rounded block, rows split by hairlines.
class GroupedSection extends StatelessWidget {
  const GroupedSection({super.key, required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(title!.toUpperCase(),
                style: const TextStyle(fontSize: 13, letterSpacing: 0.4, color: AppColors.ink2, fontWeight: FontWeight.w500)),
          ),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(indent: 60),
                children[i],
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// A navigation row: tinted icon square, title, optional subtitle, chevron.
class MenuTile extends StatelessWidget {
  const MenuTile({super.key, required this.icon, required this.title, this.subtitle, required this.onTap, this.trailing});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 19, color: AppColors.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.ink)),
                    if (subtitle != null)
                      Text(subtitle!, style: const TextStyle(fontSize: 13, color: AppColors.ink2, height: 1.3)),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
              const Icon(Icons.chevron_right, color: AppColors.hairline),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small rounded status label. Colour backs up the words, never replaces them.
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.tone = PillTone.accent});

  final String label;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      PillTone.accent => (AppColors.accentSoft, AppColors.accent),
      PillTone.success => (AppColors.successSoft, AppColors.success),
      PillTone.neutral => (const Color(0xFFEDEDF0), AppColors.ink2),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

enum PillTone { accent, success, neutral }

/// Large title block at the top of a home screen.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.eyebrow, required this.title, this.subtitle});

  final String eyebrow;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(eyebrow.toUpperCase(),
              style: const TextStyle(fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w600, color: AppColors.accent)),
          const SizedBox(height: 4),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: const TextStyle(fontSize: 15, color: AppColors.ink2)),
          ],
        ],
      ),
    );
  }
}

/// Big tile for the one or two things a screen is mostly used for.
class QuickAction extends StatelessWidget {
  const QuickAction({super.key, required this.icon, required this.label, required this.onTap, this.filled = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : AppColors.accent;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: 112,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: filled ? AppColors.accent : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: fg, size: 28),
            Text(label,
                style: TextStyle(
                    color: filled ? Colors.white : AppColors.ink, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.2)),
          ],
        ),
      ),
    );
  }
}

/// Text prompt in a dialog. Returns the text, or null when cancelled.
/// The dialog owns its controller, so it's disposed only after the dialog
/// has finished animating out.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  required String action,
  String? message,
  String? initial,
  String? label,
  String? hint,
  int maxLength = 1000,
  int? maxLines = 3,
}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _PromptDialog(
        title: title,
        action: action,
        message: message,
        initial: initial,
        label: label,
        hint: hint,
        maxLength: maxLength,
        maxLines: maxLines,
      ),
    );

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({
    required this.title,
    required this.action,
    this.message,
    this.initial,
    this.label,
    this.hint,
    required this.maxLength,
    required this.maxLines,
  });

  final String title;
  final String action;
  final String? message;
  final String? initial;
  final String? label;
  final String? hint;
  final int maxLength;
  final int? maxLines;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  late final _controller = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.message != null) ...[Text(widget.message!), const SizedBox(height: 12)],
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: widget.maxLength,
            maxLines: widget.maxLines,
            decoration: InputDecoration(labelText: widget.label, hintText: widget.hint),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: Text(widget.action)),
      ],
    );
  }
}
