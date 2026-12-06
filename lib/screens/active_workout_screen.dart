import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../data/exercise_library.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../models/workout_template.dart';
import '../providers/active_workout_provider.dart';
import '../providers/rest_timer_provider.dart';
import '../widgets/common.dart';
import 'exercise_detail_screen.dart';
import 'rest_timer_screen.dart';
import 'workout_summary_screen.dart';

class ActiveWorkoutScreen extends StatelessWidget {
  const ActiveWorkoutScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen());

  @override
  Widget build(BuildContext context) {
    final active = context.watch<ActiveWorkoutProvider>();
    final session = active.session;
    final template = active.template;

    if (session == null || template == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No workout in progress')),
      );
    }

    final total = active.totalCount;
    final done = active.completedCount;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(template.name),
            _ElapsedText(startedAt: session.startedAt),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'discard') _confirmDiscard(context);
              if (v == 'timer') {
                Navigator.of(context).push(RestTimerScreen.route());
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'timer', child: Text('Open rest timer')),
              PopupMenuItem(
                value: 'discard',
                child: Text('Discard workout',
                    style: TextStyle(color: AppColors.danger)),
              ),
            ],
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Row(
              children: [
                Text('$done / $total sets',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(
                  total == 0 ? '0%' : '${(done / total * 100).round()}%',
                  style: const TextStyle(color: AppColors.accent),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 8,
                backgroundColor: AppColors.cardHigh,
              ),
            ),
            const SizedBox(height: 16),
            for (final plan in template.exercises) ...[
              _ExerciseLogCard(plan: plan),
              const SizedBox(height: 14),
            ],
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _finish(context),
              icon: const Icon(Icons.flag_rounded),
              label: const Text('Finish workout'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const _RestTimerBar(),
    );
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard workout?'),
        content: const Text('All sets logged in this workout will be deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep going')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    context.read<RestTimerProvider>().skip();
    await context.read<ActiveWorkoutProvider>().discard();
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _finish(BuildContext context) async {
    final active = context.read<ActiveWorkoutProvider>();
    final done = active.completedCount;
    final open = active.totalCount - done;

    if (done == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Tick off at least one set before finishing.'),
      ));
      return;
    }

    final notes = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Finish workout?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(open > 0
                ? '$done sets done. $open unticked ${open == 1 ? 'set' : 'sets'} will not be saved.'
                : 'Every set completed — great work!'),
            const SizedBox(height: 12),
            TextField(
              controller: notes,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration:
                  const InputDecoration(hintText: 'Session notes (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not yet')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Finish')),
        ],
      ),
    );
    final text = notes.text.trim();
    notes.dispose();
    if (ok != true || !context.mounted) return;

    context.read<RestTimerProvider>().skip();
    final session = await active.finish(notes: text.isEmpty ? null : text);
    if (session == null || !context.mounted) return;
    Navigator.of(context)
        .pushReplacement(WorkoutSummaryScreen.route(session));
  }
}

class _ElapsedText extends StatefulWidget {
  const _ElapsedText({required this.startedAt});
  final DateTime startedAt;

  @override
  State<_ElapsedText> createState() => _ElapsedTextState();
}

class _ElapsedTextState extends State<_ElapsedText> {
  late final Timer _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formatDuration(DateTime.now().difference(widget.startedAt)),
      style: const TextStyle(
          fontSize: 13,
          color: AppColors.accent,
          fontWeight: FontWeight.w600,
          fontFeatures: [FontFeature.tabularFigures()]),
    );
  }
}

class _ExerciseLogCard extends StatelessWidget {
  const _ExerciseLogCard({required this.plan});
  final PlannedExercise plan;

  @override
  Widget build(BuildContext context) {
    final active = context.watch<ActiveWorkoutProvider>();
    final ex = ExerciseLibrary.byId(plan.exerciseId);
    final sets = active.setsFor(ex.id);
    final hint = active.hintFor(ex.id);
    final allDone = sets.isNotEmpty && sets.every((s) => s.completed);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      highlight: allDone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => Navigator.of(context)
                .push(ExerciseDetailScreen.route(ex, plan: plan)),
            child: Row(
              children: [
                ExerciseBadge(ex, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ex.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(
                        'Target ${plan.prescription(timed: ex.isTimed)} · rest ${plan.restSeconds}s',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.info_outline,
                    color: AppColors.textMuted, size: 20),
              ],
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: (hint.levelUp ? AppColors.accent : AppColors.info)
                    .withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    hint.levelUp ? Icons.trending_up : Icons.lightbulb_outline,
                    size: 16,
                    color: hint.levelUp ? AppColors.accent : AppColors.info,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(hint.message,
                        style: const TextStyle(fontSize: 13, height: 1.3)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          _HeaderRow(exercise: ex),
          for (final s in sets)
            _SetRow(
              key: ValueKey(s.uuid),
              set: s,
              exercise: ex,
              plan: plan,
              canRemove: sets.length > 1,
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => active.addSet(ex.id),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add set'),
            ),
          ),
        ],
      ),
    );
  }
}

const _colSet = 34.0;
const _colCheck = 44.0;

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const SizedBox(
              width: _colSet, child: Text('SET', style: style)),
          const Expanded(flex: 4, child: Text('PREVIOUS', style: style)),
          if (exercise.usesWeight)
            const Expanded(
                flex: 3,
                child: Text('KG', style: style, textAlign: TextAlign.center)),
          Expanded(
            flex: 3,
            child: Text(exercise.isTimed ? 'SEC' : 'REPS',
                style: style, textAlign: TextAlign.center),
          ),
          const SizedBox(width: _colCheck),
        ],
      ),
    );
  }
}

class _SetRow extends StatefulWidget {
  const _SetRow({
    super.key,
    required this.set,
    required this.exercise,
    required this.plan,
    required this.canRemove,
  });

  final SetLog set;
  final Exercise exercise;
  final PlannedExercise plan;
  final bool canRemove;

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late final TextEditingController _weight;
  late final TextEditingController _reps;

  @override
  void initState() {
    super.initState();
    _weight = TextEditingController(text: _fmt(widget.set.weightKg));
    _reps = TextEditingController(text: widget.set.reps?.toString() ?? '');
  }

  static String _fmt(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  void _save() {
    context.read<ActiveWorkoutProvider>().updateSet(
          widget.set,
          weightKg: double.tryParse(_weight.text.replaceAll(',', '.')),
          reps: int.tryParse(_reps.text),
        );
  }

  Future<void> _toggle() async {
    final active = context.read<ActiveWorkoutProvider>();
    final timer = context.read<RestTimerProvider>();
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();

    // Empty reps field: one tap logs the target (bottom of range).
    if (!widget.set.completed && _reps.text.isEmpty) {
      _reps.text = '${widget.plan.repMin}';
      _save();
    }
    final wasCompleted = widget.set.completed;
    final ok = await active.toggleComplete(widget.set);
    if (!ok) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Enter your reps first')));
      return;
    }
    if (!wasCompleted) {
      HapticFeedback.lightImpact();
      timer.start(widget.plan.restSeconds, nextUp: active.nextUpLabel());
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.set;
    final ex = widget.exercise;
    final prev = context
        .read<ActiveWorkoutProvider>()
        .previousSet(ex.id, s.setIndex);
    final prevText = prev == null
        ? '—'
        : ex.usesWeight
            ? '${_fmt(prev.weightKg)} kg × ${prev.reps ?? 0}'
            : '${prev.reps ?? 0}${ex.isTimed ? 's' : ''}';

    final row = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: s.completed
            ? AppColors.accent.withValues(alpha: 0.10)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _colSet,
            child: Text('${s.setIndex + 1}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          Expanded(
            flex: 4,
            child: Text(prevText,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 13)),
          ),
          if (ex.usesWeight)
            Expanded(
              flex: 3,
              child: _NumField(
                controller: _weight,
                hint: 'kg',
                decimal: true,
                enabled: !s.completed,
                onChanged: (_) => _save(),
              ),
            ),
          Expanded(
            flex: 3,
            child: _NumField(
              controller: _reps,
              hint: widget.plan.repRange(),
              enabled: !s.completed,
              onChanged: (_) => _save(),
            ),
          ),
          SizedBox(
            width: _colCheck,
            child: IconButton(
              onPressed: _toggle,
              tooltip: s.completed ? 'Undo set' : 'Complete set',
              icon: Icon(
                s.completed
                    ? Icons.check_circle_rounded
                    : Icons.check_circle_outline_rounded,
                color: s.completed ? AppColors.accent : AppColors.textMuted,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );

    if (!widget.canRemove) return row;
    return Dismissible(
      key: ValueKey('dismiss-${s.uuid}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.danger),
      ),
      onDismissed: (_) =>
          context.read<ActiveWorkoutProvider>().removeSet(widget.set),
      child: row,
    );
  }
}

class _NumField extends StatelessWidget {
  const _NumField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.enabled,
    this.decimal = false,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextField(
        controller: controller,
        enabled: enabled,
        onChanged: onChanged,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
              decimal ? RegExp(r'^\d{0,3}([.,]\d{0,2})?') : RegExp(r'^\d{0,3}')),
        ],
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        ),
      ),
    );
  }
}

/// Compact rest countdown docked under the workout list.
class _RestTimerBar extends StatelessWidget {
  const _RestTimerBar();

  @override
  Widget build(BuildContext context) {
    final t = context.watch<RestTimerProvider>();
    if (t.status == RestTimerStatus.idle) return const SizedBox.shrink();
    final finished = t.status == RestTimerStatus.finished;

    return Material(
      color: finished ? AppColors.accent : AppColors.surface,
      child: InkWell(
        onTap: finished
            ? t.dismiss
            : () => Navigator.of(context).push(RestTimerScreen.route()),
        child: SafeArea(
          top: false,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: finished
                ? const Row(
                    children: [
                      Icon(Icons.notifications_active, color: Colors.black),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text('Rest over — next set!',
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w800,
                                fontSize: 16)),
                      ),
                      Text('DISMISS',
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w900)),
                      SizedBox(width: 8),
                    ],
                  )
                : Row(
                    children: [
                      ProgressRing(
                        value: t.progress,
                        size: 44,
                        stroke: 4,
                        child: const Icon(Icons.timer,
                            size: 18, color: AppColors.accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rest ${formatClock(t.remainingSeconds)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (t.nextUp != null)
                              Text('Next: ${t.nextUp}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12)),
                          ],
                        ),
                      ),
                      TextButton(
                          onPressed: () => t.adjust(-15),
                          child: const Text('-15')),
                      TextButton(
                          onPressed: () => t.adjust(15),
                          child: const Text('+15')),
                      TextButton(
                        onPressed: t.skip,
                        child: const Text('Skip',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
