import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The size of an [Avatar].
enum AvatarSize {
  /// 32 px, in sheets and the held call row.
  small(32, NeoType.size1),

  /// 36 px, in list rows.
  row(NeoSize.avatarRow, NeoType.size1),

  /// 48 px, on a tablet's incoming call panel.
  medium(48, NeoType.size3),

  /// 72 px, on call screens.
  call(NeoSize.avatarCall, NeoType.size4);

  const AvatarSize(this.diameter, this.fontSize);

  final double diameter;
  final double fontSize;
}

/// Initials in a hairline circle. No tinted avatars: the design keeps colour
/// for what it means. With [picture] (the server's copy of a person's profile
/// picture) the picture covers the initials once it is decoded, so nothing
/// flashes; one that does not decode leaves the initials.
class Avatar extends StatelessWidget {
  const Avatar({
    required this.name,
    super.key,
    this.size = AvatarSize.row,
    this.diameter,
    this.ringing = false,
    this.picture,
  });

  final String name;
  final AvatarSize size;

  /// Optional diameter override for scaled layouts such as call screens.
  final double? diameter;

  /// Pulses while a call rings; still with reduced motion.
  final bool ringing;

  /// The person's picture as the server sends it (JPEG or PNG), or null.
  final Uint8List? picture;

  /// Up to two initials of the words that start with a capital letter.
  static String initialsOf(String name) {
    final words = name
        .replaceFirst(RegExp(r'^(Dr\.|Praxis|Kanzlei) '), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && w.characters.first.toUpperCase() == w.characters.first)
        .where((w) => RegExp(r'\p{L}', unicode: true).hasMatch(w.characters.first));
    final letters = words.take(2).map((w) => w.characters.first).join();
    if (letters.isNotEmpty) return letters;
    final trimmed = name.trim();
    return trimmed.isEmpty ? '' : trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final effectiveDiameter = diameter ?? size.diameter;
    final fontSize = size.fontSize * (effectiveDiameter / size.diameter);
    final circle = Container(
      width: effectiveDiameter,
      height: effectiveDiameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: c.lineStrong),
      ),
      child: Text(
        initialsOf(name),
        textScaler: TextScaler.noScaling,
        style: NeoText.caption.copyWith(
          color: c.ink2,
          fontSize: fontSize,
          height: 1,
          fontWeight: size == AvatarSize.call ? FontWeight.w400 : FontWeight.w500,
          letterSpacing: fontSize * 0.02,
        ),
      ),
    );
    final bytes = picture;
    final drawn = bytes == null
        ? circle
        : Stack(
            children: [
              circle,
              Positioned.fill(
                child: ClipOval(
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    cacheWidth: (effectiveDiameter * MediaQuery.devicePixelRatioOf(context)).ceil(),
                    // The initials stay until the picture is decoded
                    frameBuilder: (context, child, frame, sync) =>
                        frame == null && !sync ? const SizedBox.shrink() : child,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          );
    final child = ExcludeSemantics(child: drawn);
    if (!ringing || context.reduceMotion) return child;
    return _Ring(color: c.lineStrong, diameter: effectiveDiameter, child: child);
  }
}

class _Ring extends StatefulWidget {
  const _Ring({required this.color, required this.diameter, required this.child});

  final Color color;
  final double diameter;
  final Widget child;

  @override
  State<_Ring> createState() => _RingState();
}

class _RingState extends State<_Ring> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      final t = NeoMotion.easeOut.transform(_controller.value);
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 1 - t),
              spreadRadius: 14 * t,
            ),
          ],
        ),
        child: child,
      );
    },
    child: widget.child,
  );
}

/// The kinds of presence a mark shows.
enum PresenceKind {
  /// A small lime dot: Available, and nothing else is lime and small.
  available,

  /// Ink: on a call.
  onCall,

  /// A ring in ink 2.
  away,

  /// A ring in ink 2 with a bar.
  doNotDisturb,

  /// Nothing registered.
  offline,
}

/// The 10 px presence mark before a status name.
class PresenceMark extends StatelessWidget {
  const PresenceMark({required this.kind, super.key});

  final PresenceKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return ExcludeSemantics(
      child: SizedBox(width: 10, height: 10, child: CustomPaint(painter: _PresencePainter(kind, c))),
    );
  }
}

class _PresencePainter extends CustomPainter {
  _PresencePainter(this.kind, this.colors);

  final PresenceKind kind;
  final NeoColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    switch (kind) {
      case PresenceKind.available:
        canvas.drawCircle(center, r, Paint()..color = colors.limeInk);
      case PresenceKind.onCall:
        canvas.drawCircle(center, r, Paint()..color = colors.ink);
      case PresenceKind.away || PresenceKind.doNotDisturb || PresenceKind.offline:
        final ring = Paint()
          ..color = kind == PresenceKind.offline ? colors.ink3 : colors.ink2
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawCircle(center, r - 0.75, ring);
        if (kind == PresenceKind.doNotDisturb) {
          canvas.drawLine(Offset(2.5, center.dy), Offset(size.width - 2.5, center.dy), ring);
        }
    }
  }

  @override
  bool shouldRepaint(_PresencePainter old) => old.kind != kind || old.colors != colors;
}

/// A presence mark and its name: "Available".
class PresenceLabel extends StatelessWidget {
  const PresenceLabel({required this.kind, required this.label, super.key, this.style});

  final PresenceKind kind;
  final String label;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      PresenceMark(kind: kind),
      const SizedBox(width: NeoSpace.s2),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style ?? NeoText.body.copyWith(color: context.neo.ink2),
        ),
      ),
    ],
  );
}
