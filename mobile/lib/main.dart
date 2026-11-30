import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/create_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/settings_screen.dart';
import 'services/api_client.dart';

void main() {
  runApp(const AbdfaithStudioApp());
}

/// استوديو عبد فيث — تطبيق جوال عربي أولًا (RTL).
/// الشاشات الأربع: الرئيسية (القوالب) / إنشاء / مكتبتي / الإعدادات.
/// Abdfaith Studio mobile — Arabic-first (RTL) app.
/// Four tabs: Home (templates) / Create / Library / Settings.
class AbdfaithStudioApp extends StatelessWidget {
  const AbdfaithStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'استوديو عبد فيث',
      debugShowCheckedModeBanner: false,
      // العربية أولًا، واتجاه RTL كامل للتطبيق.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C4CF1),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: null, // خط النظام؛ أضف خطًا عربيًا في pubspec عند الحاجة.
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C4CF1),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const StudioShell(),
    );
  }
}

class StudioShell extends StatefulWidget {
  const StudioShell({super.key});

  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> {
  final ApiClient _api = ApiClient();
  int _index = 0;

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  void _goToCreate() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(api: _api, onCreate: _goToCreate),
      CreateScreen(api: _api),
      LibraryScreen(api: _api),
      const SettingsScreen(),
    ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_rounded),
              label: 'إنشاء',
            ),
            NavigationDestination(
              icon: Icon(Icons.collections_rounded),
              label: 'مكتبتي',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_rounded),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}
