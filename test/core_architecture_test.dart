import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sarjan_construction/core/core.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_bloc.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_event.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_state.dart';

void main() {
  group('ServiceLocator & Result<T>', () {
    test('registers and resolves singletons and lazy singletons', () {
      final sl = ServiceLocator.instance..reset();
      addTearDown(sl.reset);

      sl.registerSingleton<String>('sarjan');
      var builtCount = 0;
      sl.registerLazySingleton<int>(() {
        builtCount++;
        return 42;
      });

      expect(sl.get<String>(), equals('sarjan'));
      expect(sl.get<int>(), equals(42));
      expect(sl.get<int>(), equals(42));
      expect(builtCount, equals(1));
      expect(sl.maybeGet<double>(), isNull);
    });

    test('Result.fold handles Success and Err cleanly', () {
      const Result<int> ok = Success(10);
      const Result<int> fail = Err(ServerFailure('Boom', statusCode: 500));

      expect(ok.isSuccess, isTrue);
      expect(ok.fold((f) => -1, (v) => v * 2), equals(20));
      expect(fail.isFailure, isTrue);
      expect(fail.fold((f) => f.message, (v) => ''), equals('Boom'));
    });
  });

  group('Theme Memoization, Semantic Colors & Persistence', () {
    test('AppTheme memoizes ThemeData and ThemeState implements Equatable', () {
      final light1 = AppTheme.light(AppColorTheme.blue);
      final light2 = AppTheme.light(AppColorTheme.blue);
      expect(identical(light1, light2), isTrue);
      expect(light1.extension<AppSemanticColors>(), equals(AppSemanticColors.light));

      const s1 = ThemeState(colorTheme: AppColorTheme.emerald, themeMode: ThemeMode.dark);
      const s2 = ThemeState(colorTheme: AppColorTheme.emerald, themeMode: ThemeMode.dark);
      expect(s1, equals(s2));
    });

    test('ThemeBloc persists and restores colorTheme and themeMode via SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final bloc1 = ThemeBloc(prefs: prefs);
      bloc1.add(const ChangeThemeColor(AppColorTheme.emerald));
      bloc1.add(const ToggleThemeMode());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await bloc1.close();

      final bloc2 = ThemeBloc(prefs: prefs);
      addTearDown(bloc2.close);
      expect(bloc2.state.colorTheme, equals(AppColorTheme.emerald));
      expect(bloc2.state.themeMode, equals(ThemeMode.dark));
    });
  });
}
