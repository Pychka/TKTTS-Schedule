import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

Map<dynamic, dynamic>? getScreenRadii(){
    if (!Platform.isAndroid) return null;

    const channel = MethodChannel('tktts_schedule/file_open');
    Map<dynamic, dynamic>? radii;
    channel.invokeMethod('getBottomRadius')
      .then(
        (result) => radii = result
      );
    return radii;
}

BorderRadius getRadiusByScreen(double defaultValue){
  final res = getScreenRadii();
  
  return BorderRadius.only(
    topLeft: Radius.circular((res?['topLeft'] as double?) ?? defaultValue),
    topRight: Radius.circular((res?['topRight'] as double?) ?? defaultValue),
    bottomLeft: Radius.circular((res?['bottomLeft'] as double?) ?? defaultValue),
    bottomRight: Radius.circular((res?['bottomRight'] as double?) ?? defaultValue),
  );
}

BorderRadius getAdjustedRadius(
  BorderRadius radius,
  double delta
  ) {
  final offset = Radius.circular(delta);
  return BorderRadius.only(
    topLeft: Radius.circular((radius.topLeft.x + offset.x).clamp(0.0, double.infinity)),
    topRight: Radius.circular((radius.topRight.x + offset.x).clamp(0.0, double.infinity)),
    bottomLeft: Radius.circular((radius.bottomLeft.x + offset.x).clamp(0.0, double.infinity)),
    bottomRight: Radius.circular((radius.bottomRight.x + offset.x).clamp(0.0, double.infinity)),
  );
}