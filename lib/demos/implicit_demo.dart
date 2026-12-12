import 'package:material_ui/material_ui.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedPadding(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                padding: EdgeInsets.all(_big ? 24 : 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOut,
                  width: _big ? 220 : 100,
                  height: _big ? 220 : 100,
                  decoration: BoxDecoration(
                    color: _big ? Colors.teal : Colors.orange,
                    borderRadius: BorderRadius.circular(_big ? 48 : 8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 500),
                  style: TextStyle(
                    fontSize: _big ? 22 : 14,
                    fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                    color: _big ? Colors.teal : Colors.grey.shade700,
                  ),
                  child: const Text('Hello, motion!'),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 260,
                height: 44,
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutBack,
                  alignment:
                      _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: Chip(
                    label: Text(_big ? 'Expanded' : 'Compact'),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Taps: '),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: Text(
                      '$_count',
                      key: ValueKey(_count),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() {
          _big = !_big;
          _count++;
        }),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
