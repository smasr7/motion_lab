import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-canned (Material motion)'),
        actions: [
          IconButton(
            tooltip: 'Onboarding (shared axis)',
            icon: const Icon(Icons.swap_horiz),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OnboardingDemo()),
            ),
          ),
        ],
      ),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _tab == 0
            ? const Inbox(key: ValueKey('inbox'))
            : const Starred(key: ValueKey('starred')),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer(
              closedBuilder: (context, open) =>
                  ListTile(title: Text('Message $i'), onTap: open),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

/// Three-step onboarding using SharedAxisTransition, plus a FadeScale dialog.
class OnboardingDemo extends StatefulWidget {
  const OnboardingDemo({super.key});

  @override
  State<OnboardingDemo> createState() => _OnboardingDemoState();
}

class _OnboardingDemoState extends State<OnboardingDemo> {
  static const _steps = [
    ('Welcome', 'Swipe through three short steps.'),
    ('Move along an axis', 'Shared axis shows screens that sit next to each other.'),
    ('All done', 'Tap Back to go through them again.'),
  ];

  int _step = 0;
  bool _reverse = false;

  void _go(int delta) {
    final next = _step + delta;
    if (next < 0 || next >= _steps.length) return;
    setState(() {
      _reverse = delta < 0;
      _step = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final (title, body) = _steps[_step];
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding (shared axis)')),
      body: Column(
        children: [
          Expanded(
            child: PageTransitionSwitcher(
              reverse: _reverse,
              transitionBuilder: (child, primary, secondary) =>
                  SharedAxisTransition(
                animation: primary,
                secondaryAnimation: secondary,
                transitionType: SharedAxisTransitionType.horizontal,
                child: child,
              ),
              child: Center(
                key: ValueKey(_step),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 12),
                      Text(body, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: _step == 0 ? null : () => _go(-1),
                  child: const Text('Back'),
                ),
                TextButton(
                  onPressed: () => showModal<void>(
                    context: context,
                    configuration: const FadeScaleTransitionConfiguration(),
                    builder: (context) => AlertDialog(
                      title: const Text('Fade + scale'),
                      content: const Text('This dialog uses showModal.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Open dialog'),
                ),
                FilledButton(
                  onPressed: _step == _steps.length - 1 ? null : () => _go(1),
                  child: const Text('Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
