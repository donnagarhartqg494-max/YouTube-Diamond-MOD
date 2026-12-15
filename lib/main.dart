import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DiamondApp());
}

const palette = <Color>[
  Color(0xFF00D9FF),
  Color(0xFF8B5CF6),
  Color(0xFFFF334B),
  Color(0xFF31D17C),
  Color(0xFFFFB020),
];

class DiamondApp extends StatefulWidget {
  const DiamondApp({super.key});
  @override
  State<DiamondApp> createState() => _DiamondAppState();
}

class _DiamondAppState extends State<DiamondApp> {
  int colorIndex = 0;
  bool darkSettings = true;
  Color get accent => palette[colorIndex];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (!mounted) return;
      setState(() {
        colorIndex = prefs.getInt('colorIndex') ?? 0;
        darkSettings = prefs.getBool('darkSettings') ?? true;
      });
    });
  }

  Future<void> saveColor(int value) async {
    setState(() => colorIndex = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('colorIndex', value);
  }

  Future<void> saveDark(bool value) async {
    setState(() => darkSettings = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkSettings', value);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'YouTube Diamond MOD',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: darkSettings ? Brightness.dark : Brightness.light,
      colorSchemeSeed: accent,
    ),
    home: MainShell(
      accent: accent,
      colorIndex: colorIndex,
      darkSettings: darkSettings,
      onColorChanged: saveColor,
      onDarkChanged: saveDark,
    ),
  );
}

class MainShell extends StatefulWidget {
  final Color accent;
  final int colorIndex;
  final bool darkSettings;
  final ValueChanged<int> onColorChanged;
  final ValueChanged<bool> onDarkChanged;
  const MainShell({
    super.key,
    required this.accent,
    required this.colorIndex,
    required this.darkSettings,
    required this.onColorChanged,
    required this.onDarkChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  late final WebViewController web;

  @override
  void initState() {
    super.initState();
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36')
      ..setBackgroundColor(const Color(0xFF0F0F0F))
      ..setNavigationDelegate(NavigationDelegate(
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Не удалось загрузить YouTube. Проверь интернет и нажми обновить.')),
            );
          }
        },
      ))
      ..loadRequest(Uri.parse('https://www.youtube.com/'));
  }

  Future<void> openInBrowser() async {
    final uri = Uri.parse('https://www.youtube.com/');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть браузер.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(children: [
        const Icon(Icons.play_circle_filled, color: Color(0xFFFF0033), size: 28),
        const SizedBox(width: 7),
        const Text('YouTube', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.7)),
        const SizedBox(width: 6),
        Text('DIAMOND', style: TextStyle(color: widget.accent, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
      ]),
      actions: [
        if (tab == 0) IconButton(
          tooltip: 'Обновить YouTube',
          onPressed: () => web.reload(),
          icon: const Icon(Icons.refresh),
        ),
        if (tab == 0) IconButton(
          tooltip: 'Открыть в браузере',
          onPressed: openInBrowser,
          icon: const Icon(Icons.open_in_browser),
        ),
      ],
    ),
    body: IndexedStack(
      index: tab,
      children: [
        WebViewWidget(controller: web),
        DiamondSettingsPage(
          accent: widget.accent,
          colorIndex: widget.colorIndex,
          darkSettings: widget.darkSettings,
          onColorChanged: widget.onColorChanged,
          onDarkChanged: widget.onDarkChanged,
          openBrowser: openInBrowser,
        ),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (value) => setState(() => tab = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.smart_display_outlined), selectedIcon: Icon(Icons.smart_display), label: 'YouTube'),
        NavigationDestination(icon: Icon(Icons.tune), label: 'Diamond'),
      ],
    ),
  );
}

class DiamondSettingsPage extends StatelessWidget {
  final Color accent;
  final int colorIndex;
  final bool darkSettings;
  final ValueChanged<int> onColorChanged;
  final ValueChanged<bool> onDarkChanged;
  final VoidCallback openBrowser;

  const DiamondSettingsPage({
    super.key,
    required this.accent,
    required this.colorIndex,
    required this.darkSettings,
    required this.onColorChanged,
    required this.onDarkChanged,
    required this.openBrowser,
  });

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const Text('DIAMOND SETTINGS', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 0.4)),
      const SizedBox(height: 5),
      const Text('Настройки приложения отдельно от YouTube.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 24),
      const Text('АКЦЕНТНЫЙ ЦВЕТ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
      const SizedBox(height: 12),
      Row(children: List.generate(palette.length, (index) => Expanded(
        child: GestureDetector(
          onTap: () => onColorChanged(index),
          child: Container(
            margin: const EdgeInsets.only(right: 9),
            height: 42,
            decoration: BoxDecoration(
              color: palette[index],
              shape: BoxShape.circle,
              border: Border.all(color: index == colorIndex ? Theme.of(context).colorScheme.onSurface : Colors.transparent, width: 3),
            ),
            child: index == colorIndex ? const Icon(Icons.check, color: Colors.black) : null,
          ),
        ),
      ))),
      const SizedBox(height: 16),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: darkSettings,
        activeColor: accent,
        title: const Text('Тёмная тема настроек'),
        subtitle: const Text('Меняет оформление вкладки Diamond.'),
        onChanged: onDarkChanged,
      ),
      const SizedBox(height: 16),
      Card(child: ListTile(
        leading: Icon(Icons.open_in_browser, color: accent),
        title: const Text('Открыть YouTube в браузере'),
        subtitle: const Text('Полезно, если вход Google не работает во встроенном окне.'),
        onTap: openBrowser,
      )),
      const SizedBox(height: 12),
      const Text(
        'YouTube загружается с официального сайта m.youtube.com. Это не изменённый APK YouTube. Google может запрещать вход в аккаунт во встроенных окнах; в таком случае используй кнопку открытия в браузере. Вход, рекомендации, Shorts, подписки и история зависят от самого YouTube и доступности функций сайта.',
        style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.5),
      ),
      const SizedBox(height: 20),
      Center(child: Text('YOUTUBE DIAMOND MOD • 1.0.0', style: TextStyle(color: Colors.grey.shade600, fontSize: 10, letterSpacing: 1))),
    ],
  );
}
