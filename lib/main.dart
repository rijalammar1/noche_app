import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:nocturne/app.dart';
import 'package:nocturne/core/app_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A090E),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);
  final deps = await AppDependencies.create();
  runApp(NocturneApp(deps: deps));
}
