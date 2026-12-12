import 'package:material_ui/material_ui.dart';

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const labels = ['Red', 'Green', 'Blue', 'Amber'];
  static const double radius = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    HeroDetail(tag: 'box-$i', label: labels[i], color: color, index: i),
              )),
              child: Stack(
                children: [
                  Hero(
                    tag: 'box-$i',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: Container(color: color),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Hero(
                      tag: 'title-$i',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          labels[i],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.tag,
    required this.label,
    required this.color,
    required this.index,
  });

  final String tag;
  final String label;
  final Color color;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        children: [
          Stack(
            children: [
              Hero(
                tag: tag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(HeroDemo.radius),
                  child: Container(height: 300, color: color),
                ),
              ),
              Positioned(
                left: 16,
                bottom: 16,
                child: Hero(
                  tag: 'title-$index',
                  child: Material(
                    color: Colors.transparent,
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
                'Same tag on two routes: Flutter flies the widget between them.'),
          ),
        ],
      ),
    );
  }
}
