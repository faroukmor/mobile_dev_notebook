import 'package:flutter/material.dart';
import 'package:smartnote/widgets/add_category_dialog.dart';
import 'package:smartnote/widgets/delete_category_dialog.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/models/category.dart';
import 'package:smartnote/models/note.dart';
import 'package:smartnote/screens/editor_screen.dart';
import 'package:smartnote/screens/settings_screen.dart';
import 'package:smartnote/services/category_service.dart';
import 'package:smartnote/services/date_service.dart';
import 'package:smartnote/services/note_service.dart';
import 'package:smartnote/services/view_preferences_service.dart';
import 'package:smartnote/widgets/app_background.dart';
import 'package:smartnote/widgets/category_drawer.dart';
import 'package:smartnote/widgets/date_header_bar.dart';
import 'package:smartnote/widgets/home_bottom_bar.dart';
import 'package:smartnote/widgets/note_search_field.dart';
import 'package:smartnote/widgets/notes_view.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  List<Note> notes = [];
  List<Category> categories = [];
  String searchText = '';
  int? selectedCategoryId;
  int tab = 0;
  bool isGrid = false;
  String selectedDateFilter = 'all';

  @override
  void initState() {
    super.initState();
    loadCategories();
    loadNotes();
    loadPrefs();
  }

  Future<void> openSettings() async {
    await Navigator.push<Settings>(
      context,
      MaterialPageRoute(builder: (context) => Settings()),
    );
  }

  Future<void> loadPrefs() async {
    final savedIsGrid = await ViewPreferencesService.loadIsGrid();
    if (!mounted) return;
    setState(() {
      isGrid = savedIsGrid;
    });
  }

  Future<void> toggleGrid() async {
    setState(() {
      isGrid = !isGrid;
    });
    await ViewPreferencesService.saveIsGrid(isGrid);
  }

  Future<void> loadCategories() async {
    final result = await CategoryService.getAll();
    if (!mounted) return;
    setState(() {
      categories = result;
    });
  }

  Future<void> loadNotes() async {
    final result = await NoteService.getNotes(
      search: searchText,
      categoryId: selectedCategoryId,
      onlyFavorites: tab == 1,
    );
    final lang = langOf(context);
    final filteredNotes = DateService.filterNotesByDate(
      allNotes: result,
      selectedDateFilter: selectedDateFilter,
      lang: lang,
    );
    if (!mounted) return;
    setState(() {
      notes = filteredNotes;
    });
  }

  Future<void> openEditor([Note? note]) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => EditorPage(note: note)),
    );

    if (result != null) {
      await NoteService.save(result);
    }
    loadNotes();
  }

  Future<void> toggleFavorite(Note note) async {
    await NoteService.toggleFavorite(note);
    loadNotes();
  }

  Future<void> addCategoryDialog() async {
    final name = await AddCategoryDialog.show(context);

    if (name == null || name.isEmpty) return;

    final ok = await CategoryService.add(name);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t(context, 'categoryExists'))),
      );
    }
    loadCategories();
  }

  Future<void> deleteCategoryDialog(Category c) async {
    final sure = await DeleteCategoryDialog.show(context, c);

    if (sure == true) {
      await CategoryService.delete(c.id);
      if (selectedCategoryId == c.id) selectedCategoryId = null;
      await loadCategories();
      loadNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(child: Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.menu, color: Theme.of(context).colorScheme.onPrimaryContainer),
          onPressed: () => scaffoldKey.currentState!.openDrawer(),
        ),
        title: Text(tab == 0 ? t(context, 'myNotes') : t(context, 'favorites'),
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer)),
        actions: [
          IconButton(
            icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
            onPressed: toggleGrid,
          ),
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () => openSettings(),
          ),
          SizedBox(width: 10),
        ],
      ),
      drawer: CategoryDrawer(
        categories: categories,
        selectedCategoryId: selectedCategoryId,
        onCategorySelected: (id) {
          setState(() {
            selectedCategoryId = id;
          });
          loadNotes();
        },
        onAddCategory: addCategoryDialog,
        onDeleteCategory: deleteCategoryDialog,
      ),
      body: Column(
        children: [
          NoteSearchField(
            onChanged: (value) {
              searchText = value.trim();
              loadNotes();
            },
          ),
          DateHeaderBar(
            lang: langOf(context),
            selectedDateFilter: selectedDateFilter,
            onChanged: (value) {
              setState(() {
                selectedDateFilter = value;
              });
              loadNotes();
            },
          ),
          Expanded(
            child: NotesView(
              notes: notes,
              categories: categories,
              isGrid: isGrid,
              onOpen: openEditor,
              onToggleFavorite: toggleFavorite,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openEditor(),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: HomeBottomBar(
        selectedIndex: tab,
        onSelected: (index) {
          setState(() {
            tab = index;
          });
          loadNotes();
        },
      ),
    ));
  }
}
