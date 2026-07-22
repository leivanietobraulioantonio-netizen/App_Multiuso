import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'weather/weather_screen.dart';
import 'colombia/colombia_screen.dart';
import 'iss/iss_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const NexusSuiteApp());
}

class NexusSuiteApp extends StatelessWidget {
  const NexusSuiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexus Suite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7B2CBF),
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      ),
      home: const LauncherScreen(),
    );
  }
}

// ─── Menú principal ──────────────────────────────────────────────────────────
class LauncherScreen extends StatefulWidget {
  const LauncherScreen({super.key});

  @override
  State<LauncherScreen> createState() => _LauncherScreenState();
}

class _LauncherScreenState extends State<LauncherScreen>
    with TickerProviderStateMixin {
  late AnimationController _introCtrl;
  late Animation<double> _titleFade;
  late Animation<double> _subtitleFade;
  late List<Animation<double>> _tileFades;
  late List<Animation<double>> _tileScales;

  final List<_AppEntry> _apps = const [
    _AppEntry(
      icon: Icons.thermostat_rounded,
      title: 'Clima en vivo',
      subtitle: 'Temperatura, viento y presión con gauges animados',
      tag: 'OpenWeatherMap',
      accent: Color(0xFFC77DFF),
    ),
    _AppEntry(
      icon: Icons.travel_explore_rounded,
      title: 'Colombia 360°',
      subtitle: 'Departamentos, regiones y sitios turísticos',
      tag: 'API Colombia',
      accent: Color(0xFFFCD116),
    ),
    _AppEntry(
      icon: Icons.rocket_launch_rounded,
      title: 'Órbita ISS',
      subtitle: 'Ubicación de la estación espacial en tiempo real',
      tag: 'Open Notify',
      accent: Colors.cyanAccent,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));

    _titleFade = CurvedAnimation(
        parent: _introCtrl,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut));
    _subtitleFade = CurvedAnimation(
        parent: _introCtrl,
        curve: const Interval(0.15, 0.55, curve: Curves.easeOut));

    _tileFades = List.generate(3, (i) {
      final start = 0.25 + i * 0.15;
      return CurvedAnimation(
        parent: _introCtrl,
        curve: Interval(start, (start + 0.45).clamp(0.0, 1.0),
            curve: Curves.easeOut),
      );
    });
    _tileScales = List.generate(3, (i) {
      final start = 0.25 + i * 0.15;
      return Tween<double>(begin: 0.85, end: 1).animate(CurvedAnimation(
        parent: _introCtrl,
        curve: Interval(start, (start + 0.45).clamp(0.0, 1.0),
            curve: Curves.easeOutBack),
      ));
    });

    _introCtrl.forward();
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    super.dispose();
  }

  void _openApp(int index) {
    final pages = <Widget>[
      const WeatherScreen(),
      const MainScaffold(),
      const ISSLocationApp(),
    ];
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => pages[index],
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1)
                .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 260),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10021A),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              left: -70,
              bottom: -50,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    const Color(0xFF7B2CBF).withOpacity(0.18),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildTopBar()),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => FadeTransition(
                        opacity: _tileFades[i],
                        child: ScaleTransition(
                          scale: _tileScales[i],
                          child: _buildTile(i, _apps[i]),
                        ),
                      ),
                      childCount: _apps.length,
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _buildFooter()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFC77DFF),
                  ),
                ),
                const SizedBox(width: 8),
                Text('NEXUS SUITE',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.55),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4)),
              ]),
              Icon(Icons.grid_view_rounded,
                  color: Colors.white.withOpacity(0.3), size: 20),
            ],
          ),
          const SizedBox(height: 20),
          FadeTransition(
            opacity: _titleFade,
            child: const Text('Tres apps.\nUn solo lugar.',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -0.5)),
          ),
          const SizedBox(height: 8),
          FadeTransition(
            opacity: _subtitleFade,
            child: Text('Toca una tarjeta para abrir la aplicación',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.45), fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(int index, _AppEntry app) {
    return GestureDetector(
      onTap: () => _openApp(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 5,
              height: 54,
              decoration: BoxDecoration(
                color: app.accent,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: app.accent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(app.icon, color: app.accent, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(app.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(app.subtitle,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 11.5),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Text(app.tag,
                      style: TextStyle(
                          color: app.accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: Colors.white.withOpacity(0.25)),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 18),
      child: Center(
        child: Text(
          'Nexus Suite · construido con Flutter',
          style: TextStyle(
              color: Colors.white.withOpacity(0.2),
              fontSize: 11,
              letterSpacing: 0.3),
        ),
      ),
    );
  }
}

class _AppEntry {
  final IconData icon;
  final String title;
  final String subtitle;
  final String tag;
  final Color accent;

  const _AppEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.accent,
  });
}
