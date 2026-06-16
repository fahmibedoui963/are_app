import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/participant.dart';
import '../models/reclamation.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references for each category
  CollectionReference _getCollection(String categoryId) {
    return _firestore.collection('participants_$categoryId');
  }

  // ─── CREATE ──────────────────────────────────────────────

  /// Add a new participant to the database
  Future<void> addParticipant(Participant participant) async {
    try {
      await _getCollection(participant.category)
          .doc(participant.id)
          .set(participant.toMap());
    } catch (e) {
      throw Exception('Failed to add participant: $e');
    }
  }

  // ─── READ ────────────────────────────────────────────────

  /// Get all participants for a specific category
  Future<List<Participant>> getParticipants(String categoryId) async {
    try {
      final snapshot = await _getCollection(categoryId).get();
      return snapshot.docs
          .map((doc) => Participant.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get participants: $e');
    }
  }

  /// Get count of participants in a category
  Future<int> getCount(String categoryId) async {
    try {
      final snapshot = await _getCollection(categoryId).get();
      return snapshot.docs.length;
    } catch (e) {
      throw Exception('Failed to get count: $e');
    }
  }

  /// Get a single participant by ID
  Future<Participant?> getParticipant(String participantId, String categoryId) async {
    try {
      final doc = await _getCollection(categoryId).doc(participantId).get();
      if (doc.exists) {
        return Participant.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get participant: $e');
    }
  }

  // ─── UPDATE ──────────────────────────────────────────────

  /// Update an existing participant
  Future<void> updateParticipant(Participant participant) async {
    try {
      await _getCollection(participant.category)
          .doc(participant.id)
          .update(participant.toMap());
    } catch (e) {
      throw Exception('Failed to update participant: $e');
    }
  }

  // ─── DELETE ──────────────────────────────────────────────

  /// Delete a participant
  Future<void> deleteParticipant(String participantId, String categoryId) async {
    try {
      await _getCollection(categoryId).doc(participantId).delete();
    } catch (e) {
      throw Exception('Failed to delete participant: $e');
    }
  }

  // ─── STATISTICS ──────────────────────────────────────────

  /// Get statistics for all categories
  Future<Map<String, Map<String, int>>> getAllStatistics() async {
    final categories = ['line_follower', 'autonomous', 'all_terrain', 'junior'];
    final stats = <String, Map<String, int>>{};

    for (final category in categories) {
      try {
        final participants = await getParticipants(category);
        
        final lunchCount = participants.where((p) => p.hasEatenLunch).length;
        final homologatedCount = participants.where((p) => p.isHomologated).length;
        
        stats[category] = {
          'total': participants.length,
          'lunch': lunchCount,
          'homologated': homologatedCount,
        };
      } catch (e) {
        stats[category] = {'total': 0, 'lunch': 0, 'homologated': 0};
      }
    }

    return stats;
  }

  /// Get total count of all participants across all categories
  Future<int> getTotalCount() async {
    final categories = ['line_follower', 'autonomous', 'all_terrain', 'junior'];
    int total = 0;
    
    for (final category in categories) {
      total += await getCount(category);
    }
    
    return total;
  }

  // ─── SEARCH ──────────────────────────────────────────────

  /// Search participants across all categories
  Future<List<Participant>> searchParticipants(String query) async {
    final categories = ['line_follower', 'autonomous', 'all_terrain', 'junior'];
    final allParticipants = <Participant>[];

    for (final category in categories) {
      final participants = await getParticipants(category);
      allParticipants.addAll(participants);
    }

    final lowerQuery = query.toLowerCase();
    return allParticipants.where((p) =>
      p.robotName.toLowerCase().contains(lowerQuery) ||
      p.teamLeaderName.toLowerCase().contains(lowerQuery) ||
      p.university.toLowerCase().contains(lowerQuery) ||
      p.email.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  // ─── STREAM (Real-time updates) ──────────────────────────

  /// Get real-time stream of participants for a category
  Stream<List<Participant>> streamParticipants(String categoryId) {
    return _getCollection(categoryId).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Participant.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // ─── CLASSROOMS ──────────────────────────────────────────

  DocumentReference _classroomDoc(int number) =>
      _firestore.collection('classrooms').doc('classroom_$number');

  /// Get the list of participant IDs assigned to a classroom
  Future<List<String>> getClassroomParticipantIds(int classroomNumber) async {
    try {
      final doc = await _classroomDoc(classroomNumber).get();
      if (!doc.exists) return [];
      final data = doc.data() as Map<String, dynamic>;
      return List<String>.from(data['participantIds'] ?? []);
    } catch (e) {
      return [];
    }
  }

  /// Get the custom name of a classroom
  Future<String> getClassroomName(int classroomNumber) async {
    try {
      final doc = await _classroomDoc(classroomNumber).get();
      if (!doc.exists) return '';
      final data = doc.data() as Map<String, dynamic>;
      return data['name'] as String? ?? '';
    } catch (e) {
      return '';
    }
  }

  /// Set a custom name for a classroom
  Future<void> setClassroomName(int classroomNumber, String name) async {
    try {
      await _classroomDoc(classroomNumber).set(
        {'name': name},
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Failed to set classroom name: $e');
    }
  }

  /// Add a participant ID to a classroom
  Future<void> addParticipantToClassroom(
      int classroomNumber, String participantId) async {
    try {
      await _classroomDoc(classroomNumber).set(
        {
          'participantIds': FieldValue.arrayUnion([participantId])
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Failed to add participant to classroom: $e');
    }
  }

  /// Remove a participant ID from a classroom
  Future<void> removeParticipantFromClassroom(
      int classroomNumber, String participantId) async {
    try {
      await _classroomDoc(classroomNumber).update({
        'participantIds': FieldValue.arrayRemove([participantId])
      });
    } catch (e) {
      throw Exception('Failed to remove participant from classroom: $e');
    }
  }

  // ─── RECLAMATIONS ─────────────────────────────────────────

  CollectionReference get _reclamationsCollection =>
      _firestore.collection('reclamations');

  /// Add a new reclamation
  Future<void> addReclamation(Reclamation reclamation) async {
    try {
      await _reclamationsCollection
          .doc(reclamation.id)
          .set(reclamation.toMap());
    } catch (e) {
      throw Exception('Failed to add reclamation: $e');
    }
  }

  /// Get all reclamations ordered by creation date
  Future<List<Reclamation>> getReclamations() async {
    try {
      final snapshot = await _reclamationsCollection
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) =>
              Reclamation.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get reclamations: $e');
    }
  }

  /// Mark a reclamation as resolved
  Future<void> markReclamationResolved(String reclamationId) async {
    try {
      await _reclamationsCollection
          .doc(reclamationId)
          .update({'isResolved': true});
    } catch (e) {
      throw Exception('Failed to mark reclamation as resolved: $e');
    }
  }

}
