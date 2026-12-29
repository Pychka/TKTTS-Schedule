import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/app_theme_type.dart';

class AppThemes {
  late Map<AppThemeType, ThemeData> themes;

  AppThemes(){
    themes = {
      AppThemeType.blueLight: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppPalette.iceBgLight,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF2897FF),
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFFBAE0FF),
          onPrimaryContainer: Color(0xFF0A3A66),
          secondary: Color(0xFF68B6FF),
          onSecondary: Color(0xFFFFFFFF),
          secondaryContainer: Color(0xBC41A3FF),
          surface: Color(0xFFF3F9FF),
          surfaceContainer: Color(0xFFE5F1FD),
          surfaceContainerHighest: Color(0xFFD0E6FC),
          onSurface: Color(0xFF222831),
          onSurfaceVariant: Color(0xFF607D8B),
          outline: Color(0x254A5E72),
          error: Color(0xFFFF5252),
          onError: Color(0xFFFFFFFF),
        ),
        elevatedButtonTheme: getElevatedButtonThemeData(
          Color(0xFF3FA2FF),
          Color(0xFFFFFFFF)
        ),
        iconButtonTheme: getIconButtonThemeData(
          Color(0xFF3FA2FF),
          Color(0xFFFFFFFF),
          Color(0xFF3FA2FF),
        ),
        textTheme: getTextTheme(Color(0xFF222831)),
        iconTheme: IconThemeData(
          color: Color(0xFF222831)
        ),
      ),
      AppThemeType.blueDark: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Color(0xFF0B151F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF006CD1),
          onPrimary: Color(0xFFFFFFFF),
          primaryContainer: Color(0xFF104B86),
          onPrimaryContainer: Color(0xFFBAE0FF),
          secondary: Color(0xFF0055A5),
          onSecondary: Color(0xFFFFFFFF),
          secondaryContainer: Color(0xC700396E),
          surface: Color(0xFF0B151F),
          surfaceContainer: Color(0xFF232F3B),
          surfaceContainerHighest: Color(0xFF2D3C4C),
          onSurface: Color(0xFFFFFFFF),
          onSurfaceVariant: Color(0xFF8FA3B8),
          outline: Color(0x3378BFFF),
          error: Color(0xFFFF5252),
          onError: Color(0xFFFFFFFF),
        ),
        elevatedButtonTheme: getElevatedButtonThemeData(
          Color(0xFF006CD1),
          Color(0xFFFFFFFF)
        ),
        iconButtonTheme: getIconButtonThemeData(
          Color(0xFF006CD1),
          Color(0xFFFFFFFF),
          Color(0xFF006CD1),
        ),
        textTheme: getTextTheme(Color(0xFFFFFFFF)),
        iconTheme: IconThemeData(
          color: Color(0xFFFFFFFF)
        ),
      ),
    };
  }

  ElevatedButtonThemeData getElevatedButtonThemeData(Color backgroundColor, Color foregroundColor) => ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      iconColor: foregroundColor,
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.5),
      minimumSize: const Size(76, 48),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
  );

  IconButtonThemeData getIconButtonThemeData(
    Color backgroundColor,
    Color foregroundColor,
    Color highlightColor,
  ) => IconButtonThemeData(
    style: IconButton.styleFrom(
      backgroundColor: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
      ),
      enabledMouseCursor: SystemMouseCursors.click,
      foregroundColor: foregroundColor,
      highlightColor: highlightColor,
      minimumSize: Size.square(45),
      padding: const EdgeInsets.all(6),
    )
  );

  TextTheme getTextTheme(Color textColor) => TextTheme(
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: textColor,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: textColor, 
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      color: textColor,
    ),
  ).apply(
    bodyColor: textColor,
    displayColor: textColor,
  );
}

abstract class AppPalette {
  static const transparent = Color(0x00FFFFFF); // 0x00FFFFFF
  static const white = Color(0xFFFFFFFF);       // 0xFFFFFFFF
  static const white70 = Color(0xB3FFFFFF);     // 0xB3FFFFFF (70% белого)
  static const white54 = Color(0x8AFFFFFF);     // 138, 255, 255, 255 (54% белого)
  static const shadowBlack = Color(0x20000000); // 0x20000000 (лёгкая тень)

  static const iceBgLight = Color(0xFFF3F9FF);  // 255, 243, 249, 255 (очень светлый фон)
  static const iceBg = Color(0xFFE5F1FD);       // 0xFFE5F1FD (фон карточек/полей)
  static const iceGlass = Color(0x7CD3EAFF);    // 0x7CD3EAFF (полупрозрачный голубой)
  static const skyGlass = Color(0x6CC9E5FF);    // 0x6CC9E5FF (полупрозрачный небесный)

  static const skyLight = Color(0xFF9CCFFF);    // 0xFF9CCFFF
  static const skyBright = Color(0xFF78BFFF);   // 0xFF78BFFF
  static const blueCyan = Color(0xFF2CABFF);    // 255, 44, 171, 255
  static const blueMedium = Color(0xFF458ED2);  // 0xFF458ED2
  static const blueDeep = Color(0xDC126CC0);    // 0xDC126CC0 (тёмно-синий акцент)

  static const blueOverlay72 = Color(0xB73FA2FF); // 0xB73FA2FF
  static const blueOverlay40 = Color(0x663FA2FF); // 0x663FA2FF
  static const blueGlass86 = Color(0xDC2892F5);   // 220, 40, 146, 245
  static const blueGlass82 = Color(0xD22E9AFF);   // 0xD22E9AFF
  static const blueGlass75 = Color(0xBE6AB7FF);   // 190, 106, 183, 255
  static const blueGlass62 = Color(0x9E77BBFF);   // 158, 119, 187, 255
  static const blueGlass48 = Color(0x7AA2D1FF);   // 122, 162, 209, 255
  static const periwinkleGlass = Color(0x6C71BAFF); // 0x6C71BAFF (сине-сиреневый)

  static const slateDark = Color(0xFF576780);     // 0xFF576780 (основной серо-синий)
  static const slateGrey = Color(0xFF607D8B);     // 255, 96, 125, 139 (BlueGrey)
  static const slateGlass = Color(0xB785A7C7);    // 183, 133, 167, 199
  static const slateBorder = Color(0x254A5E72);   // 0x254A5E72 (тонкие рамки/разделители)

  static const magentaAccent = Color(0xEFFF0284); // 0xEFff0284 (яркий розовый акцент)
  static const redError = Color(0xFFFF5252);      // 255, 255, 82, 82 (RedAccent)
  static const redAlert = Color(0xCCFF0000);      // 0xCCFF0000 (полупрозрачный красный)
}