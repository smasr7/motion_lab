import 'package:material_ui/material_ui.dart';

class StaggeredDemo extends StatefulWidget {
  const StaggeredDemo({super.key});

  @override
  State<StaggeredDemo> createState() => _StaggeredDemoState();
}

class _StaggeredDemoState extends State<StaggeredDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2));

  late final Animation<double> _opacity = Tween<double>(begin: 0, end: 1)
      .animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.25)),
  );

  late final Animation<double> _width = Tween<double>(begin: 50, end: 200)
      .animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.25, 0.6, curve: Curves.easeOut),
    ),
  );

  late final Animation<BorderRadius?> _radius = BorderRadiusTween(
    begin: BorderRadius.circular(4),
    end: BorderRadius.circular(75),
  ).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.5, 0.8)),
  );

  late final Animation<Color?> _color =
      ColorTween(begin: Colors.indigo, end: Colors.orange).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.75, 1.0)),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staggered animation'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const StaggeredListDemo()),
            ),
            child: const Text('List entrance'),
          ),
        ],
      ),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Opacity(
            opacity: _opacity.value,
            child: Container(
              width: _width.value,
              height: 150,
              decoration: BoxDecoration(
                color: _color.value,
                borderRadius: _radius.value,
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.isCompleted
            ? _controller.reverse()
            : _controller.forward(),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}

class StaggeredListDemo extends StatefulWidget {
  const StaggeredListDemo({super.key});

  @override
  State<StaggeredListDemo> createState() => _StaggeredListDemoState();
}

class _StaggeredListDemoState extends State<StaggeredListDemo>
    with SingleTickerProviderStateMixin {
  static const _items = [
    ('Warm up', 'Set up the controller and intervals'),
    ('Slide in', 'Each row waits 10% longer than the last'),
    ('Ease out', 'Smooth deceleration as tiles settle'),
    ('One ticker', 'All five rows share a single controller'),
    ('Clean up', 'Disposed automatically when popped'),
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  late final List<Animation<Offset>> _slides = List.generate(
    _items.length,
    (i) => Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(i * 0.1, i * 0.1 + 0.5, curve: Curves.easeOut),
      ),
    ),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered list entrance')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        itemBuilder: (context, i) {
          final (title, subtitle) = _items[i];
          return SlideTransition(
            position: _slides[i],
            child: Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(title),
                subtitle: Text(subtitle),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.forward(from: 0),
        child: const Icon(Icons.replay),
      ),
    );
  }
}
