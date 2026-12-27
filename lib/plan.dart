part of 'main.dart';

class Plan extends StatefulWidget {
  final String uid;
  const Plan(this.uid, {super.key});
  @override
  State<Plan> createState() => _Plan();
}

class _Plan extends State<Plan> {
  late final tasks = TaskRepository(widget.uid);
  late final updates = tasks.watch();
  Future<void> perform(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save changes. Check your connection and permissions.',
            ),
          ),
        );
    }
  }

  Future<void> add() async {
    String title = '';
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('New study task'),
        content: TextField(
          maxLength: 160,
          autofocus: true,
          onChanged: (s) => title = s,
        ),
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

    if (date != null && mounted) await perform(() => tasks.add(name, date));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xfff6f5fb),
    body: SafeArea(
      child: StreamBuilder(
        stream: updates,
        builder: (context, s) {
          if (s.hasError)
            return const Center(
              child: Text('Cannot read tasks. Check Firestore access.'),
            );
          if (!s.hasData)
            return const Center(child: CircularProgressIndicator());
          final rows = s.data!.docs;
          if (rows.any(
            (row) =>
                row.data()['title'] is! String ||
                row.data()['due'] is! Timestamp ||
                row.data()['done'] is! bool,
          ))
            return const Center(
              child: Text('Invalid task data. Check your saved schedule.'),
            );
          return ScheduleBoard(
            titles: [for (final r in rows) r['title'] as String],
            dates: [for (final r in rows) (r['due'] as Timestamp).toDate()],
            checked: [for (final r in rows) r['done'] == true],
            onCheck: (i, v) => perform(() => tasks.check(rows[i].id, v)),
            onDelete: (i) => perform(() => tasks.remove(rows[i].id)),
            onAdd: add,
            onExit: () => perform(auth.signOut),
          );
        },
      ),
    ),
  );
}
