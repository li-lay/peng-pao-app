import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

Future<int?> showDurationPickerSheet({
  required BuildContext context,
  required String title,
  required int initialMinutes,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        _DurationPickerSheet(title: title, initialMinutes: initialMinutes),
  );
}

Future<int?> showSessionsPickerSheet({
  required BuildContext context,
  required String title,
  required int initialSessions,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        _SessionsPickerSheet(title: title, initialSessions: initialSessions),
  );
}

class _DurationPickerSheet extends StatefulWidget {
  const _DurationPickerSheet({
    required this.title,
    required this.initialMinutes,
  });

  final String title;
  final int initialMinutes;

  @override
  State<_DurationPickerSheet> createState() => _DurationPickerSheetState();
}

class _DurationPickerSheetState extends State<_DurationPickerSheet> {
  late int _minutes = widget.initialMinutes.clamp(
    PhaseConfig.minMinutes,
    PhaseConfig.maxMinutes,
  );

  int get _clampedMinutes =>
      _minutes.clamp(PhaseConfig.minMinutes, PhaseConfig.maxMinutes);

  @override
  Widget build(BuildContext context) {
    return _PickerSheetLayout(
      title: widget.title,
      onDone: () => Navigator.of(context).pop(_clampedMinutes),
      child: SizedBox(
        height: 216,
        child: cupertino.CupertinoTimerPicker(
          mode: cupertino.CupertinoTimerPickerMode.hm,
          initialTimerDuration: Duration(minutes: _minutes),
          onTimerDurationChanged: (duration) {
            setState(() => _minutes = duration.inMinutes);
          },
        ),
      ),
    );
  }
}

class _SessionsPickerSheet extends StatefulWidget {
  const _SessionsPickerSheet({
    required this.title,
    required this.initialSessions,
  });

  final String title;
  final int initialSessions;

  @override
  State<_SessionsPickerSheet> createState() => _SessionsPickerSheetState();
}

class _SessionsPickerSheetState extends State<_SessionsPickerSheet> {
  static const int _itemExtent = 48;

  static final List<int> _values = [
    for (
      var value = PhaseConfig.minSessionsBeforeLongBreak;
      value <= PhaseConfig.maxSessionsBeforeLongBreak;
      value++
    )
      value,
  ];

  late int _sessions = widget.initialSessions.clamp(
    PhaseConfig.minSessionsBeforeLongBreak,
    PhaseConfig.maxSessionsBeforeLongBreak,
  );

  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(
        initialItem: _sessions - PhaseConfig.minSessionsBeforeLongBreak,
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return _PickerSheetLayout(
      title: widget.title,
      onDone: () => Navigator.of(context).pop(_sessions),
      child: SizedBox(
        height: 216,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ListWheelScrollView.useDelegate(
              controller: _controller,
              itemExtent: _itemExtent.toDouble(),
              physics: const FixedExtentScrollPhysics(),
              overAndUnderCenterOpacity: 0.5,
              onSelectedItemChanged: (index) {
                setState(() => _sessions = _values[index]);
              },
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: _values.length,
                builder: (context, index) => Center(
                  child: Text(
                    l10n.sessionsValue(_values[index]),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: Container(
                height: _itemExtent.toDouble(),
                margin: const EdgeInsets.symmetric(horizontal: 32),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerSheetLayout extends StatelessWidget {
  const _PickerSheetLayout({
    required this.title,
    required this.onDone,
    required this.child,
  });

  final String title;
  final VoidCallback onDone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        l10n.pickerCancel,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onDone,
                      child: Text(
                        l10n.pickerDone,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}
