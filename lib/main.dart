import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:native_workmanager/native_workmanager.dart';
import 'package:tktts_schedule/initFileOpenHandler.dart';
import 'package:tktts_schedule/screens/main_screen.dart';
import 'package:tktts_schedule/services/background/android_background_sync_helper.dart';
import 'package:tktts_schedule/services/background/linux_background_sync_helper.dart';
import 'package:tktts_schedule/services/background/sync_schedule_worker.dart';
import 'package:tktts_schedule/services/background/windows_background_sync_helper.dart';
import 'package:tktts_schedule/services/notifications/android_notification_service.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'l10n/app_localizations.dart';


final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  final isBackgroundSync = args.contains('--background-sync');
  if ((Platform.isWindows || Platform.isLinux) && isBackgroundSync) {
    try {
      await StorageService.instance.init();
      await SessionInfo.instance.init();
      await SessionInfo.instance.scheduleService
          .updateFavorites()
          .timeout(const Duration(seconds: 30));
    } finally {
      exit(0);
    }
  }
  
  await StorageService.instance.init();
  await SessionInfo.instance.init();

  await initializeDateFormatting(Platform.localeName, null);
  Intl.defaultLocale = Platform.localeName; 
  if(Platform.isAndroid){
    await NativeWorkManager.initialize(
      dartWorkers: {
        'sync-schedule': syncScheduleWorker,
      },
      registerPlugins: true,
    );
    await AndroidNotificationService.init(requestPermissions: true);
    await AndroidBackgroundSyncHelper.schedulePeriodicSync(SessionInfo.instance.userInfo.syncIntervalMinutes);
  }
  else if(Platform.isWindows){
    await registerWindowsFileAssociation();
    await WindowsBackgroundSyncHelper.syncTaskSchedule(
      SessionInfo.instance.userInfo.syncIntervalMinutes,
    );
  } else if (Platform.isLinux) {
    await registerLinuxFileAssociation();
    await LinuxBackgroundSyncHelper.syncTaskSchedule(
      SessionInfo.instance.userInfo.syncIntervalMinutes,
    );
  }

  runApp(const MainApp());
  initFileOpenHandler(args, scaffoldMessengerKey);
}

Future<void> registerWindowsFileAssociation() async {
  if (!Platform.isWindows) return;
  final exePath = Platform.resolvedExecutable;

  await Process.run('reg', [
    'add', r'HKCU\Software\Classes\.tktts', '/ve', '/d', 'TkttsScheduleFile', '/f',
  ]);
  await Process.run('reg', [
    'add', r'HKCU\Software\Classes\TkttsScheduleFile', '/ve', '/d', 'Файл расписания ТКТТС', '/f',
  ]);
  await Process.run('reg', [
    'add', r'HKCU\Software\Classes\TkttsScheduleFile\shell\open\command',
    '/ve', '/d', '"$exePath" "%1"', '/f',
  ]);
}

Future<void> registerLinuxFileAssociation() async {
  if (!Platform.isLinux) return;
  try {
    final home = Platform.environment['HOME'];
    if (home == null) return;

    final exePath = Platform.resolvedExecutable;
    final desktopFile = File('$home/.local/share/applications/com.example.tktts_schedule.desktop');
    final mimeFile = File('$home/.local/share/mime/packages/tktts-schedule.xml');

    await mimeFile.parent.create(recursive: true);
    await mimeFile.writeAsString('''<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="application/x-tktts">
    <comment>Файл расписания ТКТТС</comment>
    <glob pattern="*.tktts"/>
  </mime-type>
</mime-info>
''');
    final iconTarget = File('$home/.local/share/icons/tktts-schedule.png');
    await iconTarget.parent.create(recursive: true);

    final exeDir = File(exePath).parent.path;
    final bundledIcon = File('$exeDir/data/flutter_assets/assets/images/icon.png');
    if (await bundledIcon.exists()) {
      await bundledIcon.copy(iconTarget.path);
    }
    await desktopFile.parent.create(recursive: true);
    await desktopFile.writeAsString('''[Desktop Entry]
Name=Расписание ТКТТС
Exec="$exePath" %f
Icon=${iconTarget.path}
Type=Application
Terminal=false
MimeType=application/x-tktts;
''');

    await Process.run('update-mime-database', ['$home/.local/share/mime']);
    await Process.run('update-desktop-database', [desktopFile.parent.path]);
    await Process.run('xdg-mime', ['default', 'com.example.tktts_schedule.desktop', 'application/x-tktts']);
  } catch (e) {
    debugPrint('MIME register error: $e');
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        SessionInfo.instance.appSettings.appThemeTypeNotifier,
        SessionInfo.instance.appSettings.localyNotifier,
      ]),
      builder: (context, widget) {
        final themeType = SessionInfo.instance.appSettings.getTheme(MediaQuery.platformBrightnessOf(context));
        final localy = SessionInfo.instance.appSettings.localyNotifier.value;
        return MaterialApp(
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: scaffoldMessengerKey,
          title: 'ТКТТС Расписание',
          debugShowCheckedModeBanner: false,
          themeAnimationDuration: const Duration(milliseconds: 250),
          themeAnimationCurve: Curves.easeInOut,
          theme: themeType,
          locale: localy,
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate
          ],
          supportedLocales: const [
            Locale('ru', 'RU'),
            Locale('en', 'US'),
          ],
          home: const MainScreen(),
        );
      }
    );
  }
}