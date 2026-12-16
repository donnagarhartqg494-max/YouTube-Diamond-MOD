import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DiamondApp());
}

const accentPalette = <Color>[
  Color(0xFF00D9FF), Color(0xFF8B5CF6), Color(0xFFFF334B),
  Color(0xFF31D17C), Color(0xFFFFB020), Color(0xFFFF70B7),
  Color(0xFF3B82F6), Color(0xFFFFFFFF),
];

class DiamondApp extends StatefulWidget {
  const DiamondApp({super.key});
  @override
  State<DiamondApp> createState() => _DiamondAppState();
}

class _DiamondAppState extends State<DiamondApp> {
  int accentIndex = 0;
  ThemeMode themeMode = ThemeMode.dark;
  bool desktopMode = false;
  bool useBrowser = false;
  bool confirmBrowser = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      accentIndex = p.getInt('accentIndex') ?? 0;
      final mode = p.getString('themeMode') ?? 'dark';
      themeMode = mode == 'light' ? ThemeMode.light : mode == 'system' ? ThemeMode.system : ThemeMode.dark;
      desktopMode = p.getBool('desktopMode') ?? false;
      useBrowser = p.getBool('useBrowser') ?? false;
      confirmBrowser = p.getBool('confirmBrowser') ?? false;
    });
  }

  Future<void> _save(String key, Object value) async {
    final p = await SharedPreferences.getInstance();
    if (value is bool) await p.setBool(key, value);
    if (value is int) await p.setInt(key, value);
    if (value is String) await p.setString(key, value);
  }

  void setAccent(int v) { setState(() => accentIndex = v); _save('accentIndex', v); }
  void setTheme(ThemeMode v) {
    setState(() => themeMode = v);
    _save('themeMode', v == ThemeMode.light ? 'light' : v == ThemeMode.system ? 'system' : 'dark');
  }
  void setDesktop(bool v) { setState(() => desktopMode = v); _save('desktopMode', v); }
  void setBrowser(bool v) { setState(() => useBrowser = v); _save('useBrowser', v); }
  void setConfirm(bool v) { setState(() => confirmBrowser = v); _save('confirmBrowser', v); }

  @override
  Widget build(BuildContext context) {
    final accent = accentPalette[accentIndex.clamp(0, accentPalette.length - 1)];
    return MaterialApp(
      title: 'YouTube Diamond MOD',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(useMaterial3: true, brightness: Brightness.light, colorSchemeSeed: accent),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorSchemeSeed: accent),
      home: MainShell(
        accent: accent, accentIndex: accentIndex, themeMode: themeMode,
        desktopMode: desktopMode, useBrowser: useBrowser, confirmBrowser: confirmBrowser,
        onAccent: setAccent, onTheme: setTheme, onDesktop: setDesktop,
        onBrowser: setBrowser, onConfirm: setConfirm,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final Color accent;
  final int accentIndex;
  final ThemeMode themeMode;
  final bool desktopMode, useBrowser, confirmBrowser;
  final ValueChanged<int> onAccent;
  final ValueChanged<ThemeMode> onTheme;
  final ValueChanged<bool> onDesktop, onBrowser, onConfirm;

  const MainShell({
    super.key, required this.accent, required this.accentIndex,
    required this.themeMode, required this.desktopMode, required this.useBrowser,
    required this.confirmBrowser, required this.onAccent, required this.onTheme,
    required this.onDesktop, required this.onBrowser, required this.onConfirm,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  int progress = 0;
  bool loading = true;
  String? pageError;
  late WebViewController web;
  static const mobileUrl = 'https://m.youtube.com/';

  @override
  void initState() {
    super.initState();
    _createWebView();
    if (widget.useBrowser) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openBrowser());
    }
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.desktopMode != widget.desktopMode) _createWebView();
    if (!oldWidget.useBrowser && widget.useBrowser) _openBrowser();
  }

  void _createWebView() {
    loading = true;
    pageError = null;
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0F0F0F))
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) { if (mounted) setState(() => progress = value); },
        onPageStarted: (_) { if (mounted) setState(() { loading = true; pageError = null; }); },
        onPageFinished: (_) { if (mounted) setState(() { loading = false; progress = 100; }); },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() { loading = false; pageError = 'YouTube не загрузился: ${error.description}'; });
          }
        },
        onHttpError: (error) {
          final response = error.response;
          if (mounted && response != null && response.statusCode >= 400) {
            setState(() {
              loading = false;
              pageError = 'YouTube вернул ошибку HTTP ${response.statusCode}.';
            });
          }
        },
      ));
    if (widget.desktopMode) {
      web.setUserAgent('Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36');
      web.loadRequest(Uri.parse('https://www.youtube.com/'));
    } else {
      web.setUserAgent(null);
      web.loadRequest(Uri.parse(mobileUrl));
    }
    if (mounted) setState(() {});
  }

  Future<void> _reload() async {
    if (mounted) setState(() { loading = true; pageError = null; progress = 0; });
    await web.reload();
  }

  Future<void> _openBrowser() async {
    final uri = Uri.parse('https://m.youtube.com/');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось открыть браузер.')));
    }
  }

  Future<void> _clearWebData() async {
    await web.clearCache();
    await web.clearLocalStorage();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Кэш и локальные данные очищены. Перезагружаю YouTube.')));
    await _reload();
  }

  Future<void> _openBrowserFromSettings() async {
    if (widget.confirmBrowser) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Открыть YouTube в браузере?'),
          content: const Text('Откроется обычный YouTube в установленном браузере.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Открыть')),
          ],
        ),
      );
      if (yes != true) return;
    }
    await _openBrowser();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(children: [
        const Icon(Icons.play_circle_fill_rounded, color: Color(0xFFFF0033), size: 27),
        const SizedBox(width: 7),
        const Text('YouTube', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.7)),
        const SizedBox(width: 6),
        Text('DIAMOND', style: TextStyle(color: widget.accent, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
      ]),
      actions: [
        if (tab == 0) IconButton(tooltip: 'Обновить', onPressed: _reload, icon: const Icon(Icons.refresh)),
        if (tab == 0) IconButton(tooltip: 'Открыть в браузере', onPressed: _openBrowser, icon: const Icon(Icons.open_in_browser)),
      ],
    ),
    body: IndexedStack(index: tab, children: [
      Stack(children: [
        WebViewWidget(controller: web),
        if (loading) Positioned(top: 0, left: 0, right: 0, child: LinearProgressIndicator(value: progress == 0 ? null : progress / 100, minHeight: 2, color: widget.accent)),
        if (pageError != null) Center(child: Container(
          margin: const EdgeInsets.all(22), padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.wifi_off_rounded, size: 42, color: widget.accent),
            const SizedBox(height: 12),
            const Text('Не получилось открыть YouTube', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(pageError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _reload, icon: const Icon(Icons.refresh), label: const Text('Повторить')),
            TextButton(onPressed: _openBrowser, child: const Text('Открыть в браузере')),
          ]),
        )),
      ]),
      DiamondSettingsPage(
        accent: widget.accent, accentIndex: widget.accentIndex, themeMode: widget.themeMode,
        desktopMode: widget.desktopMode, useBrowser: widget.useBrowser, confirmBrowser: widget.confirmBrowser,
        onAccent: widget.onAccent, onTheme: widget.onTheme, onDesktop: widget.onDesktop,
        onBrowser: widget.onBrowser, onConfirm: widget.onConfirm,
        clearData: _clearWebData, openBrowser: _openBrowserFromSettings, reload: _reload,
      ),
    ]),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (value) => setState(() => tab = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.smart_display_outlined), selectedIcon: Icon(Icons.smart_display), label: 'YouTube'),
        NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'Diamond'),
      ],
    ),
  );
}

class DiamondSettingsPage extends StatelessWidget {
  final Color accent;
  final int accentIndex;
  final ThemeMode themeMode;
  final bool desktopMode, useBrowser, confirmBrowser;
  final ValueChanged<int> onAccent;
  final ValueChanged<ThemeMode> onTheme;
  final ValueChanged<bool> onDesktop, onBrowser, onConfirm;
  final VoidCallback clearData, openBrowser, reload;

  const DiamondSettingsPage({
    super.key, required this.accent, required this.accentIndex, required this.themeMode,
    required this.desktopMode, required this.useBrowser, required this.confirmBrowser,
    required this.onAccent, required this.onTheme, required this.onDesktop,
    required this.onBrowser, required this.onConfirm, required this.clearData,
    required this.openBrowser, required this.reload,
  });

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
    children: [
      const Text('DIAMOND SETTINGS', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: .3)),
      const SizedBox(height: 4),
      const Text('Настрой приложение под себя.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 22),
      _section('ВНЕШНИЙ ВИД'),
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Акцентный цвет', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 13),
        Wrap(spacing: 12, runSpacing: 12, children: List.generate(accentPalette.length, (i) => GestureDetector(
          onTap: () => onAccent(i),
          child: Container(width: 38, height: 38, decoration: BoxDecoration(
            color: accentPalette[i], shape: BoxShape.circle,
            border: Border.all(color: i == accentIndex ? Theme.of(context).colorScheme.onSurface : Colors.transparent, width: 3),
          ), child: i == accentIndex ? const Icon(Icons.check, color: Colors.black, size: 19) : null),
        ))),
      ]))),
      const SizedBox(height: 8),
      Card(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Column(children: [
        const Align(alignment: Alignment.centerLeft, child: Text('Тема приложения', style: TextStyle(fontWeight: FontWeight.w700))),
        RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, dense: true, value: ThemeMode.dark, groupValue: themeMode, onChanged: (v) { if (v != null) onTheme(v); }, title: const Text('Тёмная')),
        RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, dense: true, value: ThemeMode.light, groupValue: themeMode, onChanged: (v) { if (v != null) onTheme(v); }, title: const Text('Светлая')),
        RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, dense: true, value: ThemeMode.system, groupValue: themeMode, onChanged: (v) { if (v != null) onTheme(v); }, title: const Text('Как в системе')),
      ]))),
      const SizedBox(height: 18),
      _section('YOUTUBE'),
      SwitchListTile(contentPadding: EdgeInsets.zero, value: desktopMode, activeColor: accent, title: const Text('Версия для компьютера'), subtitle: const Text('Перезагрузит YouTube с настольным видом.'), onChanged: onDesktop),
      SwitchListTile(contentPadding: EdgeInsets.zero, value: useBrowser, activeColor: accent, title: const Text('Открывать YouTube в браузере'), subtitle: const Text('Самый надёжный вариант, если встроенная страница пустая.'), onChanged: onBrowser),
      SwitchListTile(contentPadding: EdgeInsets.zero, value: confirmBrowser, activeColor: accent, title: const Text('Подтверждать открытие браузера'), onChanged: onConfirm),
      const SizedBox(height: 12),
      _section('ОБСЛУЖИВАНИЕ'),
      Card(child: Column(children: [
        ListTile(leading: Icon(Icons.refresh, color: accent), title: const Text('Перезагрузить YouTube'), onTap: reload),
        const Divider(height: 1),
        ListTile(leading: Icon(Icons.cleaning_services_outlined, color: accent), title: const Text('Очистить кэш и данные сайта'), subtitle: const Text('Может потребоваться войти снова.'), onTap: () async {
          final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
            title: const Text('Очистить данные?'),
            content: const Text('Это удалит кэш и локальные данные YouTube внутри приложения.'),
            actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Очистить'))],
          ));
          if (ok == true) clearData();
        }),
        const Divider(height: 1),
        ListTile(leading: Icon(Icons.open_in_browser, color: accent), title: const Text('Открыть YouTube сейчас'), onTap: openBrowser),
      ])),
      const SizedBox(height: 16),
      _section('О ПРИЛОЖЕНИИ'),
      const Text('YouTube Diamond MOD открывает официальный сайт YouTube. Это не модифицированный APK Google. Настройки внешнего вида относятся к оболочке Diamond; настройки рекомендаций, подписок, истории и аккаунта управляются самим YouTube.', style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.5)),
      const SizedBox(height: 14),
      Center(child: Text('YOUTUBE DIAMOND MOD • 1.1.0', style: TextStyle(color: Colors.grey.shade600, fontSize: 10, letterSpacing: 1))),
    ],
  );

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Text(text, style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
  );
}
