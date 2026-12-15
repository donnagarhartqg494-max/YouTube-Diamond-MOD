import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DiamondApp());
}

const black = Color(0xFF000000);
const panel = Color(0xFF171717);
const muted = Color(0xFFAAAAAA);
const palette = [Color(0xFF00D9FF), Color(0xFF8B5CF6), Color(0xFFFF334B), Color(0xFF31D17C), Color(0xFFFFB020)];

class DiamondApp extends StatefulWidget {
  const DiamondApp({super.key});
  @override
  State<DiamondApp> createState() => _DiamondAppState();
}

class _DiamondAppState extends State<DiamondApp> {
  bool hideShorts = false, compact = false, pip = true, background = false;
  int colorIndex = 0;
  double speed = 1;
  Color get accent => palette[colorIndex];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        hideShorts = p.getBool('hideShorts') ?? false;
        compact = p.getBool('compact') ?? false;
        pip = p.getBool('pip') ?? true;
        background = p.getBool('background') ?? false;
        colorIndex = p.getInt('colorIndex') ?? 0;
        speed = p.getDouble('speed') ?? 1;
      });
    });
  }

  void change(String key, Object value) async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      switch (key) {
        case 'hideShorts': hideShorts = value as bool; break;
        case 'compact': compact = value as bool; break;
        case 'pip': pip = value as bool; break;
        case 'background': background = value as bool; break;
        case 'colorIndex': colorIndex = value as int; break;
        case 'speed': speed = value as double; break;
      }
    });
    if (value is bool) await p.setBool(key, value);
    if (value is int) await p.setInt(key, value);
    if (value is double) await p.setDouble(key, value);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'YouTube Diamond MOD',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true, brightness: Brightness.dark,
      scaffoldBackgroundColor: black,
      colorScheme: ColorScheme.dark(primary: accent, secondary: accent, surface: panel),
      appBarTheme: const AppBarTheme(backgroundColor: black, foregroundColor: Colors.white, elevation: 0),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: black, indicatorColor: accent.withOpacity(.16),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? accent : muted)),
      ),
    ),
    home: MainShell(accent: accent, hideShorts: hideShorts, compact: compact, speed: speed, change: change,
      settings: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsPage(
        accent: accent, colorIndex: colorIndex, hideShorts: hideShorts, compact: compact, pip: pip, background: background, change: change,
      )))),
  );
}

class MainShell extends StatefulWidget {
  final Color accent;
  final bool hideShorts, compact;
  final double speed;
  final void Function(String, Object) change;
  final VoidCallback settings;
  const MainShell({super.key, required this.accent, required this.hideShorts, required this.compact, required this.speed, required this.change, required this.settings});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  void play(String text) {
    final id = YoutubePlayerController.convertUrlToId(text.trim()) ?? (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(text.trim()) ? text.trim() : null);
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Вставь корректную ссылку или ID видео YouTube')));
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPage(id: id, accent: widget.accent, speed: widget.speed, change: widget.change)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeTab(accent: widget.accent, compact: widget.compact, play: play),
      if (!widget.hideShorts) ShortsTab(accent: widget.accent),
      SearchTab(accent: widget.accent, play: play),
      InfoTab(accent: widget.accent, title: 'Подписки', icon: Icons.subscriptions_outlined, message: 'Для синхронизации подписок нужна официальная авторизация Google и YouTube API.'),
      LibraryTab(accent: widget.accent),
    ];
    final nav = <NavigationDestination>[
      const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Главная'),
      if (!widget.hideShorts) const NavigationDestination(icon: Icon(Icons.play_circle_outline), label: 'Shorts'),
      const NavigationDestination(icon: Icon(Icons.search), label: 'Поиск'),
      const NavigationDestination(icon: Icon(Icons.subscriptions_outlined), label: 'Подписки'),
      const NavigationDestination(icon: Icon(Icons.video_library_outlined), label: 'Вы'),
    ];
    if (tab >= pages.length) tab = 0;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Icon(Icons.play_circle_fill_rounded, color: widget.accent, size: 29),
          const SizedBox(width: 7),
          const Text('YouTube', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 21, letterSpacing: -1)),
          const SizedBox(width: 6),
          Text('DIAMOND', style: TextStyle(color: widget.accent, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1)),
        ]),
        actions: [
          IconButton(onPressed: () => setState(() => tab = widget.hideShorts ? 1 : 2), icon: const Icon(Icons.search)),
          IconButton(onPressed: widget.settings, icon: const Icon(Icons.tune_rounded)),
        ],
      ),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: nav),
    );
  }
}

class HomeTab extends StatelessWidget {
  final Color accent;
  final bool compact;
  final void Function(String) play;
  const HomeTab({super.key, required this.accent, required this.compact, required this.play});
  @override
  Widget build(BuildContext context) {
    final input = TextEditingController();
    return ListView(padding: EdgeInsets.all(compact ? 9 : 14), children: [
      SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, children: [
        _chip('Все', true, accent), _chip('Музыка', false, accent), _chip('Игры', false, accent), _chip('Трансляции', false, accent), _chip('Подкасты', false, accent),
      ])),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('DIAMOND EXPERIENCE', style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
        const SizedBox(height: 7),
        const Text('Твой YouTube. Твои правила.', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        const Text('Открой видео и настрой внешний вид приложения.', style: TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 13),
        TextField(controller: input, decoration: InputDecoration(
          hintText: 'Вставь ссылку YouTube', filled: true, fillColor: black,
          prefixIcon: Icon(Icons.link, color: accent),
          suffixIcon: IconButton(icon: Icon(Icons.play_arrow, color: accent), onPressed: () => play(input.text)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
        ), onSubmitted: play),
      ])),
      const SizedBox(height: 18),
      const Text('ТВОИ ВОЗМОЖНОСТИ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 10),
      _card(accent, Icons.ondemand_video, 'Воспроизведение YouTube', 'Открытие видео через официальный YouTube IFrame Player.'),
      _card(accent, Icons.palette_outlined, 'Полная кастомизация', 'Выбор акцентного цвета и компактного интерфейса.'),
      _card(accent, Icons.speed, 'Контроль скорости', 'Скорость от 0.5× до 2× прямо в плеере.'),
      const SizedBox(height: 8),
      const Text('Это не изменённый APK Google. Настоящая персональная лента, вход в аккаунт и подписки требуют официальной интеграции YouTube.', style: TextStyle(color: muted, fontSize: 11, height: 1.5)),
    ]);
  }
  Widget _chip(String text, bool selected, Color color) => Padding(padding: const EdgeInsets.only(right: 7), child: Chip(
    label: Text(text, style: TextStyle(fontSize: 12, color: selected ? black : Colors.white)),
    backgroundColor: selected ? color : panel, side: BorderSide.none, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
  ));
}

Widget _card(Color accent, IconData icon, String title, String subtitle) => Container(
  margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)),
  child: Row(children: [
    Container(width: 42, height: 42, decoration: BoxDecoration(color: accent.withOpacity(.14), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: accent)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
    ])),
  ]),
);

class SearchTab extends StatelessWidget {
  final Color accent;
  final void Function(String) play;
  const SearchTab({super.key, required this.accent, required this.play});
  @override
  Widget build(BuildContext context) {
    final input = TextEditingController();
    return Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Поиск видео', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      const SizedBox(height: 14),
      TextField(controller: input, decoration: InputDecoration(hintText: 'Ссылка или ID видео', filled: true, fillColor: panel,
        prefixIcon: Icon(Icons.search, color: accent), suffixIcon: IconButton(icon: Icon(Icons.arrow_forward, color: accent), onPressed: () => play(input.text)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)), onSubmitted: play),
      const SizedBox(height: 12),
      const Text('Поиск по всему каталогу YouTube и авторизация Google пока не подключены.', style: TextStyle(color: muted, fontSize: 12)),
    ]));
  }
}

class ShortsTab extends StatelessWidget {
  final Color accent;
  const ShortsTab({super.key, required this.accent});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.play_circle_outline, size: 48, color: accent), const SizedBox(height: 10),
    const Text('Shorts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
    const Text('Эту вкладку можно скрыть в настройках.', style: TextStyle(color: muted)),
  ]));
}

class InfoTab extends StatelessWidget {
  final Color accent;
  final String title, message;
  final IconData icon;
  const InfoTab({super.key, required this.accent, required this.title, required this.icon, required this.message});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 48, color: accent), const SizedBox(height: 12),
    Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
    const SizedBox(height: 7), Text(message, textAlign: TextAlign.center, style: const TextStyle(color: muted, height: 1.5)),
  ])));
}

class LibraryTab extends StatelessWidget {
  final Color accent;
  const LibraryTab({super.key, required this.accent});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Вы', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
    const SizedBox(height: 14),
    _card(accent, Icons.history, 'История', 'История просмотров появится после подключения аккаунта.'),
    _card(accent, Icons.playlist_play, 'Плейлисты', 'Личные плейлисты пока не синхронизируются.'),
    _card(accent, Icons.download_outlined, 'Загрузки', 'Приложение не скачивает видео и не извлекает потоки.'),
  ]);
}

class VideoPage extends StatefulWidget {
  final String id;
  final Color accent;
  final double speed;
  final void Function(String, Object) change;
  const VideoPage({super.key, required this.id, required this.accent, required this.speed, required this.change});
  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  late final YoutubePlayerController player;
  late double rate;
  @override
  void initState() {
    super.initState();
    rate = widget.speed;
    player = YoutubePlayerController(params: const YoutubePlayerParams(showControls: true, showFullscreenButton: true, playsInline: true));
    player.loadVideoById(videoId: widget.id);
  }
  @override
  void dispose() { player.close(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Сейчас смотрите')), body: ListView(padding: const EdgeInsets.all(12), children: [
    ClipRRect(borderRadius: BorderRadius.circular(14), child: YoutubePlayer(controller: player)),
    const SizedBox(height: 18),
    const Text('Скорость воспроизведения', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
    const SizedBox(height: 8),
    Wrap(spacing: 7, children: [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0].map((v) => ChoiceChip(
      label: Text(v.toString() + '×'), selected: rate == v, selectedColor: widget.accent.withOpacity(.25),
      onSelected: (_) { setState(() => rate = v); player.setPlaybackRate(v); widget.change('speed', v); },
    )).toList()),
    const SizedBox(height: 14),
    const Text('Видео воспроизводится через YouTube IFrame Player. Доступность зависит от правил YouTube и настроек автора.', style: TextStyle(color: muted, fontSize: 12, height: 1.5)),
  ]));
}

class SettingsPage extends StatelessWidget {
  final Color accent;
  final int colorIndex;
  final bool hideShorts, compact, pip, background;
  final void Function(String, Object) change;
  const SettingsPage({super.key, required this.accent, required this.colorIndex, required this.hideShorts, required this.compact, required this.pip, required this.background, required this.change});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Diamond Settings')), body: ListView(padding: const EdgeInsets.all(16), children: [
    const Text('КАСТОМИЗАЦИЯ', style: TextStyle(color: muted, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
    const SizedBox(height: 12),
    Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Акцентный цвет', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 13),
      Row(children: List.generate(palette.length, (i) => Expanded(child: GestureDetector(onTap: () => change('colorIndex', i), child: Container(
        margin: const EdgeInsets.only(right: 8), height: 38,
        decoration: BoxDecoration(color: palette[i], shape: BoxShape.circle, border: Border.all(color: i == colorIndex ? Colors.white : Colors.transparent, width: 3)),
        child: i == colorIndex ? const Icon(Icons.check, color: black) : null,
      ))))),
    ])),
    SwitchListTile(value: compact, activeColor: accent, title: const Text('Компактный интерфейс'), subtitle: const Text('Уменьшенные отступы'), onChanged: (v) => change('compact', v)),
    SwitchListTile(value: hideShorts, activeColor: accent, title: const Text('Скрывать Shorts'), subtitle: const Text('Убирает вкладку Shorts из нижнего меню'), onChanged: (v) => change('hideShorts', v)),
    const Divider(color: Colors.white12, height: 28),
    const Text('ВОСПРОИЗВЕДЕНИЕ', style: TextStyle(color: muted, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
    SwitchListTile(value: pip, activeColor: accent, title: const Text('Picture-in-Picture'), subtitle: const Text('Предпочтение; зависит от Android и YouTube'), onChanged: (v) => change('pip', v)),
    SwitchListTile(value: background, activeColor: accent, title: const Text('Фоновое воспроизведение'), subtitle: const Text('Предпочтение; не снимает ограничения YouTube'), onChanged: (v) => change('background', v)),
    const SizedBox(height: 12),
    Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(13)), child: const Text(
      'Это самостоятельное приложение со встроенным YouTube IFrame Player, а не изменённый официальный APK. Вход Google, персональная лента, поиск по каталогу и синхронизация подписок пока не подключены. Переключатели PiP и фонового режима сохраняют предпочтения, но не обходят ограничения платформы. Реклама и платные функции YouTube не блокируются.',
      style: TextStyle(color: muted, fontSize: 11, height: 1.5),
    )),
    const SizedBox(height: 20),
    const Center(child: Text('YOUTUBE DIAMOND MOD • 0.2.0', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.1))),
  ]));
}
