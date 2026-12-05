import 'package:flutter/material.dart';
import 'database/db.dart';
import 'database/init/db_init.dart';
import 'editor_page.dart';
import 'note.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDb();
  await loadTheme();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          theme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.light,
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.indigo,
            brightness: Brightness.dark,
            useMaterial3: true,
          ),
          themeMode: mode,
          home: const Home(),
        );
      },
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Note> notes = [];
  List<Category> categories = [];
  String searchText = '';
  int? selectedCategoryId;
  int tab = 0;
  bool isGrid = false;

  @override
  void initState() {
    super.initState();
    loadCategories();
    loadNotes();
    loadPrefs();
  }

  Future<void> loadPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    isGrid = prefs.getBool('isGrid') ?? false;
  });
}

  Future<void> toggleGrid() async {
    setState(() {
      isGrid = !isGrid;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isGrid', isGrid);
  }
  
  Future<void> loadCategories() async {
    final result = await DB.instance.getCategories();
    setState(() {
      categories = result;
    });
  }

  Future<void> loadNotes() async {
    final result = await DB.instance.getNotes(
      search: searchText,
      categoryId: selectedCategoryId,
      onlyFavorites: tab == 1,
    );
    setState(() {
      notes = result;
    });
  }

  String categoryName(int? id) {
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return 'Sans catégorie';
  }

  Future<void> openEditor([Note? note]) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => EditorPage(note: note)),
    );

    if (result != null) {
      await DB.instance.saveNote(result);
    }
    loadNotes();
  }

  Widget buildNoteCard(Note note) {
    return Card(
      child: ListTile(
        title: Text(note.title),
        subtitle: Text(
          '${categoryName(note.categoryId)} · ${note.content}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () => openEditor(note),
        trailing: IconButton(
        icon: Icon(note.favorite ? Icons.star : Icons.star_border),
        onPressed: () async {
          await DB.instance.toggleFavorite(note);
          loadNotes();
        },
      ),
      ),
    );
  }

    Future<void> addCategoryDialog() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle catégorie'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nom de la catégorie'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    final ok = await DB.instance.addCategory(name);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cette catégorie existe déjà')),
      );
    }
    loadCategories();
  }

  Future<void> deleteCategoryDialog(Category c) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer "${c.name}" ?'),
        content: const Text('Les notes de cette catégorie resteront, sans catégorie.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (sure == true) {
      await DB.instance.deleteCategory(c.id);
      if (selectedCategoryId == c.id) selectedCategoryId = null;
      await loadCategories();
      loadNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tab == 0 ? 'Mes notes' : 'Favoris'),
      actions: [
      IconButton(
        icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
        onPressed: toggleGrid,
      ),
      PopupMenuButton<ThemeMode>(
  icon: const Icon(Icons.brightness_6),
  tooltip: 'Thème',
  onSelected: setTheme,
  itemBuilder: (context) => const [
    PopupMenuItem(value: ThemeMode.system, child: Text('system')),
    PopupMenuItem(value: ThemeMode.light, child: Text('light')),
    PopupMenuItem(value: ThemeMode.dark, child: Text('dark')),
  ],
),
    ],),
      
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Rechercher par titre',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                searchText = value.trim();
                loadNotes();
              },
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: const Text('Toutes'),
                    selected: selectedCategoryId == null,
                    onSelected: (_) {
                      selectedCategoryId = null;
                      loadNotes();
                    },
                  ),
                ),
                  for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onLongPress: () => deleteCategoryDialog(c),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: selectedCategoryId == c.id,
                        onSelected: (_) {
                          selectedCategoryId = c.id;
                          loadNotes();
                        },
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ActionChip(
                    avatar: const Icon(Icons.add, size: 18),
                    label: const Text('Nouvelle'),
                    onPressed: addCategoryDialog,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const Center(child: Text('Aucune note'))
                : isGrid
    ? GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.5,
        ),
        itemCount: notes.length,
        itemBuilder: (context, index) => buildNoteCard(notes[index]),
      )
    : ListView.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) => buildNoteCard(notes[index]),
      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openEditor(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
  selectedIndex: tab,
  onDestinationSelected: (index) {
    setState(() {
      tab = index;
    });
    loadNotes();
  },
  destinations: const [
    NavigationDestination(icon: Icon(Icons.notes), label: 'Notes'),
    NavigationDestination(icon: Icon(Icons.star), label: 'Favoris'),
  ],
),
    );
  }
}