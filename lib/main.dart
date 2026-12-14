import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DiamondApp());
}

const cyan = Color(0xFF00E5FF);
const bg = Color(0xFF000000);
const panel = Color(0xFF101416);

class DiamondApp extends StatefulWidget {
  const DiamondApp({super.key});
  @override
  State<DiamondApp> createState() => _DiamondAppState();
}

class _DiamondAppState extends State<DiamondApp> {
  bool hideShorts = true;
  bool compactUi = false;
  bool backgroundAudio = false;
  bool pipEnabled = true;
  bool adPreferences = false;
  double playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      hideShorts = p.getBool('hideShorts') ?? true;
      compactUi = p.getBool('compactUi') ?? false;
      backgroundAudio = p.getBool('backgroundAudio') ?? false;
      pipEnabled = p.getBool('pipEnabled') ?? true;
      adPreferences = p.getBool('adPreferences') ?? false;
      playbackSpeed = p.getDouble('playbackSpeed') ?? 1.0;
    });
  }

  Future<void> _save(String key, Object value) async {
    final p = await SharedPreferences.getInstance();
    if (value is bool) await p.setBool(key, value);
    if (value is double) await p.setDouble(key, value);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'YouTube Diamond MOD',
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: cyan, secondary: cyan, surface: panel,
      ),
      appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: Colors.white),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? cyan : Colors.grey),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? cyan.withOpacity(.35) : Colors.white12),
      ),
      sliderTheme: const SliderThemeData(activeTrackColor: cyan, thumbColor: cyan),
    ),
    home: HomePage(
      hideShorts: hideShorts,
      compactUi: compactUi,
      backgroundAudio: backgroundAudio,
      pipEnabled: pipEnabled,
      adPreferences: adPreferences,
      playbackSpeed: playbackSpeed,
      onChanged: (key, value) {
        setState(() {
          switch (key) {
            case 'hideShorts': hideShorts = value as bool; break;
            case 'compactUi': compactUi = value as bool; break;
            case 'backgroundAudio': backgroundAudio = value as bool; break;
            case 'pipEnabled': pipEnabled = value as bool; break;
            case 'adPreferences': adPreferences = value as bool; break;
            case 'playbackSpeed': playbackSpeed = value as double; break;
          }
        });
        _save(key, value);
      },
    ),
  );
}

class HomePage extends StatefulWidget {
  final bool hideShorts, compactUi, backgroundAudio, pipEnabled, adPreferences;
  final double playbackSpeed;
  final void Function(String, Object) onChanged;
  const HomePage({
    super.key, required this.hideShorts, required this.compactUi,
    required this.backgroundAudio, required this.pipEnabled,
    required this.adPreferences, required this.playbackSpeed,
    required this.onChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final YoutubePlayerController _player;
  final _url = TextEditingController();
  String? _videoId;

  @override
  void initState() {
    super.initState();
    _player = YoutubePlayerController(
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
        playsInline: true,
      ),
    );
  }

  void _loadVideo(String value) {
    final id = YoutubePlayerController.convertUrlToId(value.trim());
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось распознать ссылку YouTube')),
      );
      return;
    }
    setState(() => _videoId = id);
    _player.loadVideoById(videoId: id);
  }

  @override
  void dispose() {
    _url.dispose();
    _player.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.compactUi;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: const Row(children: [
          Icon(Icons.play_circle_fill_rounded, color: cyan, size: 28),
          SizedBox(width: 9),
          Text('YouTube Diamond MOD', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Настройки',
            icon: const Icon(Icons.tune_rounded, color: cyan),
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => SettingsPage(widget: widget),
            )),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(compact ? 10 : 16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: panel, borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cyan.withOpacity(.22)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('СМОТРИ. НАСТРАИВАЙ. НАСЛАЖДАЙСЯ.',
                style: TextStyle(color: cyan, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
              const SizedBox(height: 7),
              const Text('Твой тёмный YouTube-компаньон',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text('AMOLED Black  •  Cyan edition',
                style: TextStyle(color: Colors.white.withOpacity(.55), fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 16),
          const Text('ВИДЕО', style: TextStyle(fontSize: 12, color: cyan, fontWeight: FontWeight.bold, letterSpacing: 1.3)),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: _videoId == null
                ? const ColoredBox(color: panel, child: Center(child: Text('Вставь ссылку на YouTube')))
                : YoutubePlayer(controller: _player),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _url,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Вставь ссылку YouTube',
              filled: true, fillColor: panel,
              prefixIcon: const Icon(Icons.link, color: cyan),
              suffixIcon: IconButton(
                icon: const Icon(Icons.play_arrow_rounded, color: cyan),
                onPressed: () => _loadVideo(_url.text),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            onSubmitted: _loadVideo,
          ),
          const SizedBox(height: 18),
          _sectionTitle('БЫСТРЫЕ НАСТРОЙКИ'),
          _settingTile(Icons.speed_rounded, 'Скорость воспроизведения',
            '${widget.playbackSpeed.toStringAsFixed(2)}×',
            trailing: DropdownButton<double>(
              value: widget.playbackSpeed,
              dropdownColor: panel,
              underline: const SizedBox(),
              items: [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0].map((v) =>
                DropdownMenuItem(value: v, child: Text('${v}×'))).toList(),
              onChanged: (v) { if (v != null) { widget.onChanged('playbackSpeed', v); _player.setPlaybackRate(v); } },
            )),
          _settingTile(Icons.video_library_outlined, 'Скрывать Shorts', 'Настройка интерфейса',
            trailing: Switch(value: widget.hideShorts, onChanged: (v) => widget.onChanged('hideShorts', v))),
          _settingTile(Icons.video_settings_outlined, 'Picture-in-Picture', 'Зависит от ОС и плеера',
            trailing: Switch(value: widget.pipEnabled, onChanged: (v) => widget.onChanged('pipEnabled', v))),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)),
            child: const Text(
              'Важно: это стартовый клиент на базе официального YouTube IFrame Player. Фоновое воспроизведение и PiP зависят от ограничений YouTube, iOS и Android. Переключатели сохраняют предпочтения, но сами по себе не обходят эти ограничения.',
              style: TextStyle(color: Colors.white60, fontSize: 11, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String s) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(s, style: const TextStyle(fontSize: 12, color: cyan, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
  );

  Widget _settingTile(IconData icon, String title, String subtitle, {required Widget trailing}) =>
    Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(icon, color: cyan, size: 21), const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ])),
        trailing,
      ]),
    );
}

class SettingsPage extends StatelessWidget {
  final HomePage widget;
  const SettingsPage({super.key, required this.widget});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Настройки')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('ВНЕШНИЙ ВИД', style: TextStyle(color: cyan, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      const SizedBox(height: 10),
      SwitchListTile(
        value: widget.compactUi, activeColor: cyan,
        title: const Text('Компактный интерфейс'),
        subtitle: const Text('Уменьшенные отступы'),
        onChanged: (v) => widget.onChanged('compactUi', v),
      ),
      const Divider(color: Colors.white12),
      const Text('ВОСПРОИЗВЕДЕНИЕ', style: TextStyle(color: cyan, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      SwitchListTile(
        value: widget.backgroundAudio, activeColor: cyan,
        title: const Text('Фоновое воспроизведение'),
        subtitle: const Text('Предпочтение; фактическая работа зависит от платформы и YouTube'),
        onChanged: (v) => widget.onChanged('backgroundAudio', v),
      ),
      SwitchListTile(
        value: widget.pipEnabled, activeColor: cyan,
        title: const Text('Picture-in-Picture'),
        subtitle: const Text('Предпочтение режима мини-плеера'),
        onChanged: (v) => widget.onChanged('pipEnabled', v),
      ),
      SwitchListTile(
        value: widget.adPreferences, activeColor: cyan,
        title: const Text('Настройки рекламы'),
        subtitle: const Text('Не блокирует рекламу YouTube; управление доступными настройками'),
        onChanged: (v) => widget.onChanged('adPreferences', v),
      ),
      SwitchListTile(
        value: widget.hideShorts, activeColor: cyan,
        title: const Text('Скрывать Shorts'),
        subtitle: const Text('Скрывает пункт в интерфейсе приложения, если он отображается'),
        onChanged: (v) => widget.onChanged('hideShorts', v),
      ),
      const SizedBox(height: 16),
      const Text('YouTube Diamond MOD • 0.1.0',
        textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11)),
    ]),
  );
}
