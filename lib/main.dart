import 'package:flutter/material.dart';
import 'db.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes SQLite',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const NotesPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    final data = await NotesDatabase.instance.getNotes();
    setState(() => notes = data);
  }

  Future<void> saveNote() async {
    if (_formKey.currentState!.validate()) {
      await NotesDatabase.instance.createNote(_controller.text);
      _controller.clear();
      await loadNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notes SQLite")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Enter a note",
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Note cannot be empty";
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: saveNote,
                    child: const Text("Add"),
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: notes.isEmpty
                  ? const Center(child: Text("No notes yet"))
                  : ListView.builder(
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return Card(
                    child: ListTile(
                      title: Text(note['text']),
                      subtitle: Text(
                        DateTime.parse(note['createdAt']).toString(),
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
