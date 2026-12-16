import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:tktts_schedule/session_info.dart';

class ProfileScreen extends StatefulWidget{
  const ProfileScreen({
    super.key
  });

  @override
  State<StatefulWidget> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with WidgetsBindingObserver {
  final scaler = TextScaler.linear(1);
  String version = '';

  @override
  void initState() {
    super.initState();
    getVersion();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            getButton(
              'Очистить настройки приложения',
              Icons.settings_backup_restore,
              () async {
                if(await getPermission('Вы точно хотите безвозвратно удалить настройки приложения?')){
                  await SessionInfo.instance.clearAppSettings();
                }
              }
            ),
            getButton(
              'Очистить историю поиска',
              Icons.delete_sweep_outlined,
              () async {
                if(await getPermission('Вы точно хотите безвозвратно удалить историю поиска?')){
                  await SessionInfo.instance.clearSearchHistory();
                }
              }
            ),
            getButton(
              'Очистить пользовательские настройки',
              Icons.cleaning_services_outlined,
              () async {
                if(await getPermission('Вы точно хотите безвозвратно удалить пользовательские настройки?')){
                  await SessionInfo.instance.clearUserInfo();
                }
              },
              color: Colors.white,
              backgroundColor: Colors.red,
              highlightColor: Colors.redAccent
            ),
            Text(
              'Версия: $version',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blueGrey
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

  Future<bool> getPermission(String text) async {
    return await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Нет'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Да'),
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
      Color color = const Color(0xFFFFFFFF),
      Color backgroundColor = const Color(0xFF3FA2FF),
      Color highlightColor = const Color(0xFF458ED2),
    }
    ){
    final textStyle = TextStyle(
      fontSize: scaler.scale(16),
      fontWeight: FontWeight.w500,
      color: color
    );
  
    final iconButtonStyle = IconButton.styleFrom(
      backgroundColor: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
      ),
      foregroundColor: Colors.white,
      highlightColor: highlightColor,
      minimumSize: Size.square(45),
      padding: const EdgeInsets.all(6),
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
      style: iconButtonStyle,
      onPressed: action,
    );
  }
}