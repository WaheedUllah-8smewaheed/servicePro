import 'package:flutter/material.dart';

abstract final class AppConfig {
  static const String appName = 'Service Pro';
  static const String appVersion = '1.0.0';

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ur'),
  ];

  static const int pageSize = 20;
  static const int maxJobImages = 5;
  static const int maxImageDimension = 1280;
  static const int imageQuality = 75;
}
