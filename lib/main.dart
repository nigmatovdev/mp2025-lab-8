// Lab 9: Persisting Data in Flutter
// Abdusamad Nigmatov
// 220063

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'dart:io';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Task 3: Restore theme preference on launch
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('darkMode') ?? false;
  
  runApp(MyApp(isDarkMode: isDarkMode));
}

class MyApp extends StatelessWidget {
  final bool isDarkMode;
  
  const MyApp({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 9 - Persisting Data',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const HomeScreen(),
      routes: {
        '/detail': (context) => const NoteDetailScreen(),
      },
    );
  }
}

// ============================================================================
// HOME SCREEN - Navigation to all parts
// ============================================================================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 9 - Persisting Data'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Part A: Shared Preferences',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UsernameScreen()),
              );
            },
            child: const Text('Task 1: Save Simple Data (Username)'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PersistentCounterScreen()),
              );
            },
            child: const Text('Task 2: Counter Persistence'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DarkModeScreen()),
              );
            },
            child: const Text('Task 3: Dark Mode Toggle'),
          ),
          const Divider(),
          const Text(
            'Part B & C: SQLite & CRUD',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NoteAppScreen()),
              );
            },
            child: const Text('Tasks 4-8: Full CRUD Note App'),
          ),
          const Divider(),
          const Text(
            'Part D: Advanced Persistence',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FileStorageScreen()),
              );
            },
            child: const Text('Task 9: File Storage Demo'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HybridStorageApp()),
              );
            },
            child: const Text('Task 10: Hybrid Storage App'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PART A: TASK 1 - Saving Simple Data
// ============================================================================

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final TextEditingController _controller = TextEditingController();
  String _savedUsername = '';

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  // Load saved username when reopening the app
  Future<void> _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username') ?? '';
    setState(() {
      _savedUsername = username;
      _controller.text = username;
    });
  }

  // Task 1: Save input text to SharedPreferences
  Future<void> _saveUsername() async {
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a username')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', _controller.text.trim());
    
    setState(() {
      _savedUsername = _controller.text.trim();
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 1: Save Simple Data'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Enter your username:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Username',
                hintText: 'Enter username',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _saveUsername,
              icon: const Icon(Icons.save),
              label: const Text('Save'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 20),
            const Text(
              'Saved Username:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  _savedUsername.isEmpty ? 'No username saved yet' : _savedUsername,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _savedUsername.isEmpty ? Colors.grey : Colors.blue[900],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'This username will be displayed when you reopen the app.',
              style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PART A: TASK 2 - Counter Persistence
// ============================================================================

class PersistentCounterScreen extends StatefulWidget {
  const PersistentCounterScreen({super.key});

  @override
  State<PersistentCounterScreen> createState() => _PersistentCounterScreenState();
}

class _PersistentCounterScreenState extends State<PersistentCounterScreen> {
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    _loadCounter();
  }

  // Task 2: Load counter value from SharedPreferences
  Future<void> _loadCounter() async {
    final prefs = await SharedPreferences.getInstance();
    final counter = prefs.getInt('counter') ?? 0;
    setState(() {
      _counter = counter;
    });
  }

  // Task 2: Save counter value using SharedPreferences.setInt()
  Future<void> _saveCounter(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('counter', value);
  }

  void _increment() {
    setState(() {
      _counter++;
    });
    _saveCounter(_counter);
  }

  void _decrement() {
    setState(() {
      _counter--;
    });
    _saveCounter(_counter);
  }

  void _reset() async {
    setState(() {
      _counter = 0;
    });
    await _saveCounter(0);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Counter reset')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 2: Counter Persistence'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Counter Value:',
              style: TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 20),
            Text(
              '$_counter',
              style: const TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton(
                  onPressed: _decrement,
                  heroTag: 'decrement',
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 20),
                FloatingActionButton(
                  onPressed: _increment,
                  heroTag: 'increment',
                  child: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
            ),
            const SizedBox(height: 40),
            Card(
              color: Colors.green[50],
              margin: const EdgeInsets.symmetric(horizontal: 32),
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'This counter remembers its value even after restarting the app!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PART A: TASK 3 - Dark Mode Toggle
// ============================================================================

class DarkModeScreen extends StatefulWidget {
  const DarkModeScreen({super.key});

  @override
  State<DarkModeScreen> createState() => _DarkModeScreenState();
}

class _DarkModeScreenState extends State<DarkModeScreen> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  // Task 3: Restore theme preference from SharedPreferences
  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('darkMode') ?? false;
    setState(() {
      _isDarkMode = isDark;
    });
  }

  // Task 3: Save theme preference (true/false) in SharedPreferences
  Future<void> _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    setState(() {
      _isDarkMode = value;
    });

    // Update the app theme
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MaterialApp(
            title: 'Lab 9 - Persisting Data',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            themeMode: value ? ThemeMode.dark : ThemeMode.light,
            home: const DarkModeScreen(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 3: Dark Mode Toggle'),
        actions: [
          Switch(
            value: _isDarkMode,
            onChanged: _toggleTheme,
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isDarkMode ? Icons.dark_mode : Icons.light_mode,
              size: 100,
              color: _isDarkMode ? Colors.amber : Colors.orange,
            ),
            const SizedBox(height: 30),
            Text(
              _isDarkMode ? 'Dark Mode' : 'Light Mode',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Theme Preference:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      title: Text(_isDarkMode ? 'Dark Mode ON' : 'Light Mode ON'),
                      value: _isDarkMode,
                      onChanged: _toggleTheme,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'This preference is saved and will be restored when you reopen the app.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PART B & C: TASKS 4-8 - SQLite Database & CRUD Operations
// ============================================================================

class DatabaseHelper {
  static Database? _database;
  static const String _dbName = 'notes.db';
  static const String _tableName = 'notes';

  // Task 4: Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Task 4: Initialize database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path_provider = path.join(dbPath, _dbName);

    return await openDatabase(
      path_provider,
      version: 1,
      onCreate: (db, version) async {
        // Task 4: Create notes table (id INTEGER PRIMARY KEY, title TEXT, content TEXT)
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Task 5: Insert a note
  Future<int> insertNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.insert(_tableName, note);
  }

  // Task 5: Read all notes
  Future<List<Map<String, dynamic>>> getAllNotes() async {
    final db = await database;
    return await db.query(_tableName, orderBy: 'id DESC');
  }

  // Task 6: Update a note
  Future<int> updateNote(int id, Map<String, dynamic> note) async {
    final db = await database;
    return await db.update(
      _tableName,
      note,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Task 6: Delete a note
  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get a single note by ID
  Future<Map<String, dynamic>?> getNote(int id) async {
    final db = await database;
    final results = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }
}

class NoteAppScreen extends StatefulWidget {
  const NoteAppScreen({super.key});

  @override
  State<NoteAppScreen> createState() => _NoteAppScreenState();
}

class _NoteAppScreenState extends State<NoteAppScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  // Task 5: View all notes from SQLite
  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
    });

    final notes = await _dbHelper.getAllNotes();
    setState(() {
      _notes = notes;
      _isLoading = false;
    });
  }

  // Task 5: Add a dummy record
  Future<void> _addDummyNote() async {
    final note = {
      'title': 'Dummy Note ${DateTime.now().millisecond}',
      'content': 'This is a dummy note created at ${DateTime.now()}',
    };
    await _dbHelper.insertNote(note);
    _loadNotes();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note added successfully')),
      );
    }
  }

  // Task 6: Delete note with confirmation dialog
  Future<void> _deleteNote(int id, String title) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: Text('Are you sure you want to delete "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _dbHelper.deleteNote(id);
      _loadNotes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Note deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Full CRUD Note App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotes,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.note_add, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No notes yet',
                        style: TextStyle(color: Colors.grey[600], fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap the + button to add a note',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _notes.length,
                  itemBuilder: (context, index) {
                    final note = _notes[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        title: Text(
                          note['title'] ?? 'No Title',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          note['content'] ?? 'No Content',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                // Task 8: Navigate to detail screen
                                Navigator.pushNamed(
                                  context,
                                  '/detail',
                                  arguments: note,
                                ).then((_) => _loadNotes());
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              color: Colors.red,
                              onPressed: () => _deleteNote(
                                note['id'],
                                note['title'] ?? 'Note',
                              ),
                            ),
                          ],
                        ),
                        // Task 8: Navigate to detail screen on tap
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/detail',
                            arguments: note,
                          ).then((_) => _loadNotes());
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            onPressed: _addDummyNote,
            heroTag: 'dummy',
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Add Dummy'),
            tooltip: 'Add Dummy Note (Task 5)',
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            onPressed: () {
              // Task 8: Navigate to detail screen for new note
              Navigator.pushNamed(
                context,
                '/detail',
                arguments: null,
              ).then((_) => _loadNotes());
            },
            heroTag: 'add',
            child: const Icon(Icons.add),
            tooltip: 'Add New Note',
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PART C: TASK 8 - Detail Screen with Data Passing
// ============================================================================

class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({super.key});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  int? _noteId;
  bool _isNewNote = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Task 8: Get note details passed as arguments
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is Map<String, dynamic>) {
      _noteId = args['id'];
      _titleController.text = args['title'] ?? '';
      _contentController.text = args['content'] ?? '';
      _isNewNote = false;
    }
  }

  Future<void> _saveNote() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    final note = {
      'title': _titleController.text.trim(),
      'content': _contentController.text.trim(),
    };

    if (_isNewNote) {
      await _dbHelper.insertNote(note);
    } else {
      await _dbHelper.updateNote(_noteId!, note);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isNewNote ? 'Note created' : 'Note updated'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNewNote ? 'New Note' : 'Edit Note'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveNote,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveNote,
                icon: const Icon(Icons.save),
                label: Text(_isNewNote ? 'Create Note' : 'Update Note'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PART D: TASK 9 - File Storage Demo
// ============================================================================

class FileStorageScreen extends StatefulWidget {
  const FileStorageScreen({super.key});

  @override
  State<FileStorageScreen> createState() => _FileStorageScreenState();
}

class _FileStorageScreenState extends State<FileStorageScreen> {
  final TextEditingController _controller = TextEditingController();
  String _fileContent = '';
  File? _file;

  @override
  void initState() {
    super.initState();
    _initFile();
  }

  // Task 9: Initialize file path using path_provider
  Future<void> _initFile() async {
    final directory = await getApplicationDocumentsDirectory();
    _file = File(path.join(directory.path, 'user_data.txt'));
    _readFile();
  }

  // Task 9: Write to file
  Future<void> _writeFile() async {
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some text')),
      );
      return;
    }

    if (_file != null) {
      await _file!.writeAsString(_controller.text);
      _readFile();
      _controller.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File written successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  // Task 9: Read from file
  Future<void> _readFile() async {
    if (_file != null && await _file!.exists()) {
      final content = await _file!.readAsString();
      setState(() {
        _fileContent = content;
      });
    } else {
      setState(() {
        _fileContent = 'File does not exist yet. Write something first!';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 9: File Storage Demo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _readFile,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Write to user_data.txt:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Enter text',
                hintText: 'Type something here...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _writeFile,
              icon: const Icon(Icons.save),
              label: const Text('Write to File'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  'File Content (user_data.txt):',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _readFile,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Read'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Card(
                color: Colors.grey[100],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Text(
                      _fileContent,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),
            ),
            if (_file != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'File path: ${_file!.path}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PART D: TASK 10 - Hybrid Storage App
// ============================================================================

class HybridStorageApp extends StatefulWidget {
  const HybridStorageApp({super.key});

  @override
  State<HybridStorageApp> createState() => _HybridStorageAppState();
}

class _HybridStorageAppState extends State<HybridStorageApp> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _taskController = TextEditingController();
  List<Map<String, dynamic>> _tasks = [];
  double _fontSize = 16.0;
  bool _darkMode = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadTasks();
  }

  // Task 10: Load settings from SharedPreferences (font size, theme)
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _fontSize = prefs.getDouble('fontSize') ?? 16.0;
      _darkMode = prefs.getBool('theme') ?? false;
    });
  }

  // Task 10: Save settings to SharedPreferences
  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', _fontSize);
    await prefs.setBool('theme', _darkMode);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved')),
    );
  }

  // Task 10: Load tasks from SQLite (structured data)
  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
    });
    final tasks = await _dbHelper.getAllNotes();
    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  // Task 10: Add task to SQLite
  Future<void> _addTask() async {
    if (_taskController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task')),
      );
      return;
    }

    final task = {
      'title': _taskController.text.trim(),
      'content': 'Task created at ${DateTime.now()}',
    };
    await _dbHelper.insertNote(task);
    _taskController.clear();
    _loadTasks();
  }

  // Task 10: Delete task from SQLite
  Future<void> _deleteTask(int id) async {
    await _dbHelper.deleteNote(id);
    _loadTasks();
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 10: Hybrid Storage App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => _SettingsDialog(
                  fontSize: _fontSize,
                  darkMode: _darkMode,
                  onSave: (fontSize, darkMode) {
                    setState(() {
                      _fontSize = fontSize;
                      _darkMode = darkMode;
                    });
                    _saveSettings();
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Add task section
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.blue[50],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: const InputDecoration(
                      labelText: 'Add a task',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
          // Tasks list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                    ? const Center(child: Text('No tasks yet'))
                    : ListView.builder(
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ListTile(
                              title: Text(
                                task['title'] ?? 'No Title',
                                style: TextStyle(fontSize: _fontSize),
                              ),
                              subtitle: Text(
                                task['content'] ?? 'No Content',
                                style: TextStyle(
                                  fontSize: _fontSize * 0.8,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                color: Colors.red,
                                onPressed: () => _deleteTask(task['id']),
                              ),
                            ),
                          );
                        },
                      ),
          ),
          // Info banner
          Container(
            padding: const EdgeInsets.all(12.0),
            color: Colors.green[50],
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.green),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Settings (font size, theme) saved in SharedPreferences. Tasks saved in SQLite.',
                    style: TextStyle(fontSize: _fontSize * 0.85),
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

class _SettingsDialog extends StatefulWidget {
  final double fontSize;
  final bool darkMode;
  final Function(double, bool) onSave;

  const _SettingsDialog({
    required this.fontSize,
    required this.darkMode,
    required this.onSave,
  });

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  late double _fontSize;
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    _fontSize = widget.fontSize;
    _darkMode = widget.darkMode;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Settings'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Font Size: ${_fontSize.toStringAsFixed(0)}'),
          Slider(
            value: _fontSize,
            min: 12,
            max: 24,
            divisions: 12,
            label: _fontSize.toStringAsFixed(0),
            onChanged: (value) => setState(() => _fontSize = value),
          ),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: _darkMode,
            onChanged: (value) => setState(() => _darkMode = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            widget.onSave(_fontSize, _darkMode);
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

