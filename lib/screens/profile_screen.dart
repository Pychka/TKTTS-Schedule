import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:tktts_schedule/l10n/app_localizations.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/theme_context_ext.dart';

class ProfileScreen extends StatefulWidget{
  const ProfileScreen({
    super.key
  });

  @override
  State<StatefulWidget> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with WidgetsBindingObserver {
  final scaler = TextScaler.linear(1);
  late ColorScheme colors;
  String version = '';

  @override
  void initState() {
    super.initState();
    getVersion();
  }

  @override
  Widget build(BuildContext context) {
    colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            getButton(
              l10n.clearAppSettings,
              Icons.settings_backup_restore,
              () async {
                if(await getPermission(l10n.confirmClearAppSettings, l10n)){
                  await SessionInfo.instance.clearAppSettings();
                }
              }
            ),
            getButton(
              l10n.clearSearchHistory,
              Icons.delete_sweep_outlined,
              () async {
                if(await getPermission(l10n.confirmClearSearchHistory, l10n)){
                  await SessionInfo.instance.clearSearchHistory();
                }
              }
            ),
            getButton(
              l10n.clearUserSettings,
              Icons.cleaning_services_outlined,
              () async {
                if(await getPermission(l10n.confirmClearUserSettings, l10n)){
                  await SessionInfo.instance.clearUserInfo();
                }
              },
              color: colors.onPrimary,
              backgroundColor: Colors.red,
              highlightColor: Colors.redAccent
            ),
            Text(
              l10n.version(version),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant
              ),
            ),
          ],
        ),
      ),
    );
  }

  void getVersion() {
    PackageInfo.fromPlatform().then((info) {
      setState(() {
        version = info.version;
      });
    });
  }

  Future<bool> getPermission(String text, AppLocalizations l10n) async {
    return await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.no),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.yes),
          ),
        ],
      ),
    ) ??
    false;
  }

  ElevatedButton getButton(
    String text,
    IconData icon,
    Function() action,
    {
      Color? color,
      Color? backgroundColor,
      Color? highlightColor,
    }
    ){
    backgroundColor ??= colors.primary;
    highlightColor ??= colors.secondary;
    color ??= colors.onPrimary;
    final textStyle = TextStyle(
      fontSize: scaler.scale(16),
      fontWeight: FontWeight.w500,
      color: color
    );
    
    return ElevatedButton.icon(
      icon: Icon(
        icon,
        size: scaler.scale(24),
        color: color
      ),
      label: Text(
        text,
        style: textStyle,
      ),
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor,
        highlightColor: highlightColor,
        foregroundColor: color
      ),
      onPressed: action,
    );
  }
}