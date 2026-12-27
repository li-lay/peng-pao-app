import 'dart:convert';

import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';
import 'package:peng_pao_app/core/timer/timer_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActiveSessionStore {
  ActiveSessionStore(this._prefs);

  static const String storageKey = 'peng_pao.active_session.v1';

  final SharedPreferences _prefs;

  TimerState? load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return null;
    final TimerState state;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      state = TimerState.fromJson(decoded);
    } on Object {
      return null;
    }
    if (state.status == TimerStatus.idle) return null;
    if (state.status == TimerStatus.running && state.deadlineAt == null) {
      return null;
    }
    return state;
  }

  Future<void> save(TimerState state) async {
    if (state.status == TimerStatus.idle) {
      await clear();
      return;
    }
    await _prefs.setString(storageKey, jsonEncode(state.toJson()));
  }

  Future<void> clear() async {
    await _prefs.remove(storageKey);
  }
}
