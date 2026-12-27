part of 'main.dart';

bool validTitle(String s) => s.trim().isNotEmpty && s.length <= 160;

class TaskRepository {
  final CollectionReference<Map<String, dynamic>> collection;
  TaskRepository(String uid)
    : collection = FirebaseFirestore.instance
          .collection('students')
          .doc(uid)
          .collection('tasks');
  Stream<QuerySnapshot<Map<String, dynamic>>> watch() =>
      collection.orderBy('due').snapshots();
  Future<void> add(String title, DateTime due) async {
    if (!validTitle(title)) throw ArgumentError('Invalid task title');
    await collection.add({
      'title': title.trim(),
      'due': Timestamp.fromDate(due),
      'done': false,
    });
  }

  Future<void> check(String id, bool value) =>
      collection.doc(id).update({'done': value});
  Future<void> remove(String id) => collection.doc(id).delete();
}
