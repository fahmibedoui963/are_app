class Participant {
  final String id;
  final String robotName;
  final String university;
  final String teamLeaderName;
  final String member2Name;
  final String member3Name;
  final String email;
  final String phoneNumber;
  final String category;
  final DateTime createdAt;
  final bool hasEatenLunch;
  final bool isHomologated;

  const Participant({
    required this.id,
    required this.robotName,
    required this.university,
    required this.teamLeaderName,
    required this.member2Name,
    required this.member3Name,
    required this.email,
    required this.phoneNumber,
    required this.category,
    required this.createdAt,
    this.hasEatenLunch = false,
    this.isHomologated = false,
  });

  // Convert Participant to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'robotName': robotName,
      'university': university,
      'teamLeaderName': teamLeaderName,
      'member2Name': member2Name,
      'member3Name': member3Name,
      'email': email,
      'phoneNumber': phoneNumber,
      'category': category,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'hasEatenLunch': hasEatenLunch,
      'isHomologated': isHomologated,
    };
  }

  // Create Participant from Firestore Map
  factory Participant.fromMap(Map<String, dynamic> map) {
    return Participant(
      id: map['id'] ?? '',
      robotName: map['robotName'] ?? '',
      university: map['university'] ?? '',
      teamLeaderName: map['teamLeaderName'] ?? '',
      member2Name: map['member2Name'] ?? '',
      member3Name: map['member3Name'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      category: map['category'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      hasEatenLunch: map['hasEatenLunch'] ?? false,
      isHomologated: map['isHomologated'] ?? false,
    );
  }

  // CopyWith method for updating fields
  Participant copyWith({
    String? id,
    String? robotName,
    String? university,
    String? teamLeaderName,
    String? member2Name,
    String? member3Name,
    String? email,
    String? phoneNumber,
    String? category,
    DateTime? createdAt,
    bool? hasEatenLunch,
    bool? isHomologated,
  }) {
    return Participant(
      id: id ?? this.id,
      robotName: robotName ?? this.robotName,
      university: university ?? this.university,
      teamLeaderName: teamLeaderName ?? this.teamLeaderName,
      member2Name: member2Name ?? this.member2Name,
      member3Name: member3Name ?? this.member3Name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      hasEatenLunch: hasEatenLunch ?? this.hasEatenLunch,
      isHomologated: isHomologated ?? this.isHomologated,
    );
  }
}
