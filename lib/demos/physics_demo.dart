import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController.unbounded(vsync: this);
  late final AnimationController _dropController =
      AnimationController(vsync: this);

  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation =
      const AlwaysStoppedAnimation(Alignment.center);
  bool _dismissed = false;
  bool _flinging = false;
  bool _isFalling = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onSpringTick);
    _dropController.addStatusListener(_onDropStatus);
  }

  void _onSpringTick() {
    final next = _animation.value;
    if (_flinging && (next.x.abs() > 2.4 || next.y.abs() > 2.4)) {
      _controller.stop();
      setState(() {
        _dragAlignment = next;
        _dismissed = true;
        _flinging = false;
      });
      return;
    }
    setState(() => _dragAlignment = next);
  }

  void _onDropStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _isFalling) {
      _isFalling = false;
      const bounceSpring = SpringDescription(
        mass: 1,
        stiffness: 180,
        damping: 8,
      );
      _dropController.animateWith(
        SpringSimulation(bounceSpring, 1.0, 1.0, -3.8),
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onSpringTick);
    _controller.dispose();
    _dropController.removeStatusListener(_onDropStatus);
    _dropController.dispose();
    super.dispose();
  }

  void _runSpringOrFling(Offset pixelsPerSecond, Size size) {
    final speed = pixelsPerSecond.distance;
    if (speed > 900) {
      // Stretch goal 1: fast fling sends the card off screen with FrictionSimulation.
      final unitsPerSec = Offset(
        pixelsPerSecond.dx / (size.width / 2),
        pixelsPerSecond.dy / (size.height / 2),
      );
      final unitSpeed = unitsPerSec.distance;
      final dir = unitSpeed == 0 ? const Offset(1, 0) : unitsPerSec / unitSpeed;
      final start = _dragAlignment;

      _flinging = true;
      _animation = _controller.drive(
        AlignmentTween(
          begin: start,
          end: Alignment(start.x + dir.dx, start.y + dir.dy),
        ),
      );
      _controller.animateWith(FrictionSimulation(0.15, 0, unitSpeed));
      return;
    }

    _flinging = false;
    _animation = _controller.drive(
      AlignmentTween(begin: _dragAlignment, end: Alignment.center),
    );
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _dropController.stop();
    _isFalling = true;
    _dropController.value = 0;
    _dropController.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  void _resetCard() {
    _controller.stop();
    setState(() {
      _dismissed = false;
      _flinging = false;
      _dragAlignment = Alignment.center;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Physics: spring'),
        actions: [
          TextButton.icon(
            onPressed: _dropBall,
            icon: const Icon(Icons.arrow_downward),
            label: const Text('Drop'),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: _dismissed
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Card flung off screen!'),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _resetCard,
                          child: const Text('Bring back'),
                        ),
                      ],
                    ),
                  )
                : GestureDetector(
                    onPanDown: (_) {
                      _flinging = false;
                      _controller.stop();
                    },
                    onPanUpdate: (details) => setState(() {
                      _dragAlignment += Alignment(
                        details.delta.dx / (size.width / 2),
                        details.delta.dy / (size.height / 2),
                      );
                    }),
                    onPanEnd: (details) => _runSpringOrFling(
                      details.velocity.pixelsPerSecond,
                      size,
                    ),
                    child: Align(
                      alignment: _dragAlignment,
                      child: const Card(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FlutterLogo(size: 96),
                              SizedBox(height: 8),
                              Text('Drag slowly or fling fast'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          // Gravity ball on the right side
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _dropController,
              builder: (context, child) {
                final y = -0.85 + _dropController.value * 1.7;
                return Align(
                  alignment: Alignment(0.85, y),
                  child: child,
                );
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Colors.teal,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
