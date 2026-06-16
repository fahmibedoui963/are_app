# 🚀 Quick Reference - Database Operations

## 📋 Import Statements

```dart
// In any screen that needs database access:
import '../services/database_service.dart';
import '../models/participant.dart';

// In any screen that needs auth:
import '../services/auth_service.dart';
```

---

## 🔐 Authentication Examples

### Check if user is admin:
```dart
bool isAdmin = AuthService().isAdmin;
```

### Login as admin:
```dart
try {
  final user = await AuthService().login('admin@are.tn', 'ARE2025');
  if (user != null) {
    // Login successful
    print('Welcome ${user.email}');
  }
} catch (e) {
  print('Login failed: $e');
}
```

### Login as guest:
```dart
await AuthService().loginAsGuest();
```

### Logout:
```dart
await AuthService().logout();
```

---

## 💾 Database Operations

### Create instance:
```dart
final _db = DatabaseService();
```

### 1️⃣ ADD a new participant:
```dart
final participant = Participant(
  id: Uuid().v4(),  // Generate unique ID
  robotName: 'SpeedBot X1',
  university: 'ENSI',
  teamLeaderName: 'Ahmed Ben Ali',
  member2Name: 'Sara Trabelsi',
  member3Name: 'Mohamed Gharbi',
  email: 'ahmed@example.com',
  phoneNumber: '+216 XX XXX XXX',
  category: 'line_follower',
  createdAt: DateTime.now(),
  hasEatenLunch: false,
  isHomologated: false,
);

await _db.addParticipant(participant);
```

### 2️⃣ GET all participants in a category:
```dart
List<Participant> teams = await _db.getParticipants('line_follower');
print('Found ${teams.length} teams');
```

### 3️⃣ GET count of participants:
```dart
int count = await _db.getCount('line_follower');
print('Total teams: $count');
```

### 4️⃣ UPDATE a participant:
```dart
final updated = participant.copyWith(
  hasEatenLunch: true,
  isHomologated: true,
);
await _db.updateParticipant(updated);
```

### 5️⃣ DELETE a participant:
```dart
await _db.deleteParticipant(participant.id, participant.category);
```

### 6️⃣ SEARCH participants:
```dart
List<Participant> results = await _db.searchParticipants('ENSI');
```

### 7️⃣ GET statistics:
```dart
Map<String, Map<String, int>> stats = await _db.getAllStatistics();
// Example output:
// {
//   'line_follower': {'total': 10, 'lunch': 7, 'homologated': 8},
//   'autonomous': {'total': 5, 'lunch': 3, 'homologated': 4},
//   ...
// }
```

### 8️⃣ STREAM (real-time updates):
```dart
StreamBuilder<List<Participant>>(
  stream: _db.streamParticipants('line_follower'),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final teams = snapshot.data!;
      return ListView.builder(
        itemCount: teams.length,
        itemBuilder: (context, index) {
          return ListTile(title: Text(teams[index].robotName));
        },
      );
    }
    return CircularProgressIndicator();
  },
)
```

---

## 🏷️ Category IDs

```dart
'line_follower'   // Line Follower category
'autonomous'      // Autonomous category
'all_terrain'     // All Terrain category
'junior'          // Junior category
```

---

## 🔧 Common Patterns

### Pattern 1: Load data on screen init
```dart
class MyScreen extends StatefulWidget {
  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  final _db = DatabaseService();
  List<Participant> _teams = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTeams();
  }

  Future<void> _loadTeams() async {
    setState(() => _loading = true);
    final teams = await _db.getParticipants('line_follower');
    setState(() {
      _teams = teams;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return CircularProgressIndicator();
    return ListView.builder(
      itemCount: _teams.length,
      itemBuilder: (context, index) {
        return ListTile(title: Text(_teams[index].robotName));
      },
    );
  }
}
```

### Pattern 2: Toggle a boolean field
```dart
Future<void> _toggleLunch(Participant participant) async {
  final updated = participant.copyWith(
    hasEatenLunch: !participant.hasEatenLunch
  );
  await _db.updateParticipant(updated);
  _loadTeams(); // Reload to show changes
}
```

### Pattern 3: Form submission
```dart
Future<void> _submitForm() async {
  if (!_formKey.currentState!.validate()) return;
  
  setState(() => _saving = true);
  
  final participant = Participant(
    id: Uuid().v4(),
    robotName: _robotNameController.text.trim(),
    university: _universityController.text.trim(),
    // ... other fields
    category: widget.categoryId,
    createdAt: DateTime.now(),
  );
  
  try {
    await _db.addParticipant(participant);
    if (mounted) Navigator.pop(context);
  } catch (e) {
    _showError('Failed to save: $e');
  } finally {
    setState(() => _saving = false);
  }
}
```

---

## ⚠️ Error Handling

### Always wrap database calls in try-catch:
```dart
try {
  await _db.addParticipant(participant);
  // Success
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Team added successfully!')),
  );
} catch (e) {
  // Error
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Error: $e')),
  );
}
```

---

## 🎯 Complete Example: Add Team Screen

```dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/participant.dart';
import '../services/database_service.dart';

class AddTeamScreen extends StatefulWidget {
  final String categoryId;
  const AddTeamScreen({required this.categoryId});

  @override
  State<AddTeamScreen> createState() => _AddTeamScreenState();
}

class _AddTeamScreenState extends State<AddTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseService();
  final _robotNameController = TextEditingController();
  final _universityController = TextEditingController();
  bool _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _saving = true);
    
    final participant = Participant(
      id: Uuid().v4(),
      robotName: _robotNameController.text.trim(),
      university: _universityController.text.trim(),
      teamLeaderName: 'Leader Name',
      member2Name: 'Member 2',
      member3Name: '',
      email: 'email@example.com',
      phoneNumber: '+216XXXXXXXX',
      category: widget.categoryId,
      createdAt: DateTime.now(),
    );

    try {
      await _db.addParticipant(participant);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Team')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _robotNameController,
              decoration: InputDecoration(labelText: 'Robot Name'),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            TextFormField(
              controller: _universityController,
              decoration: InputDecoration(labelText: 'University'),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving 
                ? CircularProgressIndicator() 
                : Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 📚 Need Help?

- Check `DATABASE_SETUP_GUIDE.md` for full setup instructions
- Check Firebase Console to see your data
- Check Flutter console for error messages
