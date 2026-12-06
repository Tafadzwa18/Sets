import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../providers/profile_provider.dart';
import '../providers/rest_timer_provider.dart';
import '../widgets/common.dart';

class RestTimerScreen extends StatefulWidget {
  const RestTimerScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const RestTimerScreen());

  @override
  State<RestTimerScreen> createState() => _RestTimerScreenState();
}

class _RestTimerScreenState extends State<RestTimerScreen> {
  static const _presets = [30, 45, 60, 90, 120, 180];
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<RestTimerProvider>();
    final defaultRest =
        context.watch<ProfileProvider>().profile?.defaultRestSeconds ?? 90;
    final selected = _selected ?? defaultRest;
    final idle = t.status == RestTimerStatus.idle;
    final finished = t.status == RestTimerStatus.finished;
    final shown = idle ? selected : t.remainingSeconds;

    return Scaffold(
      appBar: AppBar(title: const Text('Rest timer')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),
              ProgressRing(
                value: idle ? 1 : (finished ? 0 : t.progress),
                size: 260,
                stroke: 14,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      finished ? 'GO!' : formatClock(shown),
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      switch (t.status) {
                        RestTimerStatus.idle => 'Ready',
                        RestTimerStatus.running => 'Resting',
                        RestTimerStatus.paused => 'Paused',
                        RestTimerStatus.finished => 'Rest over',
                      },
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (t.nextUp != null && !idle) ...[
                const SizedBox(height: 16),
                Text('Next: ${t.nextUp}',
                    style: const TextStyle(color: AppColors.textSecondary)),
              ],
              const SizedBox(height: 28),
              if (!idle && !finished)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                        onPressed: () => t.adjust(-15),
                        child: const Text('-15s')),
                    const SizedBox(width: 12),
                    OutlinedButton(
                        onPressed: () => t.adjust(15),
                        child: const Text('+15s')),
                  ],
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final p in _presets)
                      ChoiceChip(
                        label: Text(formatClock(p)),
                        selected: p == selected,
                        showCheckmark: false,
                        side: BorderSide(
                            color: p == selected
                                ? AppColors.accent
                                : AppColors.border),
                        onSelected: (_) => setState(() => _selected = p),
                      ),
                  ],
                ),
              const Spacer(),
              Row(
                children: [
                  if (!idle && !finished) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: t.skip,
                        child: const Text('Skip rest'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        switch (t.status) {
                          case RestTimerStatus.running:
                            t.pause();
                          case RestTimerStatus.paused:
                            t.resume();
                          case RestTimerStatus.idle:
                          case RestTimerStatus.finished:
                            t.start(selected);
                        }
                      },
                      icon: Icon(switch (t.status) {
                        RestTimerStatus.running => Icons.pause,
                        RestTimerStatus.paused => Icons.play_arrow,
                        _ => Icons.timer,
                      }),
                      label: Text(switch (t.status) {
                        RestTimerStatus.running => 'Pause',
                        RestTimerStatus.paused => 'Resume',
                        RestTimerStatus.finished => 'Restart',
                        RestTimerStatus.idle => 'Start',
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Tip: 60–90s for most exercises, up to 2–3 min for heavy compound lifts.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
