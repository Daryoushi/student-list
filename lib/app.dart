import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unitrack_students/core/l10n/app_localizations.dart';
import 'package:unitrack_students/core/navigation/app_shell.dart';
import 'package:unitrack_students/core/theme/app_theme.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_state.dart';
import 'package:unitrack_students/features/students/data/datasources/student_local_datasource.dart';
import 'package:unitrack_students/features/students/data/datasources/student_remote_datasource.dart';
import 'package:unitrack_students/features/students/data/repositories/student_repository_impl.dart';
import 'package:unitrack_students/features/students/domain/repositories/student_repository.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_cubit.dart';

/// Root UniTrack application widget wiring localization, themes, and BLoCs.
class UniTrackApp extends StatefulWidget {
  final SharedPreferences prefs;
  final StudentRepository? repositoryOverride;

  const UniTrackApp({
    super.key,
    required this.prefs,
    this.repositoryOverride,
  });

  @override
  State<UniTrackApp> createState() => _UniTrackAppState();
}

class _UniTrackAppState extends State<UniTrackApp> {
  late final SettingsCubit _settingsCubit;
  late final StudentRepository _repository;
  late final StudentsCubit _studentsCubit;

  @override
  void initState() {
    super.initState();
    _settingsCubit = SettingsCubit(widget.prefs);
    _repository = widget.repositoryOverride ??
        StudentRepositoryImpl(
          local: StudentLocalDataSource(widget.prefs),
          remote: StudentRemoteDataSource(
            baseUrlProvider: () => _settingsCubit.state.apiBaseUrl,
          ),
        );
    _studentsCubit = StudentsCubit(_repository)..loadStudents();
  }

  @override
  void dispose() {
    _studentsCubit.close();
    _settingsCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settingsCubit),
        BlocProvider.value(value: _studentsCubit),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: const [
              Locale('fa'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
