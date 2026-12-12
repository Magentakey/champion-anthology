import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../core/leaderboard/leaderboard.dart';
import '../../shared/widgets/pixel_ui.dart';

const Color _meFill = Color(0xFF5A3C78);

/// Panel peringkat kecil di samping node peta: tiga teratas jalur Ancestor game itu. Diketuk membuka popup lengkap.
class LeaderboardPanel extends StatelessWidget {
  const LeaderboardPanel({super.key, required this.trackId, required this.board, required this.unit, required this.onTap});

  final String trackId;
  final Leaderboard board;
  final double unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    return Semantics(
      button: true,
      label: AppText.leaderboardSemantics(trackId),
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('leaderboard_$trackId'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: PixelFrame(
          unit: u,
          padding: EdgeInsets.fromLTRB(3 * u, 1 * u, 3 * u, 1 * u),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 10 * u,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(AppText.leaderboardTitle, style: PixelUi.text(u, color: PixelUi.gold)),
                ),
              ),
              for (final e in board.top3) LeaderboardRow(entry: e, unit: u, compact: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satu baris peringkat: nomor, nama, level. Baris diri sendiri diberi warna lain.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({super.key, required this.entry, required this.unit, this.compact = false});

  final LeaderboardEntry entry;
  final double unit;

  /// true = baris panel peta (tinggi 10 piksel logis, dipaskan ke lebar panel).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    final color = entry.isMe ? PixelUi.gold : PixelUi.cream;
    final style = PixelUi.text(u, color: color);
    final row = Row(
      children: [
        SizedBox(width: 26 * u, child: Text(AppText.leaderboardRank(entry.rank), maxLines: 1, style: style)),
        Expanded(child: Text(entry.name, maxLines: 1, overflow: TextOverflow.clip, softWrap: false, style: style)),
        Text('${entry.score}', maxLines: 1, style: style),
      ],
    );
    return Container(
      key: ValueKey('${compact ? 'lb_top' : 'lb_row'}_${entry.rank}'),
      height: (compact ? 10 : 11) * u,
      color: entry.isMe && !compact ? _meFill : null,
      padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 2 * u),
      child: compact ? FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: SizedBox(width: 100 * u, child: row)) : row,
    );
  }
}

/// Popup daftar lengkap: 10 pemain per halaman mulai dari peringkat 1, dan baris diri sendiri selalu tampil di bawah.
Future<void> showLeaderboardDialog(BuildContext context, {required String title, required Leaderboard board}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _LeaderboardDialog(title: title, board: board),
  );
}

class _LeaderboardDialog extends StatefulWidget {
  const _LeaderboardDialog({required this.title, required this.board});

  final String title;
  final Leaderboard board;

  @override
  State<_LeaderboardDialog> createState() => _LeaderboardDialogState();
}

class _LeaderboardDialogState extends State<_LeaderboardDialog> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final u = PixelUi.overlayUnit(context);
    final board = widget.board;
    final last = board.pageCount - 1;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(8 * u),
      child: SingleChildScrollView(
        child: PixelFrame(
          unit: u,
          padding: EdgeInsets.fromLTRB(10 * u, 8 * u, 10 * u, 10 * u),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 170 * u),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Text(
                    AppText.leaderboardTitle,
                    key: const ValueKey('lb_title'),
                    style: PixelUi.text(u, scale: 2, color: PixelUi.gold, outline: PixelUi.goldOutline, shadow: PixelUi.dark),
                  ),
                ),
                SizedBox(height: 2 * u),
                Center(
                  child: Text(widget.title, key: const ValueKey('lb_game'), style: PixelUi.text(u, color: PixelUi.lavender)),
                ),
                SizedBox(height: 5 * u),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2 * u),
                  child: Row(
                    children: [
                      const Spacer(),
                      Text(AppText.leaderboardColLevel, style: PixelUi.text(u, color: PixelUi.lavender)),
                    ],
                  ),
                ),
                for (final e in board.page(_page)) LeaderboardRow(entry: e, unit: u),
                SizedBox(height: 3 * u),
                Container(height: u, color: PixelUi.lavender),
                SizedBox(height: 3 * u),
                // Baris diri sendiri: selalu tampil, di peringkat berapa pun.
                KeyedSubtree(
                  key: const ValueKey('lb_me'),
                  child: LeaderboardRow(entry: board.me, unit: u),
                ),
                SizedBox(height: 6 * u),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _NavButton(
                      key: const ValueKey('lb_prev'),
                      label: AppText.slidePrev,
                      unit: u,
                      enabled: _page > 0,
                      onTap: () => setState(() => _page--),
                    ),
                    Text(
                      AppText.leaderboardPage(_page + 1, board.pageCount),
                      key: const ValueKey('lb_page'),
                      style: PixelUi.text(u, scale: 1, color: PixelUi.cream),
                    ),
                    _NavButton(
                      key: const ValueKey('lb_next'),
                      label: AppText.slideNext,
                      unit: u,
                      enabled: _page < last,
                      onTap: () => setState(() => _page++),
                    ),
                  ],
                ),
                SizedBox(height: 8 * u),
                Center(
                  child: PixelButton(
                    key: const ValueKey('lb_close'),
                    label: AppText.close,
                    onPressed: () => Navigator.of(context).pop(),
                    wide: true,
                    unit: u,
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

class _NavButton extends StatelessWidget {
  const _NavButton({super.key, required this.label, required this.unit, required this.enabled, required this.onTap});

  final String label;
  final double unit;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        width: 28 * u,
        height: 16 * u,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? PixelUi.panelDark : PixelUi.dark,
          border: Border.all(color: enabled ? PixelUi.cream : PixelUi.panelDark, width: u),
        ),
        child: Text(label, style: PixelUi.text(u, scale: 2, color: enabled ? PixelUi.cream : PixelUi.panelDark)),
      ),
    );
  }
}
