import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_constants.dart';

const _kThemeModeKey = 'theme_mode';

/// Cubit that manages [ThemeMode] and persists the choice in Hive.
///
/// States: [ThemeMode.system], [ThemeMode.light], [ThemeMode.dark].
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  /// Call once after Hive boxes are open to restore the persisted choice.
  void loadSaved() {
    final box = Hive.box(AppConstants.settingsBox);
    final index = box.get(_kThemeModeKey) as int?;
    if (index != null && index >= 0 && index < ThemeMode.values.length) {
      emit(ThemeMode.values[index]);
    }
  }

  /// Persists and applies [mode].
  Future<void> setThemeMode(ThemeMode mode) async {
    final box = Hive.box(AppConstants.settingsBox);
    await box.put(_kThemeModeKey, mode.index);
    emit(mode);
  }
}
