import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../core/ads/ad_service.dart';
import '../../core/audio/audio_service.dart';
import '../../core/dev_flags.dart'; // DEV-UNLOCK
import '../../core/leaderboard/leaderboard.dart';
import '../../core/level/level_definition.dart';
import '../../core/save/progress_repository.dart';
import '../../levels/level_registry.dart';
import '../../shared/widgets/fake_ad.dart';
import '../../shared/widgets/menu_music.dart';
import '../../shared/widgets/pixel_ui.dart';
import '../../shared/widgets/settings_dialog.dart';
import 'ancestor_card.dart';
import 'leaderboard_panel.dart';
import 'map_config.dart';
import 'map_layout.dart';
import 'map_node.dart';
import 'map_path_painter.dart';
import 'map_progress.dart';
import 'opponent_card.dart';

/// Peta pilih lawan: satu peta vertikal yang digulir. Semua lawan terbuka sejak awal; node terakhir terbuka lewat
/// total bintang. Mengetuk node membuka kartu lawan di atas peta (tanpa rute tambahan).
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  /// Warna rumput peta; mengisi sisi kiri dan kanan di layar yang lebih lebar dari kisi.
  static const Color grass = Color(0xFF5CAA54);

  /// Warna neon untuk total bintang yang melampaui maksimum (bonus Grandmaster).
  static const Color neon = Color(0xFF5CF2FF);
  static const Color neonOutline = Color(0xFF1B3FA8);
  static const Color barColor = Color(0xFF3C3489);

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  String? _selected;
  ScrollController? _controller;
  bool _devUnlocked = false; // DEV-UNLOCK

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// Setelah kembali dari game, musik peta menyala lagi (game menghentikan musik saat dimulai).
  void _resumeMenuMusic() {
    if (mounted) AudioService.instance.ensureBgm(AudioService.menuBgm);
  }

  void _select(String id) => setState(() => _selected = id);

  void _close() => setState(() => _selected = null);

  Future<void> _start(LevelDefinition level) async {
    await ref.read(lastPlayedProvider.notifier).set(level.id);
    if (!mounted) return;
    setState(() => _selected = null);
    await context.push('/play/${level.id}');
    _resumeMenuMusic();
  }

  Future<void> _startAncestor(LevelDefinition level) async {
    await ref.read(lastPlayedProvider.notifier).set(level.id);
    if (!mounted) return;
    setState(() => _selected = null);
    await context.push('/ancestor/${level.id}');
    _resumeMenuMusic();
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final ancestorLevels = ref.watch(ancestorLevelProvider);
    final notifier = ref.read(progressProvider.notifier);
    final maxStars = MapProgress.maxStars();

    return MenuMusic(
      child: PopScope(
      canPop: _selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: MapScreen.grass,
        body: LayoutBuilder(
          builder: (context, c) {
            final u = math.min(c.maxWidth, c.maxHeight) / MapConfig.contentWidth;
            return Column(
              children: [
                _TopBar(
                  unit: u,
                  total: MapProgress.displayTotal(progress),
                  maxStars: maxStars,
                  devLabel: kDevUnlock ? (_devUnlocked ? 'END' : 'DEV') : null, // DEV-UNLOCK
                  onDev: () {
                    // DEV-UNLOCK: DEV membuka node terakhir; END membuka hasil Remix 3 bintang.
                    if (_devUnlocked) {
                      context.push('/play/final?dev=1');
                    } else {
                      setState(() => _devUnlocked = true);
                    }
                  },
                ),
                Expanded(
                  child: SafeArea(
                    top: false,
                    bottom: !kShowBannerAds, // dengan banner, jarak bawah sistem diambil banner
                    child: LayoutBuilder(
                      builder: (context, area) => _MapArea(
                        unit: u,
                        viewport: area.biggest,
                        screenHeight: c.maxHeight,
                        progress: progress,
                        notifier: notifier,
                        selected: _selected,
                        controllerOf: (offset) => _controller ??= ScrollController(initialScrollOffset: offset),
                        lastPlayed: ref.read(lastPlayedProvider),
                        onSelect: _select,
                        onClose: _close,
                        onStart: _start,
                        ancestorLevels: ancestorLevels,
                        onStartAncestor: _startAncestor,
                        devUnlocked: _devUnlocked, // DEV-UNLOCK
                      ),
                    ),
                  ),
                ),
                if (kShowBannerAds) const SafeArea(top: false, child: FakeBannerAd()),
              ],
            );
          },
        ),
      ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.unit,
    required this.total,
    required this.maxStars,
    required this.devLabel, // DEV-UNLOCK
    required this.onDev, // DEV-UNLOCK
  });

  final String? devLabel; // DEV-UNLOCK
  final VoidCallback onDev; // DEV-UNLOCK

  final double unit;
  final int total;
  final int maxStars;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    return Container(
      color: MapScreen.barColor,
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      child: SizedBox(
        height: MapConfig.barHeight * u,
        child: Center(
          child: SizedBox(
            width: MapConfig.contentWidth * u,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: PixelTextButton(
                    label: AppText.back,
                    unit: u,
                    onPressed: () => context.go('/'),
                  ),
                ),
                if (devLabel != null) // DEV-UNLOCK
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: 66 * u),
                      child: GestureDetector(
                        key: const ValueKey('dev_unlock'),
                        behavior: HitTestBehavior.opaque,
                        onTap: onDev,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 3 * u, vertical: 2 * u),
                          color: const Color(0xCCE0485A),
                          child: Text(devLabel!, style: PixelUi.text(u, color: PixelUi.cream)),
                        ),
                      ),
                    ),
                  ),
                Text(
                  AppText.mapTitle,
                  key: const ValueKey('map_title'),
                  style: PixelUi.text(u, scale: 2, color: PixelUi.gold, outline: PixelUi.goldOutline),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(right: 8 * u),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PixelSettingsButton(
                          key: const ValueKey('map_settings'),
                          unit: u,
                          onPressed: () => showSettingsDialog(context),
                        ),
                        SizedBox(width: 4 * u),
                        PixelStar(filled: true, size: 9 * u),
                        SizedBox(width: 3 * u),
                        Text(
                          '$total/$maxStars',
                          key: const ValueKey('total_stars'),
                          style: total > maxStars
                              ? PixelUi.text(u, color: MapScreen.neon, outline: MapScreen.neonOutline)
                              : PixelUi.text(u, color: PixelUi.cream),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapArea extends StatelessWidget {
  const _MapArea({
    required this.unit,
    required this.viewport,
    required this.screenHeight,
    required this.progress,
    required this.notifier,
    required this.selected,
    required this.controllerOf,
    required this.lastPlayed,
    required this.onSelect,
    required this.onClose,
    required this.onStart,
    required this.ancestorLevels,
    required this.onStartAncestor,
    required this.devUnlocked, // DEV-UNLOCK
  });

  final bool devUnlocked; // DEV-UNLOCK


  final double unit;
  final Size viewport;
  final double screenHeight;
  final Map<String, int> progress;
  final ProgressNotifier notifier;
  final String? selected;
  final ScrollController Function(double initialOffset) controllerOf;
  final String? lastPlayed;
  final void Function(String id) onSelect;
  final VoidCallback onClose;
  final Future<void> Function(LevelDefinition level) onStart;
  final Map<String, int> ancestorLevels;
  final Future<void> Function(LevelDefinition level) onStartAncestor;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    final controller = controllerOf(
      MapLayout.initialOffset(viewportHeight: viewport.height, u: u, id: lastPlayed),
    );
    final finalOpen = MapProgress.finalUnlocked(progress) || devUnlocked; // DEV-UNLOCK
    final total = MapProgress.totalStars(progress);
    final creditsOpen = MapProgress.creditsUnlocked(progress) || devUnlocked; // DEV-UNLOCK

    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            controller: controller,
            physics: const ClampingScrollPhysics(),
            child: Center(
              child: SizedBox(
                width: MapConfig.contentWidth * u,
                height: MapConfig.contentHeight * u,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      children: [
                        for (var i = 0; i < 3; i++)
                          Image.asset(
                            'assets/images/map/bg_$i.png',
                            width: MapConfig.contentWidth * u,
                            height: MapConfig.contentHeight / 3 * u,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.none,
                          ),
                      ],
                    ),
                    Positioned.fill(
                      child: IgnorePointer(child: CustomPaint(painter: MapPathPainter(u))),
                    ),
                    for (final id in MapConfig.order) _decor(id, u),
                    for (final id in MapConfig.order) _node(id, u, finalOpen, total),
                    for (final id in MapConfig.order) _panel(context, id, u, finalOpen),
                  ],
                ),
              ),
            ),
          ),
        ),
        _ScrollThumb(unit: u, viewportHeight: viewport.height, controller: controller),
        if (selected != null) ...[
          Positioned.fill(
            child: GestureDetector(
              key: const ValueKey('map_scrim'),
              behavior: HitTestBehavior.opaque,
              onTap: onClose,
              child: const ColoredBox(color: Color.fromARGB(MapTuning.scrimAlpha, 0, 0, 0)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _card(context, u, finalOpen, total, creditsOpen),
          ),
        ],
      ],
    );
  }

  Widget _decor(String id, double u) {
    final r = MapLayout.decorRect(id);
    return Positioned(
      left: r.left * u,
      top: r.top * u,
      width: r.width * u,
      height: r.height * u,
      child: IgnorePointer(
        child: Image.asset(
          'assets/images/map/decor_$id.png',
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none,
        ),
      ),
    );
  }

  /// Panel peringkat Ancestor di samping node; hanya setelah Ancestor game itu terbuka.
  Widget _panel(BuildContext context, String id, double u, bool finalOpen) {
    final level = levelById(id)!;
    final locked = level.isFinal && !finalOpen;
    final open = (MapProgress.ancestorOpenFor(progress, id) || devUnlocked) && !locked && level.available; // DEV-UNLOCK
    if (!open) return const SizedBox.shrink();
    // Skor = level Ancestor yang sudah dilewati; tersimpan level yang sedang dimainkan (minimal 1), jadi dikurangi 1.
    final board = Leaderboard.dummy(id, myScore: (ancestorLevels[id] ?? 1) - 1);
    final r = MapLayout.panelRect(id);
    return Positioned(
      left: r.left * u,
      top: r.top * u,
      width: r.width * u,
      height: r.height * u,
      child: LeaderboardPanel(
        trackId: id,
        board: board,
        unit: u,
        onTap: () => showLeaderboardDialog(context, title: level.isFinal ? AppText.ancestorRemixName : level.shortName, board: board),
      ),
    );
  }

  Widget _node(String id, double u, bool finalOpen, int total) {
    final level = levelById(id)!;
    final r = MapLayout.hitRect(id);
    final stars = progress[id] ?? 0;
    final isFinal = level.isFinal;
    final locked = isFinal && !finalOpen;
    final label = isFinal
        ? (locked ? AppText.finalLockedSemantics(MapConfig.finalStarsRequired) : AppText.finalSemantics(stars))
        : AppText.nodeSemantics(level.shortName, stars, OpponentCard.difficultyLabel(level.difficulty));
    return Positioned(
      left: r.left * u,
      top: r.top * u,
      width: r.width * u,
      height: r.height * u,
      child: MapNode(
        level: level,
        unit: u,
        stars: stars,
        locked: locked,
        pulsing: level.available && stars == 0 && (!isFinal || finalOpen),
        semanticsLabel: label,
        progressText: isFinal && locked ? '$total/${MapConfig.finalStarsRequired}' : null,
        onTap: () => onSelect(id),
      ),
    );
  }

  Widget _card(BuildContext context, double u, bool finalOpen, int total, bool creditsOpen) {
    final level = levelById(selected!)!;
    final locked = level.isFinal && !finalOpen;
    final showAncestor =
        (MapProgress.ancestorOpenFor(progress, level.id) || devUnlocked) && !locked && level.available; // DEV-UNLOCK
    final VoidCallback? onCredits = level.isFinal && creditsOpen ? () => context.push('/credits?back=/levels') : null;
    final maxHeight = screenHeight * MapTuning.cardMaxPercent / 100;
    return TweenAnimationBuilder<double>(
      key: ValueKey('card_$selected'),
      tween: Tween(begin: 1, end: 0),
      duration: Duration(milliseconds: MapTuning.cardSlideMs),
      curve: Curves.easeOut,
      builder: (context, v, child) => Transform.translate(offset: Offset(0, v * maxHeight), child: child),
      child: Center(
        child: SizedBox(
          width: MapConfig.contentWidth * u,
          child: Padding(
            padding: EdgeInsets.fromLTRB(12 * u, 0, 12 * u, 8 * u),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: SingleChildScrollView(
                child: showAncestor
                    ? AncestorSlideCard(
                        level: level,
                        unit: u,
                        stars: progress[level.id] ?? 0,
                        finalLockedText: null,
                        bestLevel: ancestorLevels[level.id] ?? 1,
                        onStart: () => onStart(level),
                        onStartAncestor: () => onStartAncestor(level),
                        onCredits: onCredits,
                        onClose: onClose,
                      )
                    : OpponentCard(
                        level: level,
                        unit: u,
                        stars: progress[level.id] ?? 0,
                        finalLockedText: locked ? AppText.needStars(MapConfig.finalStarsRequired, total) : null,
                        onStart: () => onStart(level),
                        onCredits: onCredits,
                        onClose: onClose,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Penunjuk gulir tipis di tepi kanan konten peta.
class _ScrollThumb extends StatelessWidget {
  const _ScrollThumb({required this.unit, required this.viewportHeight, required this.controller});

  final double unit;
  final double viewportHeight;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    final contentHeight = MapConfig.contentHeight * u;
    return Positioned.fill(
      child: IgnorePointer(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final maxOffset = math.max(1.0, contentHeight - viewportHeight);
            final offset = controller.hasClients ? controller.offset : controller.initialScrollOffset;
            final thumbHeight = math.max(
              MapTuning.thumbMinHeight * u,
              viewportHeight * viewportHeight / contentHeight,
            );
            final top = (offset / maxOffset).clamp(0.0, 1.0) * (viewportHeight - thumbHeight);
            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: MapConfig.contentWidth * u,
                child: Stack(
                  children: [
                    Positioned(
                      right: 2 * u,
                      top: top,
                      width: MapTuning.thumbWidth * u,
                      height: thumbHeight,
                      child: const ColoredBox(color: Color.fromARGB(160, 24, 18, 42)),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
