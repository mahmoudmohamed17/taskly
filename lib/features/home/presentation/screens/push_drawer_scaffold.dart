import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/extensions.dart';

class PushDrawerScaffold extends StatefulWidget {
  final Widget drawer;
  final Widget child;

  /// Indicates how much width of the screen the drawer would take. The value
  /// must be between 0 and 1.
  final double widthFactor;

  const PushDrawerScaffold({
    super.key,
    required this.drawer,
    required this.child,
    this.widthFactor = 0.87,
  }) : assert(
         widthFactor > 0 && widthFactor <= 1,
         'widthFactor must be greater than 0 and at most 1',
       );

  @override
  State<PushDrawerScaffold> createState() => PushDrawerScaffoldState();
}

class PushDrawerScaffoldState extends State<PushDrawerScaffold> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );

  void open() => _c.forward();
  void close() => _c.reverse();
  void toggle() => _c.isDismissed ? open() : close();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = context.screenWidth;
    final drawerW = screenW * widget.widthFactor;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final sign = isRtl ? -1.0 : 1.0; // RTL: page moves left, LTR: page moves right

    return GestureDetector(
      onHorizontalDragUpdate: (d) {
        _c.value = (_c.value + (d.primaryDelta! * sign) / drawerW).clamp(0.0, 1.0);
      },
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity! * sign;
        if (v.abs() > 700) {
          v > 0 ? open() : close();
        } else {
          _c.value > 0.5 ? open() : close();
        }
      },
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final drawerOffset = sign * (_c.value - 1) * drawerW;
          final pageOffset = sign * drawerW * _c.value;

          return Stack(
            children: [
              // Drawer: slides in from off-screen, pushing the page
              Offstage(
                offstage: _c.value == 0,
                child: Transform.translate(
                  offset: Offset(drawerOffset, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: SizedBox(
                      width: drawerW,
                      height: double.infinity,
                      child: widget.drawer,
                    ),
                  ),
                ),
              ),

              // Page: pushed aside by the drawer
              Transform.translate(
                offset: Offset(pageOffset, 0),
                child: Stack(
                  children: [
                    child!,
                    // tap the visible part of the page to close
                    if (_c.value > 0)
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: close,
                          child: Container(color: Colors.black26),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
        child: Material(
          child: widget.child,
        ),
      ),
    );
  }
}
