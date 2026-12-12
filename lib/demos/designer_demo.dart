import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);

  bool _liked = false;
  String _riveInfo = 'loading…';
  SMITrigger? _trigger;
  SMIBool? _flag;
  SMINumber? _number;

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward();
    } else {
      _lottie.reverse();
    }
  }

  void _onRiveInit(Artboard artboard) {
    if (artboard.stateMachines.isEmpty) {
      setState(() => _riveInfo = 'no state machine in this file');
      return;
    }
    final controller = StateMachineController.fromArtboard(
      artboard,
      artboard.stateMachines.first.name,
    );
    if (controller == null) return;
    artboard.addController(controller);

    // Drive the first input of the machine, whatever type it is.
    final input = controller.inputs.isEmpty ? null : controller.inputs.first;
    if (input == null) {
      setState(() => _riveInfo = 'state machine has no inputs');
      return;
    }
    final name = input.name;
    if (input is SMITrigger) {
      _trigger = controller.findInput<bool>(name) as SMITrigger?;
    } else if (input is SMIBool) {
      _flag = controller.findInput<bool>(name) as SMIBool?;
    } else if (input is SMINumber) {
      _number = controller.findInput<double>(name) as SMINumber?;
    }
    setState(() => _riveInfo = 'input: $name');
  }

  void _pokeRive() {
    if (_trigger != null) {
      _trigger!.fire();
    } else if (_flag != null) {
      _flag!.value = !_flag!.value;
    } else if (_number != null) {
      _number!.value = (_number!.value + 1) % 4;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: tap the heart (plays forward, then in reverse)'),
          GestureDetector(
            onTap: _toggleLike,
            child: Lottie.asset(
              'assets/lottie/heart.json',
              controller: _lottie,
              height: 160,
              onLoaded: (composition) {
                _lottie.duration = composition.duration;
              },
            ),
          ),
          Center(child: Text(_liked ? 'Liked' : 'Not liked')),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          Text(_riveInfo),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _pokeRive,
            child: const Text('Change Rive input'),
          ),
        ],
      ),
    );
  }
}
