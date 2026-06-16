import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/participant.dart';
import '../models/reclamation.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _getCollection(String categoryId) =>
      _firestore.collection('participants_$categoryId');

  // ─── CREATE ──────────────────────────────────────────────

  Future<void> addParticipant(Participant participant) async {
    try {
      await _getCollection(participant.category)
          .doc(participant.id)
          .set(participant.toMap());
    } catch (e) {
      //print('addParticipant error: $e');
    }
  }

  // ─── READ ────────────────────────────────────────────────

  Future<List<Participant>> getParticipants(String categoryId) async {
    try {
      final snapshot = await _getCollection(categoryId).get();
      return snapshot.docs
          .map((doc) => Participant.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      //print('getParticipants error: $e');
      return [];
    }
  }

  Future<int> getCount(String categoryId) async {
    try {
      final snapshot = await _getCollection(categoryId).get();
      return snapshot.docs.length;
    } catch (e) {
      //print('getCount error: $e');
      return 0;
    }
  }

  Future<Participant?> getParticipant(String participantId, String categoryId) async {
    try {
      final doc = await _getCollection(categoryId).doc(participantId).get();
      if (doc.exists) {
        return Participant.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      //print('getParticipant error: $e');
      return null;
    }
  }

  // ─── UPDATE ──────────────────────────────────────────────

  Future<void> updateParticipant(Participant participant) async {
    try {
      await _getCollection(participant.category)
          .doc(participant.id)
          .update(participant.toMap());
    } catch (e) {
      //print('updateParticipant error: $e');
    }
  }

  // ─── DELETE ──────────────────────────────────────────────

  Future<void> deleteParticipant(String participantId, String categoryId) async {
    try {
      await _getCollection(categoryId).doc(participantId).delete();
    } catch (e) {
      //print('deleteParticipant error: $e');
    }
  }

  // ─── STATISTICS ──────────────────────────────────────────

  Future<Map<String, Map<String, int>>> getAllStatistics() async {
    final categories = ['line_follower', 'autonomous', 'all_terrain', 'junior'];
    final stats = <String, Map<String, int>>{};
    for (final category in categories) {
      try {
        final participants = await getParticipants(category);
        stats[category] = {
          'total': participants.length,
          'lunch': participants.where((p) => p.hasEatenLunch).length,
          'homologated': participants.where((p) => p.isHomologated).length,
        };
      } catch (e) {
        stats[category] = {'total': 0, 'lunch': 0, 'homologated': 0};
      }
    }
    return stats;
  }

  Future<int> getTotalCount() async {
    final categories = ['line_follower', 'autonomous', 'all_terrain', 'junior'];
    int total = 0;
    for (final category in categories) {
      total += await getCount(category);
    }
    return total;
  }

  // ─── SEARCH ──────────────────────────────────────────────

  Future<List<Participant>> searchParticipants(String query) async {
    final categories = ['line_follower', 'autonomous', 'all_terrain', 'junior'];
    final all = <Participant>[];
    for (final category in categories) {
      all.addAll(await getParticipants(category));
    }
    final q = query.toLowerCase();
    return all.where((p) =>
      p.robotName.toLowerCase().contains(q) ||
      p.teamLeaderName.toLowerCase().contains(q) ||
      p.university.toLowerCase().contains(q) ||
      p.email.toLowerCase().contains(q)
    ).toList();
  }

  // ─── STREAM ──────────────────────────────────────────────

  Stream<List<Participant>> streamParticipants(String categoryId) {
    return _getCollection(categoryId).snapshots().map((snapshot) =>
      snapshot.docs
          .map((doc) => Participant.fromMap(doc.data() as Map<String, dynamic>))
          .toList(),
    );
  }

  // ─── CLASSROOMS ──────────────────────────────────────────

  DocumentReference _classroomDoc(int number) =>
      _firestore.collection('classrooms').doc('classroom_$number');

  Future<List<String>> getClassroomParticipantIds(int classroomNumber) async {
    try {
      final doc = await _classroomDoc(classroomNumber).get();
      if (!doc.exists) return [];
      final data = doc.data() as Map<String, dynamic>;
      return List<String>.from(data['participantIds'] ?? []);
    } catch (e) {
      //print('getClassroomParticipantIds error: $e');
      return [];
    }
  }

  Future<String> getClassroomName(int classroomNumber) async {
    try {
      final doc = await _classroomDoc(classroomNumber).get();
      if (!doc.exists) return '';
      final data = doc.data() as Map<String, dynamic>;
      return data['name'] as String? ?? '';
    } catch (e) {
      //print('getClassroomName error: $e');
      return '';
    }
  }

  Future<void> setClassroomName(int classroomNumber, String name) async {
    try {
      await _classroomDoc(classroomNumber).set(
        {'name': name},
        SetOptions(merge: true),
      );
    } catch (e) {
      //print('setClassroomName error: $e');
    }
  }

  Future<void> addParticipantToClassroom(int classroomNumber, String participantId) async {
    try {
      await _classroomDoc(classroomNumber).set(
        {'participantIds': FieldValue.arrayUnion([participantId])},
        SetOptions(merge: true),
      );
    } catch (e) {
      //print('addParticipantToClassroom error: $e');
    }
  }

  Future<void> removeParticipantFromClassroom(int classroomNumber, String participantId) async {
    try {
      await _classroomDoc(classroomNumber).update({
        'participantIds': FieldValue.arrayRemove([participantId])
      });
    } catch (e) {
      //print('removeParticipantFromClassroom error: $e');
    }
  }

  // ─── RECLAMATIONS ────────────────────────────────────────

  CollectionReference get _reclamationsCollection =>
      _firestore.collection('reclamations');

  Future<void> addReclamation(Reclamation reclamation) async {
    try {
      await _reclamationsCollection.doc(reclamation.id).set(reclamation.toMap());
    } catch (e) {
      //print('addReclamation error: $e');
    }
  }

  Future<List<Reclamation>> getReclamations() async {
    try {
      final snapshot = await _reclamationsCollection
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => Reclamation.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      //print('getReclamations error: $e');
      return [];
    }
  }

  Future<void> markReclamationResolved(String reclamationId) async {
    try {
      await _reclamationsCollection.doc(reclamationId).update({'isResolved': true});
    } catch (e) {
      //print('markReclamationResolved error: $e');
    }
  }
}
