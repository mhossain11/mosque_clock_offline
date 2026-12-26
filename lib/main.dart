
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme.dart';
import 'core/translations.dart';
import 'presentation/clock_controller.dart';
import 'presentation/home_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,);

  final prefs = await SharedPreferences.getInstance();

  Get.put(
    ClockController(prefs),
    permanent: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ClockController>();

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      translations: AppTranslations(),
      locale: Locale(controller.settings.lang),
      fallbackLocale: const Locale('bn'),
      home: const HomeView(),
    );
  }
}
