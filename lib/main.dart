import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const SortApp());
}

class SortApp extends StatelessWidget {
  const SortApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const MainMenuScreen(),
    );
  }
}

// ─── Shared game state ────────────────────────────────────────────────────────
class GameState {
  static int highScore = 0;
  static int totalSCC = 0;
}

// ─── Data classes ─────────────────────────────────────────────────────────────
class FallingShape {
  final String type;
  final Color color;
  final String colorName;
  double x;
  double y;

  FallingShape({
    required this.type,
    required this.color,
    required this.colorName,
    required this.x,
    required this.y,
  });
}

class DropZone {
  final String colorName;
  final Color color;
  final String type;
  double x;
  double moveSpeed;
  bool movingRight;

  DropZone({
    required this.colorName,
    required this.color,
    required this.type,
    required this.x,
    required this.moveSpeed,
    required this.movingRight,
  });
}

class FloatingCoin {
  double x;
  double y;
  double opacity;
  FloatingCoin({required this.x, required this.y}) : opacity = 1.0;
}

class Star {
  final double x, y, radius, opacity;
  double twinkle;
  Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.opacity,
  }) : twinkle = opacity;
}

class Planet {
  final double x, y, radius;
  final Color color;
  const Planet({
    required this.x,
    required this.y,
    required this.radius,
    required this.color,
  });
}

// ─── Level config ─────────────────────────────────────────────────────────────
class LevelConfig {
  final String ruleLabel;
  final int colorCount;
  final int typeCount;
  final int zoneCount;
  final double fallSpeed;
  final int spawnMs;
  final double zoneMoveSpeed;
  final Color bgTop;
  final Color bgBottom;
  final bool showPlanets;

  const LevelConfig({
    required this.ruleLabel,
    required this.colorCount,
    required this.typeCount,
    required this.zoneCount,
    required this.fallSpeed,
    required this.spawnMs,
    required this.zoneMoveSpeed,
    required this.bgTop,
    required this.bgBottom,
    this.showPlanets = false,
  });
}

const List<LevelConfig> kLevels = [
  LevelConfig(
    ruleLabel: 'Sort by Color & Shape',
    colorCount: 3,
    typeCount: 1,
    zoneCount: 3,
    fallSpeed: 2.0,
    spawnMs: 2200,
    zoneMoveSpeed: 0,
    bgTop: Color(0xFF0D0D1A),
    bgBottom: Color(0xFF1A1A2E),
  ),
  LevelConfig(
    ruleLabel: 'Sort by Color & Shape',
    colorCount: 3,
    typeCount: 2,
    zoneCount: 4,
    fallSpeed: 3.0,
    spawnMs: 1800,
    zoneMoveSpeed: 1.2,
    bgTop: Color(0xFF0A0A2A),
    bgBottom: Color(0xFF0D1B4A),
  ),
  LevelConfig(
    ruleLabel: 'Sort by Color & Shape',
    colorCount: 4,
    typeCount: 2,
    zoneCount: 5,
    fallSpeed: 3.8,
    spawnMs: 1500,
    zoneMoveSpeed: 2.2,
    bgTop: Color(0xFF050520),
    bgBottom: Color(0xFF0A0A3A),
    showPlanets: true,
  ),
  LevelConfig(
    ruleLabel: 'Sort by Color & Shape',
    colorCount: 4,
    typeCount: 3,
    zoneCount: 6,
    fallSpeed: 4.5,
    spawnMs: 1200,
    zoneMoveSpeed: 3.2,
    bgTop: Color(0xFF020210),
    bgBottom: Color(0xFF080830),
    showPlanets: true,
  ),
  LevelConfig(
    ruleLabel: 'Sort by Color & Shape',
    colorCount: 5,
    typeCount: 3,
    zoneCount: 8,
    fallSpeed: 5.5,
    spawnMs: 1000,
    zoneMoveSpeed: 4.5,
    bgTop: Color(0xFF000008),
    bgBottom: Color(0xFF050520),
    showPlanets: true,
  ),
];

const List<int> kLevelThresholds = [10, 25, 45, 70, 9999];

// ═══════════════════════════════════════════════════════════════════════════════
// MAIN MENU SCREEN
// ═══════════════════════════════════════════════════════════════════════════════
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});
  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with TickerProviderStateMixin {
  final Random _rng = Random();
  late List<Star> _stars;
  late List<Planet> _planets;
  Timer? _twinkleTimer;

  late AnimationController _titleCtrl;
  late Animation<double> _titleAnim;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _generateBg();

    _titleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _titleAnim = CurvedAnimation(parent: _titleCtrl, curve: Curves.elasticOut);
    _titleCtrl.forward();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      lowerBound: 0.95,
      upperBound: 1.05,
    )..repeat(reverse: true);
    _pulseAnim = _pulseCtrl;

    _twinkleTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      setState(() {
        for (final s in _stars) {
          s.twinkle = (s.opacity + (_rng.nextDouble() - 0.5) * 0.15).clamp(
            0.1,
            1.0,
          );
        }
      });
    });
  }

  void _generateBg() {
    _stars = List.generate(
      100,
      (_) => Star(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        radius: _rng.nextDouble() * 1.8 + 0.3,
        opacity: _rng.nextDouble() * 0.65 + 0.35,
      ),
    );
    _planets = List.generate(
      3,
      (_) => Planet(
        x: _rng.nextDouble(),
        y: _rng.nextDouble() * 0.6,
        radius: _rng.nextDouble() * 22 + 8,
        color: [
          Colors.deepPurple,
          Colors.teal,
          Colors.indigo,
          Colors.blueGrey,
        ][_rng.nextInt(4)].withOpacity(0.45),
      ),
    );
  }

  @override
  void dispose() {
    _twinkleTimer?.cancel();
    _titleCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _startGame() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const GameScreen(),
        transitionDuration: const Duration(milliseconds: 500),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  void _openSettings() {
    showDialog(context: context, builder: (_) => const SettingsDialog());
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Background
          CustomPaint(
            size: size,
            painter: _BgPainter(
              topColor: const Color(0xFF0D0D1A),
              bottomColor: const Color(0xFF1A1A2E),
              stars: _stars,
              planets: _planets,
              useTwinkle: true,
            ),
          ),

          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),

                // Title
                ScaleTransition(
                  scale: _titleAnim,
                  child: Column(
                    children: [
                      // Glow effect
                      Text(
                        'SORT',
                        style: TextStyle(
                          fontSize: 80,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 12,
                          foreground: Paint()
                            ..shader = const LinearGradient(
                              colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                            ).createShader(const Rect.fromLTWH(0, 0, 300, 100)),
                          shadows: [
                            Shadow(
                              color: Colors.amber.withOpacity(0.6),
                              blurRadius: 30,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Shape · Color · Speed',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.5),
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 2),

                // High Score & SCC
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _statBox('🏆', 'Best', '${GameState.highScore}'),
                    const SizedBox(width: 24),
                    _statBox('💰', 'SCC', '${GameState.totalSCC}'),
                  ],
                ),

                const SizedBox(height: 48),

                // Play button
                ScaleTransition(
                  scale: _pulseAnim,
                  child: GestureDetector(
                    onTap: _startGame,
                    child: Container(
                      width: 180,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'PLAY',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                            letterSpacing: 4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Settings button
                GestureDetector(
                  onTap: _openSettings,
                  child: Container(
                    width: 180,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: const Center(
                      child: Text(
                        '⚙️  Settings',
                        style: TextStyle(fontSize: 16, color: Colors.white70),
                      ),
                    ),
                  ),
                ),

                const Spacer(flex: 3),

                // Version
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    'v1.0.0',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.25),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String emoji, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          Text(
            '$emoji $value',
            style: const TextStyle(
              fontSize: 20,
              color: Colors.amber,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SETTINGS DIALOG
// ═══════════════════════════════════════════════════════════════════════════════
class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            // Coming soon items
            _settingRow('🔊', 'Sound Effects', 'Coming soon'),
            const SizedBox(height: 12),
            _settingRow('🎵', 'Music', 'Coming soon'),
            const SizedBox(height: 12),
            _settingRow('🌙', 'Dark Mode', 'Always on'),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(color: Colors.amber, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingRow(String emoji, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$emoji  $label',
          style: const TextStyle(fontSize: 16, color: Colors.white70),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.4)),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// GAME SCREEN
// ═══════════════════════════════════════════════════════════════════════════════
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  final Random _rng = Random();

  final List<FallingShape> _shapes = [];
  final List<FloatingCoin> _coins = [];
  List<DropZone> _zones = [];

  int _score = 0;
  int _lives = 3;
  int _scc = 0;
  bool _gameOver = false;
  int _comboCount = 0;
  bool _comboActive = false;
  Timer? _comboTimer;

  int _levelIndex = 0;
  LevelConfig get _level => kLevels[_levelIndex];

  bool _showLevelUp = false;
  String _levelUpText = '';

  Timer? _spawnTimer;
  Timer? _fallTimer;
  Timer? _zoneTimer;

  late List<Star> _stars;
  late List<Planet> _planets;

  late AnimationController _levelUpCtrl;
  late Animation<double> _levelUpAnim;

  final List<Map<String, dynamic>> _allColors = [
    {'color': Colors.red, 'name': 'red'},
    {'color': Colors.blue, 'name': 'blue'},
    {'color': const Color(0xFF00CC44), 'name': 'green'},
    {'color': Colors.orange, 'name': 'orange'},
    {'color': Colors.purpleAccent, 'name': 'purple'},
  ];
  final List<String> _allTypes = ['circle', 'square', 'triangle'];

  List<Map<String, dynamic>> get _activeColors =>
      _allColors.take(_level.colorCount).toList();
  List<String> get _activeTypes => _allTypes.take(_level.typeCount).toList();

  @override
  void initState() {
    super.initState();
    _generateBg();
    _levelUpCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _levelUpAnim = CurvedAnimation(
      parent: _levelUpCtrl,
      curve: Curves.elasticOut,
    );
    _rebuildZones();
    _startGame();
  }

  void _generateBg() {
    _stars = List.generate(
      90,
      (_) => Star(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        radius: _rng.nextDouble() * 1.6 + 0.4,
        opacity: _rng.nextDouble() * 0.65 + 0.35,
      ),
    );
    _planets = List.generate(
      3,
      (_) => Planet(
        x: _rng.nextDouble(),
        y: _rng.nextDouble() * 0.45,
        radius: _rng.nextDouble() * 20 + 8,
        color: [
          Colors.deepPurple,
          Colors.teal,
          Colors.indigo,
          Colors.blueGrey,
        ][_rng.nextInt(4)].withOpacity(0.5),
      ),
    );
  }

  void _rebuildZones() {
    final colors = _activeColors;
    final types = _activeTypes;
    final count = _level.zoneCount;

    // بناء كل الـ combinations الممكنة (لون + شكل)
    final allCombos = <Map<String, dynamic>>[];
    for (final c in colors) {
      for (final t in types) {
        allCombos.add({'color': c['color'], 'colorName': c['name'], 'type': t});
      }
    }

    // نضمن إنه كل combo موجود مرة وحدة على الأقل
    final guaranteed = [...allCombos]..shuffle(_rng);

    // لو count أكبر من عدد الـ combos، نكمل بتكرار عشوائي
    final selected = <Map<String, dynamic>>[];
    for (int i = 0; i < count; i++) {
      selected.add(guaranteed[i % guaranteed.length]);
    }
    selected.shuffle(_rng);

    final slotWidth = 380.0 / count;
    _zones = List.generate(count, (i) {
      final combo = selected[i];
      return DropZone(
        colorName: combo['colorName'] as String,
        color: combo['color'] as Color,
        type: combo['type'] as String,
        x: 10 + i * slotWidth + _rng.nextDouble() * slotWidth * 0.3,
        moveSpeed: _level.zoneMoveSpeed,
        movingRight: _rng.nextBool(),
      );
    });
  }

  void _startZoneMovement(double screenW) {
    _zoneTimer?.cancel();
    if (_level.zoneMoveSpeed == 0) return;
    _zoneTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (_gameOver || !mounted) return;
      setState(() {
        for (final zone in _zones) {
          zone.x += zone.movingRight ? zone.moveSpeed : -zone.moveSpeed;
          if (zone.x > screenW - 62) {
            zone.x = screenW - 62;
            zone.movingRight = false;
          } else if (zone.x < 4) {
            zone.x = 4;
            zone.movingRight = true;
          }
        }
      });
    });
  }

  void _startGame() => _restartTimers();

  void _restartTimers() {
    _spawnTimer?.cancel();
    _fallTimer?.cancel();
    _spawnTimer = Timer.periodic(Duration(milliseconds: _level.spawnMs), (_) {
      if (!_gameOver && mounted) _spawnShape();
    });
    _fallTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_gameOver && mounted) _tick();
    });
  }

  void _spawnShape() {
    // اختار عشوائي من الخانات الموجودة = دايماً في مكان مناسب
    final zone = _zones[_rng.nextInt(_zones.length)];
    final w = MediaQuery.of(context).size.width;
    setState(() {
      _shapes.add(
        FallingShape(
          type: zone.type,
          color: zone.color,
          colorName: zone.colorName,
          x: _rng.nextDouble() * (w - 65),
          y: -65,
        ),
      );
    });
  }

  void _tick() {
    final h = MediaQuery.of(context).size.height;
    setState(() {
      for (var s in _shapes) s.y += _level.fallSpeed;
      for (var c in _coins) {
        c.y -= 2;
        c.opacity -= 0.025;
      }
      _coins.removeWhere((c) => c.opacity <= 0);

      final missed = _shapes.where((s) => s.y > h - 140).toList();
      for (var s in missed) {
        _shapes.remove(s);
        _comboCount = 0;
        _comboActive = false;
        _lives--;
        if (_lives <= 0) _endGame();
      }
    });
  }

  void _endGame() {
    _gameOver = true;
    _spawnTimer?.cancel();
    _fallTimer?.cancel();
    _zoneTimer?.cancel();
    // Update high score and SCC
    if (_score > GameState.highScore) GameState.highScore = _score;
    GameState.totalSCC += _scc;
  }

  void _onDrop(FallingShape shape, DropZone zone) {
    if (shape.colorName == zone.colorName && shape.type == zone.type) {
      setState(() {
        _shapes.remove(shape);
        _comboCount++;
        if (_comboCount >= 5 && !_comboActive) {
          _comboActive = true;
          _comboTimer?.cancel();
          _comboTimer = Timer(const Duration(seconds: 5), () {
            if (mounted) setState(() => _comboActive = false);
          });
        }
        _score += _comboActive ? 2 : 1;
        if (_score % 10 == 0) {
          _scc++;
          _coins.add(FloatingCoin(x: shape.x, y: shape.y));
        }
        _checkLevelUp();
        _restartTimers();
      });
    } else {
      setState(() {
        _shapes.remove(shape);
        _comboCount = 0;
        _comboActive = false;
        _lives--;
        if (_lives <= 0) _endGame();
      });
    }
  }

  void _checkLevelUp() {
    if (_levelIndex < kLevels.length - 1 &&
        _score >= kLevelThresholds[_levelIndex]) {
      _levelIndex++;
      _rebuildZones();
      _levelUpText = 'Level ${_levelIndex + 1}';
      _showLevelUp = true;
      _levelUpCtrl.forward(from: 0);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showLevelUp = false);
      });
    }
  }

  void _restart() {
    _spawnTimer?.cancel();
    _fallTimer?.cancel();
    _zoneTimer?.cancel();
    _comboTimer?.cancel();
    setState(() {
      _shapes.clear();
      _coins.clear();
      _score = 0;
      _lives = 3;
      _scc = 0;
      _gameOver = false;
      _levelIndex = 0;
      _comboCount = 0;
      _comboActive = false;
      _showLevelUp = false;
    });
    _rebuildZones();
    _startGame();
  }

  void _goToMenu() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainMenuScreen(),
        transitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    _fallTimer?.cancel();
    _zoneTimer?.cancel();
    _comboTimer?.cancel();
    _levelUpCtrl.dispose();
    super.dispose();
  }

  Widget _buildFallingShape(FallingShape s, double size) {
    switch (s.type) {
      case 'circle':
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: s.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: s.color.withOpacity(0.55), blurRadius: 12),
            ],
          ),
        );
      case 'square':
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: s.color,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(color: s.color.withOpacity(0.55), blurRadius: 12),
            ],
          ),
        );
      case 'triangle':
        return CustomPaint(
          size: Size(size, size),
          painter: _TrianglePainter(s.color),
        );
      default:
        return Container(width: size, height: size, color: s.color);
    }
  }

  Widget _buildZoneWidget(DropZone zone, bool hover) {
    const double sz = 58;
    final Color c = zone.color;
    final fill = c.withOpacity(hover ? 0.65 : 0.12);
    final borderColor = c.withOpacity(hover ? 1.0 : 0.55);

    switch (zone.type) {
      case 'circle':
        return Container(
          width: sz,
          height: sz,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2.5),
            boxShadow: hover
                ? [BoxShadow(color: c.withOpacity(0.45), blurRadius: 10)]
                : null,
          ),
        );
      case 'square':
        return Container(
          width: sz,
          height: sz,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: 2.5),
            boxShadow: hover
                ? [BoxShadow(color: c.withOpacity(0.45), blurRadius: 10)]
                : null,
          ),
        );
      case 'triangle':
        return SizedBox(
          width: sz,
          height: sz,
          child: CustomPaint(painter: _TriangleBorderPainter(c, hover)),
        );
      default:
        return Container(width: sz, height: sz, color: c);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_gameOver &&
          _level.zoneMoveSpeed > 0 &&
          (_zoneTimer == null || !_zoneTimer!.isActive)) {
        _startZoneMovement(size.width);
      }
    });

    // ── Game Over ──
    if (_gameOver) {
      final isNewBest = _score >= GameState.highScore && _score > 0;
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isNewBest) ...[
                const Text(
                  '🏆 NEW BEST!',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const Text(
                'GAME OVER',
                style: TextStyle(
                  fontSize: 42,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Score: $_score',
                style: const TextStyle(fontSize: 30, color: Colors.amber),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('💰 ', style: TextStyle(fontSize: 22)),
                  Text(
                    '$_scc SCC',
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.yellowAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Best: ${GameState.highScore}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 40),
              // Play Again
              ElevatedButton(
                onPressed: _restart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  minimumSize: const Size(180, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: const Text(
                  'Play Again',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Main Menu
              OutlinedButton(
                onPressed: _goToMenu,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(180, 48),
                  side: BorderSide(color: Colors.white.withOpacity(0.3)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text(
                  'Main Menu',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ── Main Game ──
    return Scaffold(
      body: Stack(
        children: [
          CustomPaint(
            size: size,
            painter: _BgPainter(
              topColor: _level.bgTop,
              bottomColor: _level.bgBottom,
              stars: _stars,
              planets: _level.showPlanets ? _planets : [],
            ),
          ),

          // HUD
          Positioned(
            top: 44,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(
                    3,
                    (i) => Text(
                      i < _lives ? '❤️' : '🖤',
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '$_score',
                      style: const TextStyle(
                        fontSize: 32,
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_comboActive)
                      const Text(
                        'COMBO x2 🔥',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.orangeAccent,
                        ),
                      ),
                  ],
                ),
                Row(
                  children: [
                    const Text('💰', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 4),
                    Text(
                      '$_scc',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.yellowAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Level & Rule label
          Positioned(
            top: 92,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.15)),
                ),
                child: Text(
                  'Level ${_levelIndex + 1}  •  ${_level.ruleLabel}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ),

          // Pause / Menu button
          Positioned(
            top: 20,
            right: 16,
            child: GestureDetector(
              onTap: _goToMenu,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.home, color: Colors.white54, size: 20),
              ),
            ),
          ),

          // Falling shapes
          ..._shapes.map(
            (shape) => Positioned(
              left: shape.x,
              top: shape.y,
              child: Draggable<FallingShape>(
                data: shape,
                feedback: _buildFallingShape(shape, 60),
                childWhenDragging: const SizedBox(width: 60, height: 60),
                child: _buildFallingShape(shape, 60),
              ),
            ),
          ),

          // Floating SCC coins
          ..._coins.map(
            (coin) => Positioned(
              left: coin.x,
              top: coin.y,
              child: Opacity(
                opacity: coin.opacity.clamp(0.0, 1.0),
                child: const Text(
                  '💰+SCC',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.yellowAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          // Drop zones
          ..._zones.map(
            (zone) => Positioned(
              left: zone.x.clamp(4.0, size.width - 66),
              bottom: 24,
              child: DragTarget<FallingShape>(
                onAcceptWithDetails: (d) => _onDrop(d.data, zone),
                builder: (ctx, candidate, _) =>
                    _buildZoneWidget(zone, candidate.isNotEmpty),
              ),
            ),
          ),

          // Level Up overlay
          if (_showLevelUp)
            Center(
              child: ScaleTransition(
                scale: _levelUpAnim,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.88),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.amber, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withOpacity(0.4),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '⬆️ LEVEL UP!',
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _levelUpText,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Painters ──────────────────────────────────────────────────────────────────
class _BgPainter extends CustomPainter {
  final Color topColor, bottomColor;
  final List<Star> stars;
  final List<Planet> planets;
  final bool useTwinkle;

  _BgPainter({
    required this.topColor,
    required this.bottomColor,
    required this.stars,
    required this.planets,
    this.useTwinkle = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = LinearGradient(
          colors: [topColor, bottomColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
    for (final s in stars) {
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.radius,
        Paint()
          ..color = Colors.white.withOpacity(
            useTwinkle ? s.twinkle : s.opacity,
          ),
      );
    }
    for (final p in planets) {
      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.radius,
        Paint()..color = p.color,
      );
      if (p.radius > 16) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(p.x * size.width, p.y * size.height),
            width: p.radius * 2.8,
            height: p.radius * 0.5,
          ),
          Paint()
            ..color = p.color.withOpacity(0.4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BgPainter old) =>
      old.topColor != topColor || old.bottomColor != bottomColor || useTwinkle;
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _TriangleBorderPainter extends CustomPainter {
  final Color color;
  final bool filled;
  _TriangleBorderPainter(this.color, this.filled);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 3)
      ..lineTo(size.width - 3, size.height - 3)
      ..lineTo(3, size.height - 3)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withOpacity(filled ? 0.65 : 0.12)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withOpacity(filled ? 1.0 : 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
