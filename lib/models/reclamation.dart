class Reclamation {
  final String id;
  final String robotName;
  final String university;
  final String participantName;
  final String message;
  final bool isResolved;
  final DateTime createdAt;

  const Reclamation({
    required this.id,
    required this.robotName,
    required this.university,
    required this.participantName,
    required this.message,
    required this.isResolved,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'robotName': robotName,
        'university': university,
        'participantName': participantName,
        'message': message,
        'isResolved': isResolved,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Reclamation.fromMap(Map<String, dynamic> map) => Reclamation(
        id: map['id'],
        robotName: map['robotName'],
        university: map['university'],
        participantName: map['participantName'],
        message: map['message'],
        isResolved: map['isResolved'] ?? false,
        createdAt: DateTime.parse(map['createdAt']),
      );

  Reclamation copyWith({bool? isResolved}) => Reclamation(
        id: id,
        robotName: robotName,
        university: university,
        participantName: participantName,
        message: message,
        isResolved: isResolved ?? this.isResolved,
        createdAt: createdAt,
      );
}
