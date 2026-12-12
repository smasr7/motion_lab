import 'package:material_ui/material_ui.dart';

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key, this.grid = false});

  /// When true the same data is shown in a two column AnimatedGrid.
  final bool grid;

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _controller = TextEditingController();
  final _items = <String>['Milk', 'Bread', 'Rice'];
  bool _clearing = false;

  static const _enter = Duration(milliseconds: 300);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() => _items.insert(0, text));
    if (widget.grid) {
      _gridKey.currentState!.insertItem(0, duration: _enter);
    } else {
      _listKey.currentState!.insertItem(0, duration: _enter);
    }
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    setState(() {});
    if (widget.grid) {
      _gridKey.currentState!.removeItem(
        index,
        (context, animation) => _tile(removed, animation, leaving: true),
        duration: _enter,
      );
    } else {
      _listKey.currentState!.removeItem(
        index,
        (context, animation) => _tile(removed, animation, leaving: true),
        duration: _enter,
      );
    }
  }

  Future<void> _clearAll() async {
    if (_clearing) return;
    _clearing = true;
    while (_items.isNotEmpty && mounted) {
      _remove(_items.length - 1);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    _clearing = false;
  }

  Widget _tile(String name, Animation<double> animation,
      {bool leaving = false}) {
    final card = Card(
      child: ListTile(
        title: Text(name),
        trailing: leaving
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _remove(_items.indexOf(name)),
              ),
      ),
    );

    if (leaving) {
      return SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(opacity: animation, child: card),
      );
    }
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: card,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          TextButton(onPressed: _clearAll, child: const Text('Clear all')),
          IconButton(
            tooltip: widget.grid ? 'Show list' : 'Show grid',
            icon: Icon(widget.grid ? Icons.view_list : Icons.grid_view),
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ShoppingListDemo(grid: !widget.grid),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                if (widget.grid)
                  AnimatedGrid(
                    key: _gridKey,
                    initialItemCount: _items.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.4,
                    ),
                    itemBuilder: (context, index, animation) =>
                        _tile(_items[index], animation),
                  )
                else
                  AnimatedList(
                    key: _listKey,
                    initialItemCount: _items.length,
                    itemBuilder: (context, index, animation) =>
                        _tile(_items[index], animation),
                  ),
                if (_items.isEmpty)
                  const Center(child: Text('Nothing to buy yet.')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: OutlinedButton(
              onPressed: null,
              child: Text('${_items.length} items'),
            ),
          ),
        ],
      ),
    );
  }
}
