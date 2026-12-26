import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, s) => s.data == null
            ? const Login()
            : Plan(s.data!.uid, key: ValueKey(s.data!.uid)),
      ),
    ),
  );
}

final auth = FirebaseAuth.instance;

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _Login();
}

class _Login extends State<Login> {
  String email = '', password = '', error = '';
  Future<void> submit(bool signup) async {
    try {
      if (signup) {
        await auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = e.code);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Study planner')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        TextField(
          onChanged: (s) => email = s,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        TextField(
          onChanged: (s) => password = s,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
        Text(error),
        FilledButton(
          onPressed: () => submit(false),
          child: const Text('Sign in'),
        ),
        TextButton(
          onPressed: () => submit(true),
          child: const Text('Create account'),
        ),
      ],
    ),
  );
}

class Plan extends StatefulWidget {
  final String uid;
  const Plan(this.uid, {super.key});
  @override
  State<Plan> createState() => _Plan();
}

class _Plan extends State<Plan> {
  int page = 0;
  late final tasks = FirebaseFirestore.instance
      .collection('students')
      .doc(widget.uid)
      .collection('tasks');
  Future<void> add() async {
    String title = '';
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('New study task'),
        content: TextField(autofocus: true, onChanged: (s) => title = s),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, title.trim()),
            child: const Text('Choose date'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty || !mounted) return;
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );
    if (date != null)
      await tasks.add({
        'title': name,
        'due': Timestamp.fromDate(date),
        'done': false,
      });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Study planner'),
      actions: [
        IconButton(onPressed: auth.signOut, icon: const Icon(Icons.logout)),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: add,
      child: const Icon(Icons.add),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: page,
      onDestinationSelected: (n) => setState(() => page = n),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.calendar_month),
          label: 'Schedule',
        ),
        NavigationDestination(icon: Icon(Icons.insights), label: 'Progress'),
      ],
    ),
    body: StreamBuilder(
      stream: tasks.orderBy('due').snapshots(),
      builder: (context, s) {
        if (s.hasError)
          return const Center(
            child: Text('Cannot read tasks. Check Firestore access.'),
          );
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final rows = s.data!.docs,
            done = rows.where((r) => r['done'] == true).length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
          children: [
            if (page == 1) ...[
              Text(
                '$done of ${rows.length} completed',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              LinearProgressIndicator(value: progress(done, rows.length)),
            ] else if (rows.isEmpty)
              const Text('Tap + to schedule your first task.')
            else
              for (final r in rows)
                CheckboxListTile(
                  value: r['done'],
                  title: Text(r['title']),
                  subtitle: Text(
                    MaterialLocalizations.of(
                      context,
                    ).formatMediumDate((r['due'] as Timestamp).toDate()),
                  ),
                  onChanged: (v) => r.reference.update({'done': v}),
                  secondary: IconButton(
                    onPressed: () => r.reference.delete(),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
          ],
        );
      },
    ),
  );
}

double progress(int done, int total) => total == 0 ? 0 : done / total;
