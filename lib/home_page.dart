import 'package:flutter/material.dart';
import 'data/local/db_helper.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, Object?>> allNotes = [];
  DBHelper? dbRef;
  bool isGridView = false;
  bool isSearchVisible = false;
  bool showOnlyFavorites = false;
  String searchQuery = "";
  final searchController = TextEditingController();
  final titleController = TextEditingController();
  final descController = TextEditingController();

  final List<Color> noteColors = [
    Colors.white,
    Colors.red.shade100,
    Colors.blue.shade100,
    Colors.green.shade100,
    Colors.yellow.shade100,
    Colors.orange.shade100,
    Colors.purple.shade100,
    Colors.teal.shade100,
  ];
  Color selectedColor = Colors.white;

  @override
  void initState() {
    super.initState();
    dbRef = DBHelper.getInstance;
    _refreshNotes();
  }

  void _refreshNotes() async {
    final data = await dbRef!.getAllNotes(
      query: searchQuery,
      onlyFavorites: showOnlyFavorites,
    );
    setState(() {
      allNotes = data;
    });
  }

  void _showNoteSheet({
    int? id,
    String? initialTitle,
    String? initialDesc,
    int? initialColor,
  }) {
    if (id != null) {
      titleController.text = initialTitle ?? "";
      descController.text = initialDesc ?? "";
      selectedColor = initialColor != null ? Color(initialColor) : Colors.white;
    } else {
      titleController.clear();
      descController.clear();
      selectedColor = Colors.white;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: BoxDecoration(
                color: selectedColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    id == null ? "Create New Note" : "Update Note",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: titleController,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: const InputDecoration(
                      hintText: "Title",
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                  const Divider(),
                  TextField(
                    controller: descController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: "Start typing...",
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Pick a color",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: noteColors.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              selectedColor = noteColors[index];
                            });
                          },
                          child: Container(
                            width: 40,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: noteColors[index],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedColor == noteColors[index]
                                    ? Colors.deepPurple
                                    : Colors.grey.shade300,
                                width: selectedColor == noteColors[index]
                                    ? 2
                                    : 1,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () async {
                        final title = titleController.text;
                        final desc = descController.text;
                        if (title.isNotEmpty || desc.isNotEmpty) {
                          bool check = false;
                          if (id == null) {
                            check = await dbRef!.addNote(
                              title: title,
                              content: desc,
                              date: DateTime.now().toString(),
                              color: selectedColor.value,
                            );
                          } else {
                            check = await dbRef!.updateNote(
                              id: id,
                              title: title,
                              content: desc,
                              color: selectedColor.value,
                            );
                          }

                          if (check) {
                            _refreshNotes();
                            if (context.mounted) Navigator.pop(context);
                          }
                        }
                      },
                      child: Text(id == null ? "Save Note" : "Update Changes"),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            floating: true,
            pinned: true,
            backgroundColor: Colors.deepPurple.shade50,
            title: const Text("My Notes"),
            actions: [
              IconButton(
                icon: Icon(
                  showOnlyFavorites ? Icons.favorite : Icons.favorite_border,
                  color: showOnlyFavorites ? Colors.red : null,
                ),
                onPressed: () {
                  setState(() {
                    showOnlyFavorites = !showOnlyFavorites;
                  });
                  _refreshNotes();
                },
              ),
              IconButton(
                icon: Icon(isGridView ? Icons.view_list : Icons.grid_view),
                onPressed: () {
                  setState(() {
                    isGridView = !isGridView;
                  });
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  searchQuery = value;
                  _refreshNotes();
                },
                decoration: InputDecoration(
                  hintText: "Search notes...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          if (allNotes.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.note_alt_outlined,
                      size: 80,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "No notes found",
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: isGridView
                  ? SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.9,
                          ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildNoteCard(allNotes[index]),
                        childCount: allNotes.length,
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildNoteCard(allNotes[index]),
                        ),
                        childCount: allNotes.length,
                      ),
                    ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: () => _showNoteSheet(),
        label: const Text("New Note"),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildNoteCard(Map<String, Object?> note) {
    final id = note[DBHelper.columnId] as int;
    final title = note[DBHelper.columnTitle]?.toString() ?? "";
    final content = note[DBHelper.columnContent]?.toString() ?? "";
    final dateStr = note[DBHelper.columnDate]?.toString() ?? "";
    final colorVal = note[DBHelper.columnColor] as int? ?? Colors.white.value;
    final isFav = (note[DBHelper.columnIsFavorite] as int? ?? 0) == 1;

    String formattedDate = "";
    if (dateStr.isNotEmpty) {
      DateTime dt = DateTime.parse(dateStr);
      formattedDate = DateFormat('MMM dd, yyyy').format(dt);
    }

    return GestureDetector(
      onTap: () => _showNoteSheet(
        id: id,
        initialTitle: title,
        initialDesc: content,
        initialColor: colorVal,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color(colorVal),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : Colors.grey,
                    size: 20,
                  ),
                  onPressed: () async {
                    await dbRef!.toggleFavorite(id, !isFav);
                    _refreshNotes();
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              content,
              maxLines: isGridView ? 4 : 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade800, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formattedDate,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                  onPressed: () async {
                    bool confirm = await _showDeleteDialog();
                    if (confirm) {
                      await dbRef!.deleteNote(id);
                      _refreshNotes();
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showDeleteDialog() async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Delete Note?"),
            content: const Text("This action cannot be undone."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "Delete",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }
}
