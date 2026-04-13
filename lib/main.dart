import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
// import 'package:flutter_pdfview/flutter_pdfview.dart'; // Uncomment if using PDFView

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Knit app',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(title: 'Knit app Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  final String title;

  const MyHomePage({super.key, required this.title});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

// Sample projects list
List<Project> projects = [];

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _projectNameController = TextEditingController();

  void addProject(String name) {
    final newProject = Project(
      id: DateTime.now().toString(),
      name: name,
    );
    setState(() {
      projects.add(newProject);
    });
  }

  @override
  void dispose() {
    _projectNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: ListView.builder(
        itemCount: projects.length,
        itemBuilder: (context, index) {
          final project = projects[index];
          return ListTile(
            title: Text(project.name),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProjectScreen(project: project),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Show dialog to input project name
          await showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('New Project'),
              content: TextField(
                controller: _projectNameController,
                decoration: const InputDecoration(hintText: 'Enter project name'),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_projectNameController.text.isNotEmpty) {
                      addProject(_projectNameController.text);
                      _projectNameController.clear();
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          );
        },
        tooltip: 'Add Project',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ProjectScreen extends StatefulWidget {
  final Project project;

  const ProjectScreen({super.key, required this.project});

  @override
  State<ProjectScreen> createState() => _ProjectScreenState();
}

class _ProjectScreenState extends State<ProjectScreen> {
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.project.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _incrementRow() {
    setState(() {
      widget.project.currentRow++;
      checkReminders(widget.project);
    });
  }

  void _decrementRow() {
    setState(() {
      if (widget.project.currentRow > 0) {
        widget.project.currentRow--;
      }
    });
  }

  Future<void> _pickPdf() async {
    await pickPdf(widget.project);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.project.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("Working on ${widget.project.name}"),
            const SizedBox(height: 20),
            // Row display
            Row(
              children: [
                Text(
                  "Row ${widget.project.currentRow} / ${widget.project.targetRows}",
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 20),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: _decrementRow,
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _incrementRow,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _pickPdf,
              child: const Text('Pick PDF'),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: widget.project.pdfPaths.length,
                itemBuilder: (context, index) {
                  final path = widget.project.pdfPaths[index];
                  // Use a PDF viewer widget here if you like
                  return ListTile(
                    title: Text('PDF ${index + 1}'),
                    subtitle: Text(path),
                    onTap: () {
                      // Implement PDF viewing if needed
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _notesController,
              maxLines: 6,
              onChanged: (value) {
                widget.project.notes = value;
              },
              decoration: const InputDecoration(
                labelText: "Project Notes",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void checkReminders(Project project) {
  for (var reminder in project.reminders) {
    if (!reminder.triggered && reminder.rowNumber == project.currentRow) {
      reminder.triggered = true;
      print("Reminder: ${reminder.message}");
      // Show notification or dialog
    }
  }
}

void addReminder(Project project, int row, String message) {
  project.reminders.add(RowReminder(rowNumber: row, message: message));
}

// PDF picker
Future<void> pickPdf(Project project) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['pdf'],
  );
  if (result != null) {
    project.pdfPaths.add(result.files.single.path!);
  }
}

// Models
class Project {
  final String id;
  String name;

  int currentRow;
  int targetRows;

  List<RowReminder> reminders;
  List<String> pdfPaths;

  String notes;

  Project({
    required this.id,
    required this.name,
    this.currentRow = 0,
    this.targetRows = 0,
    List<RowReminder>? reminders,
    List<String>? pdfPaths,
    this.notes = "",
  })  : reminders = reminders ?? [],
        pdfPaths = pdfPaths ?? [];
}

class RowReminder {
  final int rowNumber;
  final String message;
  bool triggered;

  RowReminder({
    required this.rowNumber,
    required this.message,
    this.triggered = false,
  });
}