import 'package:material_ui/material_ui.dart';
import 'package:nocturne/core/app_scope.dart';
import 'package:nocturne/core/theme/app_theme.dart';
import 'package:nocturne/features/home/home_shell.dart';

class NocturneApp extends StatelessWidget {
  const NocturneApp({super.key, required this.deps});
  final AppDependencies deps;

  @override
  Widget build(BuildContext context) => AppScope(
        deps: deps,
        child: MaterialApp(
          title: 'Nocturne',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: const HomeShell(),
        ),
      );
}
