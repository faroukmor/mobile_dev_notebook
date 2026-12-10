import 'package:flutter/material.dart';
import 'database/db.dart';
import 'note.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'ai_service.dart';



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
        const SnackBar(content: Text('Écrivez d\'abord du texte')),
      );
      return;
    }
      if ((await getAiUrl()).isEmpty) {
      final configured = await showAiSettingsDialog();
      if (!configured) return;
    }
    setState(() {
      aiLoading = true;
    });

    try {
          final result = await askAI(
        'Rewrite the following text to make it clearer and better written. '
        'Return only the rewritten text, with no introduction or comments.\n\n'
        'Text:\n$text',
      );
            contentController.text = '$text\n\n--- Improved version ---\n${result.trim()}';
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('IA indisponible (PC allumé ? même Wi-Fi ?)')),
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
    final urlController = TextEditingController(text: await getAiUrl());
    if (!mounted) return false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Connexion IA'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                labelText: 'Adresse du serveur Ollama',
                hintText: 'http://192.168.1.5:11434',
              ),
            ),
            const SizedBox(height: 8),
            const Text('Modèle utilisé : llama3.2:1b', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Enregistrer')),
        ],
      ),
    );

    if (saved == true) {
      await saveAiUrl(urlController.text);
      return true;
    }
    return false;
  }

  Future<void> addQuote() async {
  setState(() {
    loadingQuote = true;
  });

  try {
    final response = await http
        .get(Uri.parse('https://dummyjson.com/quotes/random'))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) throw Exception('Erreur serveur');

    final data = jsonDecode(response.body);
    final quote = '“${data['quote']}” — ${data['author']}';
    contentController.text = contentController.text.isEmpty
        ? quote
        : '${contentController.text}\n\n$quote';
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de récupérer une citation')),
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
    final result = await DB.instance.getCategories();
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
        const SnackBar(content: Text('Le titre et le contenu sont obligatoires')),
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
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette note ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );

    if (sure == true) {
      await DB.instance.deleteNote(widget.note!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: const Color.fromARGB(255, 1, 44, 42),
      appBar: AppBar(
        title: Text(widget.note == null ? 'Nouvelle note' : 'Modifier la note'),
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
            icon: const Icon(Icons.settings),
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
        decoration: const InputDecoration(
          labelText: 'Titre',
          border: OutlineInputBorder(),
        ),
      ),

      const SizedBox(height: 16),

      // Category
        DropdownButtonFormField<int?>(
        value: categories.any((c) => c.id == categoryId) ? categoryId : null,
        decoration: const InputDecoration(
          labelText: 'Catégorie',
          border: OutlineInputBorder(),
        ),
        items: [
          const DropdownMenuItem<int?>(value: null, child: Text('Aucune')),
          ...categories.map((category) {
            return DropdownMenuItem<int?>(
              value: category.id,
              child: Text(category.name),
            );
          }),
        ],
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
          decoration: const InputDecoration(
            labelText: 'Contenu',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
        ),
      ),

      const SizedBox(height: 16),

      // Bottom buttons
            // Bottom buttons
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: loadingQuote ? null : addQuote,
              icon: loadingQuote
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.format_quote),
              label: const Text('Citation'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 55)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: aiLoading ? null : improveWithAI,
              icon: const Icon(Icons.auto_awesome),
              label: Text(aiLoading ? '...' : 'IA'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 55)),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: save,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 83, 34, 168),
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 55),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Enregistrer',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    ],
  ),
),
    );
  }
}