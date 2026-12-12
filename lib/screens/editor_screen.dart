import 'package:flutter/material.dart';
import 'package:smartnote/widgets/ai_settings_dialog.dart';
import 'package:smartnote/widgets/delete_note_dialog.dart';
import 'package:smartnote/core/lang_scope.dart';
import 'package:smartnote/models/category.dart';
import 'package:smartnote/models/note.dart';
import 'package:smartnote/services/ai_service.dart';
import 'package:smartnote/services/category_service.dart';
import 'package:smartnote/services/note_service.dart';
import 'package:smartnote/services/quote_service.dart';
import 'package:smartnote/widgets/app_background.dart';
import 'package:smartnote/widgets/category_dropdown.dart';
import 'package:smartnote/widgets/editor_action_buttons.dart';
import 'package:smartnote/widgets/save_button.dart';

class EditorPage extends StatefulWidget {
  final Note? note;
  const EditorPage({super.key, this.note});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  List<Category> categories = [];
  int? categoryId;
  bool favorite = false;
  bool loadingQuote = false;
  bool aiLoading = false;

  Future<void> improveWithAI() async {
    final text = contentController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t(context, 'writeFirst'))),
      );
      return;
    }
    if ((await AiService.getUrl()).isEmpty) {
      final configured = await showAiSettingsDialog();
      if (!configured) return;
    }
    setState(() {
      aiLoading = true;
    });

    try {
      final result = await AiService.improve(text);
      contentController.text = '$text\n\n--- Improved version ---\n${result.trim()}';
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t(context, 'aiUnavailable'))),
        );
      }
    }

    if (mounted) {
      setState(() {
        aiLoading = false;
      });
    }
  }

  Future<bool> showAiSettingsDialog() async {
    final currentUrl = await AiService.getUrl();
    if (!mounted) return false;

    final newUrl = await AiSettingsDialog.show(context, initialUrl: currentUrl);

    if (newUrl != null) {
      await AiService.saveUrl(newUrl);
      return true;
    }
    return false;
  }

  Future<void> addQuote() async {
    setState(() {
      loadingQuote = true;
    });

    try {
      final quote = await QuoteService.fetchRandomQuote();
      contentController.text = contentController.text.isEmpty
          ? quote
          : '${contentController.text}\n\n$quote';
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t(context, 'quoteError'))),
        );
      }
    }

    if (mounted) {
      setState(() {
        loadingQuote = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      categoryId = widget.note!.categoryId;
      titleController.text = widget.note!.title;
      contentController.text = widget.note!.content;
      favorite = widget.note!.favorite;
    }
    loadCategories();
  }

  Future<void> loadCategories() async {
    final result = await CategoryService.getAll();
    if (!mounted) return;
    setState(() {
      categories = result;
    });
  }

  void save() {
    final title = titleController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t(context, 'required'))),
      );
      return;
    }

    final note = widget.note ?? Note(title: title, content: content);
    note.title = title;
    note.content = content;
    note.categoryId = categoryId;
    note.favorite = favorite;
    Navigator.pop(context, note);
  }

  Future<void> deleteNote() async {
    final sure = await DeleteNoteDialog.show(context);

    if (sure == true) {
      await NoteService.delete(widget.note!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(child: Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? t(context, 'newNote') : t(context, 'editNote')),
        actions: [
          IconButton(
            icon: favorite
                ? const Icon(Icons.star, color: Colors.amberAccent)
                : const Icon(Icons.star_border),
            onPressed: () {
              setState(() {
                favorite = !favorite;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.link),
            onPressed: showAiSettingsDialog,
          ),
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: deleteNote,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Title
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: t(context, 'title'),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // Category
            CategoryDropdown(
              categories: categories,
              categoryId: categoryId,
              onChanged: (value) {
                setState(() {
                  categoryId = value;
                });
              },
            ),

            const SizedBox(height: 16),

            // Content takes all remaining space
            Expanded(
              child: TextField(
                controller: contentController,
                expands: true,
                maxLines: null,
                minLines: null,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  labelText: t(context, 'content'),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Bottom buttons
            EditorActionButtons(
              loadingQuote: loadingQuote,
              aiLoading: aiLoading,
              onQuote: addQuote,
              onImprove: improveWithAI,
            ),
            const SizedBox(height: 12),
            SaveButton(onPressed: save),
          ],
        ),
      ),
    ));
  }
}
