import 'dart:io';

class LinuxBackgroundSyncHelper {
  static const _timerName = 'tktts-sync.timer';
  static const _serviceName = 'tktts-sync.service';

  static String get _unitDir => '${Platform.environment['HOME']}/.config/systemd/user';
  static File get _timerFile => File('$_unitDir/$_timerName');
  static File get _serviceFile => File('$_unitDir/$_serviceName');

  static Future<void> syncTaskSchedule(int intervalMinutes) async {
    if (!Platform.isLinux) return;
    if (intervalMinutes <= 0) return removeTask();

    final mins = intervalMinutes.clamp(1, 1439);
    final exe = Platform.resolvedExecutable.replaceAll('"', r'\"');

    final serviceText = '''[Unit]
Description=TKTTS Schedule background sync

[Service]
Type=oneshot
ExecStart="$exe" --background-sync
''';

    final timerText = '''[Unit]
Description=Periodic TKTTS Schedule sync

[Timer]
OnBootSec=1min
OnUnitActiveSec=${mins}min
Persistent=true

[Install]
WantedBy=timers.target
''';

    if (await _serviceFile.exists() &&
        await _timerFile.exists() &&
        await _serviceFile.readAsString() == serviceText &&
        await _timerFile.readAsString() == timerText) {
      return;
    }

    try {
      await Directory(_unitDir).create(recursive: true);
      await _serviceFile.writeAsString(serviceText);
      await _timerFile.writeAsString(timerText);

      await _systemctl(['import-environment', 'DISPLAY', 'WAYLAND_DISPLAY', 'DBUS_SESSION_BUS_ADDRESS']);
      await _systemctl(['daemon-reload']);
      await _systemctl(['enable', '--now', _timerName]);
    } catch (_) {}
  }

  static Future<void> removeTask() async {
    if (!Platform.isLinux) return;
    try {
      await _systemctl(['disable', '--now', _timerName]);
      if (await _timerFile.exists()) await _timerFile.delete();
      if (await _serviceFile.exists()) await _serviceFile.delete();
      await _systemctl(['daemon-reload']);
    } catch (_) {}
  }

  static Future<void> _systemctl(List<String> args) =>
      Process.run('systemctl', ['--user', ...args]);
}
