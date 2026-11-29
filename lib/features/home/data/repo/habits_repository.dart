import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:habitly/core/utils/date_helpers.dart';
import 'package:habitly/features/home/data/model/habits.dart';

/// The only file that talks to Firestore for habits.
class HabitsRepository {
  HabitsRepository(this.uid, {FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final String uid;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _habits =>
      _db.collection('users').doc(uid).collection('habits');

  /// Emits the full list every time anything changes, including changes
  /// made on another phone.
  Stream<List<Habit>> watchHabits() {
    return _habits
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snap) => [
            for (final doc in snap.docs) Habit.fromMap(doc.id, doc.data()),
          ],
        );
  }

  Future<void> add(Habit habit) => _habits.doc(habit.id).set({
    ...habit.toMap(),
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> update(Habit habit) =>
      _habits.doc(habit.id).update(habit.toMap());

  Future<void> delete(String id) => _habits.doc(id).delete();

  /// Adds or removes a single date without rewriting the whole list.
  Future<void> setDone(String id, DateTime day, {required bool done}) {
    final key = dateKey(day);
    return _habits.doc(id).update({
      'completedDates': done
          ? FieldValue.arrayUnion([key])
          : FieldValue.arrayRemove([key]),
    });
  }

  /// Deletes every habit of this user (in batches, as Firestore requires).
  Future<void> deleteAll() async {
    final docs = (await _habits.get()).docs;
    for (var i = 0; i < docs.length; i += 400) {
      final batch = _db.batch();
      for (final d in docs.skip(i).take(400)) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }
}
