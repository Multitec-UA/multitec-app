import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Avatar sizes of the v2 sheet: 40x44 (header, rail) and 64x70 (Yo card).
enum MtAvatarSize { small, large }

/// The member's Google photo cut to the flat hexagon (S-10).
///
/// [url] is a network address, or `asset:<path>` for the demo portrait.
/// States: photo ([url] set and loaded), none (no [url], or the image failed:
/// a person silhouette, never an initial), loading (a plain `line` hexagon).
/// With [onTap] it is a button with a hit area of at least 48x48.
class MtAvatar extends StatelessWidget {
  const MtAvatar({
    required this.semanticLabel,
    this.url,
    this.size = MtAvatarSize.small,
    this.loading = false,
    this.onTap,
    this.onLongPress,
    this.onBand = false,
    super.key,
  });

  final String? url;
  final MtAvatarSize size;
  final bool loading;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// "Tu perfil: <nombre>".
  final String semanticLabel;

  /// On the member card (Gris 5 / Rojo 5): the silhouette uses Gris 4 / Gris.
  final bool onBand;

  @override
  Widget build(BuildContext context) {
    final w = size == MtAvatarSize.small ? 40.0 : 64.0;
    final h = size == MtAvatarSize.small ? 44.0 : 70.0;
    final face = SizedBox(
      width: w,
      height: h,
      child: loading
          ? _Plain(color: context.mtColors.line)
          : url == null || url!.isEmpty
          ? _Silhouette(size: size, onBand: onBand)
          : url!.startsWith('asset:')
          ? ClipPath(
              clipper: const MtHexagonClipper(),
              child: Image.asset(
                url!.substring(6),
                width: w,
                height: h,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            )
          : ClipPath(
              clipper: const MtHexagonClipper(),
              child: Image.network(
                url!,
                width: w,
                height: h,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                excludeFromSemantics: true,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : _Plain(color: context.mtColors.line),
                errorBuilder: (context, _, _) =>
                    _Silhouette(size: size, onBand: onBand),
              ),
            ),
    );
    final hit = size == MtAvatarSize.small ? 48.0 : h;
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          width: hit < w ? w : hit,
          height: hit < h ? h : hit,
          child: Center(child: face),
        ),
      ),
    );
  }
}

class _Plain extends StatelessWidget {
  const _Plain({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(shape: const MtHexagon(), color: color),
  );
}

class _Silhouette extends StatelessWidget {
  const _Silhouette({required this.size, required this.onBand});
  final MtAvatarSize size;
  final bool onBand;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Light: Gris 4 on Gris 2 (6.1:1); dark and on the member card: Gris on
    // Gris 4 (4.2:1).
    final bg = dark || onBand ? MtPalette.gris4 : MtPalette.gris2;
    final fg = dark || onBand ? MtPalette.gris : MtPalette.gris4;
    return DecoratedBox(
      key: const ValueKey('mt-avatar-silhouette'),
      decoration: ShapeDecoration(shape: const MtHexagon(), color: bg),
      child: Center(
        child: Icon(
          Icons.person,
          size: size == MtAvatarSize.small ? 22 : 34,
          color: fg,
        ),
      ),
    );
  }
}
