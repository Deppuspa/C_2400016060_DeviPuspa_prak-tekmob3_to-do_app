import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class TodoItem {
  final String id;
  String title;
  String description;
  IconData icon;
  bool isDone;

  TodoItem({
    required this.id,
    required this.title,
    this.description = '',
    this.icon = Icons.menu_book, 
    this.isDone = false,
  });
}

typedef RemovedItemBuilder<T> = Widget Function(
    T item, BuildContext context, Animation<double> animation);

class TodoListModel {
  TodoListModel({
    required this.listKey,
    required this.removedItemBuilder,
    List<TodoItem>? initialItems,
  }) : _items = List<TodoItem>.from(initialItems ?? []);

  final GlobalKey<AnimatedListState> listKey;
  final RemovedItemBuilder<TodoItem> removedItemBuilder;
  final List<TodoItem> _items;

  AnimatedListState? get _animatedList => listKey.currentState;

  void insert(int index, TodoItem item) {
    _items.insert(index, item);
    _animatedList!.insertItem(index);
  }

  TodoItem removeAt(int index) {
    final removed = _items.removeAt(index);
    _animatedList!.removeItem(
      index,
      (context, animation) => removedItemBuilder(removed, context, animation),
    );
    return removed;
  }

  int get length => _items.length;
  TodoItem operator [](int index) => _items[index];
  int indexOf(TodoItem item) => _items.indexOf(item);

  List<TodoItem> get allItems => List.unmodifiable(_items);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;
  final List<TodoItem> _doneItems = [];

  void _onItemDone(TodoItem item) {
    setState(() {
      _doneItems.add(item);
    });
  }

  void _onDeleteDone(TodoItem item) {
    setState(() {
      _doneItems.remove(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5FF),
      body: Column(
        children: [
          Expanded(
            child: _selectedIndex == 0
                ? GeneratorPage(onItemDone: _onItemDone)
                : FavoritesPage(
                    doneItems: _doneItems,
                    onDelete: _onDeleteDone,
                  ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFFD8B4FE),
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  _BottomNavItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    selected: _selectedIndex == 0,
                    onTap: () => setState(() => _selectedIndex = 0),
                  ),
                  _BottomNavItem(
                    icon: Icons.favorite_rounded,
                    label: 'Favorite',
                    selected: _selectedIndex == 1,
                    onTap: () => setState(() => _selectedIndex = 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? const Color(0xFF6A0DAD) : const Color(0xFF9B59B6);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 26, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      selected ? FontWeight.bold : FontWeight.normal,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GeneratorPage extends StatefulWidget {
  final void Function(TodoItem item) onItemDone;

  const GeneratorPage({super.key, required this.onItemDone});

  @override
  State<GeneratorPage> createState() => _GeneratorPageState();
}

class _GeneratorPageState extends State<GeneratorPage> {
  final GlobalKey<AnimatedListState> _listKey =
      GlobalKey<AnimatedListState>();
  late TodoListModel _list;
  int _nextId = 0;

  @override
  void initState() {
    super.initState();
    _list = TodoListModel(
      listKey: _listKey,
      removedItemBuilder: _buildRemovedItem,
    );
  }

  Widget _buildItem(
      BuildContext context, int index, Animation<double> animation) {
    return TodoCard(
      key: ValueKey(_list[index].id), 
      animation: animation,
      todo: _list[index],
      onDone: () => _markDone(index),
    );
  }

  Widget _buildRemovedItem(
      TodoItem item, BuildContext context, Animation<double> animation) {
    return TodoCard(
      key: ValueKey('removed_${item.id}'), 
      animation: animation,
      todo: item,
      onDone: null,
    );
  }

  void _insert() {
    final item = TodoItem(
      id: '${DateTime.now().millisecondsSinceEpoch}_${_nextId++}',
      title: '',
      description: '',
      icon: Icons.menu_book,
    );
    _list.insert(_list.length, item);
  }

  void _markDone(int index) {
    final item = _list[index];
    item.isDone = true;
    widget.onItemDone(item);
    _list.removeAt(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5FF),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(width: 42),

                  Expanded(
                    child: Column(
                      children: const [
                        Icon(Icons.favorite, color: Colors.pink, size: 30),
                        SizedBox(height: 4),
                        Text(
                          'To-Do List',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6A0DAD),
                          ),
                        ),
                      ],
                    ),
                  ),

                  GestureDetector(
                    onTap: _insert,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6A0DAD),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x446A0DAD),
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.add,
                          color: Colors.white, size: 26),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 6),

            Expanded(
              child: AnimatedList(
                key: _listKey,
                initialItemCount: _list.length,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemBuilder: _buildItem,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TodoCard extends StatefulWidget {
  final Animation<double> animation;
  final TodoItem todo;
  final VoidCallback? onDone;

  const TodoCard({
    super.key,
    required this.animation,
    required this.todo,
    required this.onDone,
  });

  @override
  State<TodoCard> createState() => _TodoCardState();
}

class _TodoCardState extends State<TodoCard> {
  late final TextEditingController _controller;
  late final TextEditingController _descController;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.todo.title);
    _descController = TextEditingController(text: widget.todo.description);
  }

  @override
  void dispose() {
    _controller.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: SizeTransition(
        sizeFactor: widget.animation,
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE7F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon( // 
                    Icons.menu_book,
                    color: Color(0xFF6A0DAD),
                    size: 24,
                  ),
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _controller,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C003E),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Tulis kegiatan...',
                          hintStyle: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (val) {
                          widget.todo.title = val;
                        },
                      ),
                      TextField(
                        controller: _descController,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        decoration: InputDecoration(
                          hintText: 'Tambah deskripsi...',
                          hintStyle: TextStyle(
                            color: Colors.grey[350],
                            fontSize: 12,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (val) {
                          widget.todo.description = val;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                GestureDetector(
                  onTap: widget.onDone == null
                      ? null
                      : () {
                          setState(() => _checked = true);
                          Future.delayed(
                            const Duration(milliseconds: 300),
                            widget.onDone!,
                          );
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _checked
                          ? const Color(0xFF6A0DAD)
                          : Colors.transparent,
                      border: Border.all(
                        color: const Color(0xFF6A0DAD),
                        width: 2.2,
                      ),
                    ),
                    child: _checked
                        ? const Icon(Icons.check,
                            color: Colors.white, size: 18)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  final List<TodoItem> doneItems;
  final void Function(TodoItem) onDelete;

  const FavoritesPage({
    super.key,
    required this.doneItems,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E5FF),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 28, 16, 12),
              child: Center(
                child: Text(
                  'DONE!!',
                  style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6A0DAD),
                    letterSpacing: 3,
                  ),
                ),
              ),
            ),

            Expanded(
              child: doneItems.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada kegiatan selesai.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.purple[300],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: doneItems.length,
                      itemBuilder: (ctx, i) {
                        final todo = doneItems[i];
                        return DoneCard(
                          key: ValueKey(todo.id),
                          todo: todo,
                          onDelete: () => onDelete(todo),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class DoneCard extends StatelessWidget {
  final TodoItem todo;
  final VoidCallback onDelete;

  const DoneCard({
    super.key,
    required this.todo,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE7F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon( 
                Icons.menu_book,
                color: Color(0xFF6A0DAD),
                size: 24,
              ),
            ),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    todo.title.isEmpty ? '(tanpa judul)' : todo.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C003E),
                    ),
                  ),
                  if (todo.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        todo.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}