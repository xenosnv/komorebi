import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../providers/note_provider.dart';

class KomorebiPet extends ConsumerStatefulWidget {
  const KomorebiPet({super.key});

  @override
  ConsumerState<KomorebiPet> createState() => _KomorebiPetState();
}

class _KomorebiPetState extends ConsumerState<KomorebiPet>
    with TickerProviderStateMixin {
  static const _messages = [
    'Tarik napas pelan dulu ya.',
    'Kamu sudah berjuang hari ini.',
    'Aku temani di sini sebentar.',
  ];

  late final AnimationController _idleController;
  late final AnimationController _bounceController;
  late final Animation<double> _bounceOffset;

  Timer? _messageTimer;
  Timer? _blinkTimer;
  Timer? _blinkResetTimer;
  Timer? _yawnTimer;
  Timer? _yawnResetTimer;

  String _mood = 'Semua';
  String? _svgSource;
  Widget? _foxArtwork;
  int _messageIndex = 0;
  bool _showMessage = false;
  bool _isBlinking = false;
  bool _isYawning = false;
  bool _tapHappy = false;

  @override
  void initState() {
    super.initState();
    _mood = ref.read(activeMoodProvider);
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _bounceOffset = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.0,
          end: -20.0,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: -20.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 60,
      ),
    ]).animate(_bounceController);

    _scheduleBlink();
    _scheduleYawn(_mood);
    _loadSvg();
  }

  Future<void> _loadSvg() async {
    try {
      final source = await rootBundle.loadString(
        'assets/images/gemini-svg.svg',
      );
      if (!mounted) return;
      setState(() {
        _svgSource = source;
        _refreshArtwork();
      });
    } catch (error, stackTrace) {
      debugPrint('Komorebi fox SVG could not be loaded: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _blinkTimer?.cancel();
    _blinkResetTimer?.cancel();
    _yawnTimer?.cancel();
    _yawnResetTimer?.cancel();
    _idleController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _refreshArtwork() {
    final source = _svgSource;
    if (source == null) {
      _foxArtwork = null;
      return;
    }

    final expression = _tapHappy ? 'Senang' : _mood;
    final layers = _buildSvgLayers(
      source,
      mood: expression,
      blinking: _isBlinking || _isYawning,
      yawning: _isYawning,
    );

    final tail = layers.tail == null
        ? null
        : AnimatedBuilder(
            animation: _idleController,
            child: SvgPicture.string(
              layers.tail!,
              width: 76,
              height: 76,
              fit: BoxFit.contain,
            ),
            builder: (context, child) {
              final angle =
                  math.sin(_idleController.value * math.pi * 2.0) * 0.055;
              return Transform.rotate(
                angle: angle,
                origin: const Offset(-10.0, 18.0),
                child: child,
              );
            },
          );

    _foxArtwork = Stack(
      clipBehavior: Clip.none,
      children: [
        if (tail != null) Positioned.fill(child: tail),
        SvgPicture.string(
          layers.body,
          width: 76,
          height: 76,
          fit: BoxFit.contain,
        ),
      ],
    );
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer(
      Duration(milliseconds: 3000 + math.Random().nextInt(2000)),
      () {
        if (!mounted) return;
        setState(() {
          _isBlinking = true;
          _refreshArtwork();
        });
        _blinkResetTimer = Timer(const Duration(milliseconds: 150), () {
          if (!mounted) return;
          setState(() {
            _isBlinking = false;
            _refreshArtwork();
          });
          _scheduleBlink();
        });
      },
    );
  }

  void _scheduleYawn(String mood) {
    _yawnTimer?.cancel();
    final interval = mood == 'Lelah'
        ? 7000 + math.Random().nextInt(2500)
        : 12000 + math.Random().nextInt(3000);
    _yawnTimer = Timer(Duration(milliseconds: interval), () {
      if (!mounted) return;
      setState(() {
        _isYawning = true;
        _refreshArtwork();
      });
      _yawnResetTimer = Timer(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        setState(() {
          _isYawning = false;
          _refreshArtwork();
        });
        _scheduleYawn(_mood);
      });
    });
  }

  void _onMoodChanged(String? previous, String next) {
    if (previous == next || !mounted) return;
    setState(() {
      _mood = next;
      _idleController.duration = Duration(
        milliseconds: next == 'Senang'
            ? 1450
            : next == 'Lelah'
            ? 3100
            : 2200,
      );
      _idleController
        ..stop()
        ..repeat(reverse: true);
      _refreshArtwork();
    });
    _scheduleYawn(next);
  }

  void _greet() {
    _messageTimer?.cancel();
    setState(() {
      _messageIndex = math.Random().nextInt(_messages.length);
      _showMessage = true;
      _tapHappy = true;
      _refreshArtwork();
    });
    _bounceController.forward(from: 0.0);
    _messageTimer = Timer(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      setState(() {
        _showMessage = false;
        _tapHappy = false;
        _refreshArtwork();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String>(activeMoodProvider, _onMoodChanged);
    final mood = _mood;

    return Semantics(
      button: true,
      label: 'Sapa rubah kecil Komorebi',
      child: GestureDetector(
        onTap: _greet,
        child: SizedBox(
          width: 84,
          height: 142,
          child: AnimatedBuilder(
            animation: Listenable.merge([_idleController, _bounceController]),
            child: _foxArtwork,
            builder: (context, artwork) {
              final idlePhase = _idleController.value;
              final breath = math.sin(idlePhase * math.pi);
              final bounce = math.sin(_bounceController.value * math.pi);
              final scaleX = 1.0 + 0.014 * breath + 0.08 * bounce;
              final scaleY =
                  1.0 - 0.014 * breath + 0.035 * breath + 0.08 * bounce;

              return Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 10,
                    child: Transform.translate(
                      offset: Offset(0.0, -4.5 * breath + _bounceOffset.value),
                      child: Transform.rotate(
                        angle: math.sin(idlePhase * math.pi * 2.0) * 0.035,
                        child: Transform.scale(
                          alignment: Alignment.bottomCenter,
                          scaleX: scaleX,
                          scaleY: _isYawning ? scaleY + 0.04 : scaleY,
                          child: SizedBox(
                            width: 76,
                            height: 76,
                            child: artwork,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 2,
                    child: _MoodBadge(mood: mood, phase: idlePhase),
                  ),
                  if (_showMessage)
                    Positioned(
                      left: -8,
                      right: -8,
                      bottom: 0,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Container(
                          key: ValueKey(_messageIndex),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: const Color(0xFFDDE5DC)),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x120E2415),
                                blurRadius: 10,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            _messages[_messageIndex],
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: const Color(0xFF304B39),
                                  height: 1.25,
                                ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  _FoxSvgLayers _buildSvgLayers(
    String source, {
    required String mood,
    required bool blinking,
    required bool yawning,
  }) {
    final tailMatch = RegExp(r'<g id="tail">[\s\S]*?</g>').firstMatch(source);
    final tailSvg = tailMatch == null ? null : _wrapSvg(tailMatch.group(0)!);
    var bodySvg = tailMatch == null
        ? source
        : source.replaceRange(tailMatch.start, tailMatch.end, '');

    final eyeMood = blinking || yawning ? 'Lelah' : mood;
    bodySvg = _replaceEyePair(bodySvg, left: true, mood: eyeMood);
    bodySvg = _replaceEyePair(bodySvg, left: false, mood: eyeMood);
    bodySvg = _replaceMouth(bodySvg, mood: mood, yawning: yawning);

    if (mood == 'Lega') {
      bodySvg = bodySvg.replaceAll('fill="#F5B5A4"', 'fill="#F0A18F"');
    }
    return _FoxSvgLayers(body: bodySvg, tail: tailSvg);
  }

  String _replaceEyePair(
    String svg, {
    required bool left,
    required String mood,
  }) {
    final cx = left ? 212 : 300;
    final highlightX = left ? 217 : 295;
    final eyePair = RegExp(
      '<ellipse cx="$cx" cy="210" rx="16" ry="20" fill="#4A2B1D" />'
      r'\s*'
      '<circle cx="$highlightX" cy="202" r="5.5" fill="#FFFFFF" />',
    );

    if (mood == 'Senang') {
      final path = left
          ? 'M198 210 Q212 192 226 210'
          : 'M286 210 Q300 192 314 210';
      return svg.replaceAll(
        eyePair,
        '<path d="$path" fill="none" stroke="#4A2B1D" '
        'stroke-width="8" stroke-linecap="round" />',
      );
    }
    if (mood == 'Lega') {
      final path = left
          ? 'M198 208 Q212 222 226 208'
          : 'M286 208 Q300 222 314 208';
      return svg.replaceAll(
        eyePair,
        '<path d="$path" fill="none" stroke="#4A2B1D" '
        'stroke-width="7" stroke-linecap="round" />',
      );
    }
    if (mood == 'Lelah') {
      final path = left
          ? 'M201 210 Q212 214 223 210'
          : 'M289 210 Q300 214 311 210';
      return svg.replaceAll(
        eyePair,
        '<path d="$path" fill="none" stroke="#4A2B1D" '
        'stroke-width="6" stroke-linecap="round" />',
      );
    }
    if (mood == 'Overthinking') {
      final shiftedX = left ? 216 : 304;
      final shiftedHighlightX = left ? 220 : 299;
      return svg.replaceAll(
        eyePair,
        '<ellipse cx="$shiftedX" cy="210" rx="13" ry="17" fill="#4A2B1D" />'
        '<circle cx="$shiftedHighlightX" cy="203" r="4.5" fill="#FFFFFF" />',
      );
    }
    return svg;
  }

  String _replaceMouth(
    String svg, {
    required String mood,
    required bool yawning,
  }) {
    final mouth = RegExp(
      r'<path d="M234 258 C238 272 254 270 256 254 C258 270 274 272 278 258"[^>]*/>',
    );
    if (yawning) {
      return svg.replaceAll(
        mouth,
        '<ellipse cx="256" cy="264" rx="11" ry="14" fill="#4A2B1D" />'
        '<ellipse cx="256" cy="269" rx="5" ry="4" fill="#D88778" />',
      );
    }
    if (mood == 'Senang') {
      return svg.replaceAll(
        mouth,
        '<path d="M230 256 C236 277 251 276 256 253 '
        'C261 276 276 277 282 256" fill="none" stroke="#4A2B1D" '
        'stroke-width="5" stroke-linecap="round" stroke-linejoin="round" />',
      );
    }
    if (mood == 'Lega') {
      return svg.replaceAll(
        mouth,
        '<path d="M232 256 C239 271 252 271 256 255 '
        'C260 271 273 271 280 256" fill="none" stroke="#4A2B1D" '
        'stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round" />',
      );
    }
    return svg;
  }

  String _wrapSvg(String contents) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'
      '$contents</svg>';
}

class _FoxSvgLayers {
  const _FoxSvgLayers({required this.body, required this.tail});

  final String body;
  final String? tail;
}

class _MoodBadge extends StatelessWidget {
  const _MoodBadge({required this.mood, required this.phase});

  final String mood;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final pulse = (math.sin(phase * math.pi * 2.0) + 1.0) / 2.0;
    final badge = switch (mood) {
      'Lelah' => Transform.translate(
        offset: Offset(0.0, -3.0 * pulse),
        child: Text(
          'zZz',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: const Color(0xFF68786A),
            fontWeight: FontWeight.w800,
            fontSize: 10,
          ),
        ),
      ),
      'Senang' => Transform.scale(
        scale: 0.9 + pulse * 0.22,
        child: const Icon(
          Icons.auto_awesome_rounded,
          size: 18,
          color: Color(0xFFD49A3A),
        ),
      ),
      'Overthinking' => _AnimatedThoughtDots(phase: phase),
      'Lega' => Transform.translate(
        offset: Offset(0.0, -2.0 * pulse),
        child: const Icon(
          Icons.favorite_rounded,
          size: 15,
          color: Color(0xFFD98E83),
        ),
      ),
      _ => Transform.translate(
        offset: Offset(0.0, -2.0 * pulse),
        child: const Icon(
          Icons.eco_rounded,
          size: 16,
          color: Color(0xFF719477),
        ),
      ),
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: KeyedSubtree(key: ValueKey(mood), child: badge),
    );
  }
}

class _AnimatedThoughtDots extends StatelessWidget {
  const _AnimatedThoughtDots({required this.phase});

  final double phase;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final dotPhase = (phase * math.pi * 2.0) - index * 1.4;
        final opacity = (0.25 + (math.sin(dotPhase) + 1.0) * 0.35)
            .clamp(0.0, 1.0)
            .toDouble();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.0),
          child: Opacity(
            opacity: opacity,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFF99887D),
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 4.0, height: 4.0),
            ),
          ),
        );
      }),
    );
  }
}
