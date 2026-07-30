import 'dart:math' as math;

import 'package:declar_ui/declar_ui.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:motor/motor.dart';

part 'm3e_options_menu_layout.dart';
part 'm3e_options_menu_item.dart';

/// A Material 3 Expressive options menu: a trigger icon that opens a floating
/// panel of [M3EMenuAction]s in an overlay.
///
/// The panel floats over content via [OverlayPortal] + [CompositedTransformFollower],
/// anchored to the trigger, flips above when there is not enough room below, and
/// springs open/closed with `motor` motion. Tapping outside dismisses it.
class M3EOptionsMenu extends StatefulWidget {
  const M3EOptionsMenu({
    super.key,
    required this.actions,
    this.icon = Icons.more_vert_rounded,
    this.tooltip,
    this.width = 240,
    this.openMotion = M3EMotion.expressiveSpatialDefault,
    this.closeMotion = M3EMotion.expressiveEffectsFast,
  });

  final List<M3EMenuAction> actions;
  final IconData icon;
  final String? tooltip;
  final double width;
  final M3EMotion openMotion;
  final M3EMotion closeMotion;

  @override
  State<M3EOptionsMenu> createState() => _M3EOptionsMenuState();
}

class _M3EOptionsMenuState extends State<M3EOptionsMenu>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _portal = OverlayPortalController();
  final _tapRegionGroup = Object();
  final _outsidePointerOffsets = <int, double?>{};
  late final SingleMotionController _ctrl;
  ScrollableState? _scrollable;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ctrl = SingleMotionController(
      motion: widget.openMotion.toMotion(),
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _attachScrollable(Scrollable.maybeOf(context));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollable?.position.removeListener(_refreshOverlay);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshOverlay());
  }

  void _attachScrollable(ScrollableState? next) {
    if (identical(_scrollable, next)) return;
    _scrollable?.position.removeListener(_refreshOverlay);
    _scrollable = next;
    _scrollable?.position.addListener(_refreshOverlay);
  }

  void _refreshOverlay() {
    if (mounted && _open) setState(() {});
  }

  void _toggle() => _open ? _close() : _show();

  void _show() {
    _open = true;
    _ctrl.motion = widget.openMotion.toMotion();
    _portal.show();
    _ctrl.animateTo(1);
  }

  void _close() {
    if (!_open) return;
    _open = false;
    _outsidePointerOffsets.clear();
    _ctrl.motion = widget.closeMotion.toMotion();
    _ctrl.animateTo(0).whenComplete(() {
      if (mounted && !_open) _portal.hide();
    });
  }

  void _select(M3EMenuAction action) {
    _close();
    action.onSelected();
  }

  void _trackOutsidePointer(PointerDownEvent event) {
    _outsidePointerOffsets[event.pointer] = _scrollable?.position.pixels;
  }

  void _handleOutsidePointerUp(PointerUpEvent event) {
    final start = _outsidePointerOffsets.remove(event.pointer);
    final current = _scrollable?.position.pixels;
    if (start == null || current == null || (current - start).abs() < 0.5) {
      _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      groupId: _tapRegionGroup,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: _buildOverlay,
        child: IconButton(
          tooltip: widget.tooltip,
          onPressed: _toggle,
          icon: Icon(widget.icon),
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final media = MediaQuery.of(context);
          final overlaySize = constraints.biggest;
          final safeRect = _safeRect(media, overlaySize);
          final viewportRect = _rectInOverlay(_scrollable?.context);
          final visibleRect = _visibleRect(safeRect, viewportRect);
          final anchorRect = _rectInOverlay(this.context) ?? Rect.zero;
          final growsUp =
              anchorRect.bottom + widget.actions.length * 52 + 22 >
                  visibleRect.bottom &&
              anchorRect.top - visibleRect.top >
                  visibleRect.bottom - anchorRect.bottom;

          return CustomSingleChildLayout(
            delegate: _OptionsMenuLayout(
              anchorRect: anchorRect,
              visibleRect: visibleRect,
              textDirection: Directionality.of(context),
            ),
            child: TapRegion(
              groupId: _tapRegionGroup,
              onTapOutside: _trackOutsidePointer,
              onTapUpOutside: _handleOutsidePointerUp,
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (context, child) {
                  final t = _ctrl.value.clamp(0.0, 1.0);
                  return Opacity(
                    opacity: t,
                    child: Transform.scale(
                      scale: 0.82 + 0.18 * t,
                      alignment: growsUp
                          ? Alignment.bottomRight
                          : Alignment.topRight,
                      child: child,
                    ),
                  );
                },
                child: _panel(overlayContext),
              ),
            ),
          );
        },
      ),
    );
  }

  Rect _safeRect(MediaQueryData media, Size overlaySize) {
    const margin = 8.0;
    final left = math.max(media.padding.left, media.viewInsets.left) + margin;
    final top = math.max(media.padding.top, media.viewInsets.top) + margin;
    final right = math.max(
      left,
      overlaySize.width -
          math.max(media.padding.right, media.viewInsets.right) -
          margin,
    );
    final bottom = math.max(
      top,
      overlaySize.height -
          math.max(media.padding.bottom, media.viewInsets.bottom) -
          margin,
    );
    return Rect.fromLTRB(left, top, right, bottom);
  }

  Rect _visibleRect(Rect safeRect, Rect? viewportRect) {
    if (viewportRect == null) return safeRect;
    final intersection = safeRect.intersect(viewportRect.deflate(8));
    return intersection.width > 0 && intersection.height > 0
        ? intersection
        : safeRect;
  }

  Rect? _rectInOverlay(BuildContext? targetContext) {
    final target = targetContext?.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (target == null ||
        overlay == null ||
        !target.attached ||
        !overlay.attached) {
      return null;
    }
    final topLeft = overlay.globalToLocal(target.localToGlobal(Offset.zero));
    return topLeft & target.size;
  }

  Widget _panel(BuildContext context) {
    final colors = context.colors;
    return Material(
      key: const ValueKey('m3e-options-menu-panel'),
      type: MaterialType.transparency,
      child: Container(
        width: widget.width,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: .4),
          ),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: .22),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            children: [
              for (final action in widget.actions)
                _MenuItem(action: action, onTap: () => _select(action)),
            ],
          ),
        ),
      ),
    );
  }
}
