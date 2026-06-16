class ClassroomInfo {
  final int number;
  final String category;
  final String location;
  final int capacity;
  final String notes;

  const ClassroomInfo({
    required this.number,
    required this.category,
    required this.location,
    required this.capacity,
    required this.notes,
  });
}

final List<ClassroomInfo> classroomsData = [
  // Line Follower — Classrooms 1 to 4
  ClassroomInfo(
    number: 1,
    category: 'line_follower',
    location: 'Building A, Ground Floor',
    capacity: 6,
    notes: 'Teams 1 to 6. Power outlets available on each desk.',
  ),
  ClassroomInfo(
    number: 2,
    category: 'line_follower',
    location: 'Building A, Ground Floor',
    capacity: 6,
    notes: 'Teams 7 to 12. Power outlets available on each desk.',
  ),
  ClassroomInfo(
    number: 3,
    category: 'line_follower',
    location: 'Building A, 1st Floor',
    capacity: 6,
    notes: 'Teams 13 to 18. Large tables for robot assembly.',
  ),
  ClassroomInfo(
    number: 4,
    category: 'line_follower',
    location: 'Building A, 1st Floor',
    capacity: 6,
    notes: 'Teams 19 to 24. Large tables for robot assembly.',
  ),

  // Autonomous — Classrooms 5 to 8
  ClassroomInfo(
    number: 5,
    category: 'autonomous',
    location: 'Building B, Ground Floor',
    capacity: 5,
    notes: 'Teams 1 to 5. Extra space for larger robots.',
  ),
  ClassroomInfo(
    number: 6,
    category: 'autonomous',
    location: 'Building B, Ground Floor',
    capacity: 5,
    notes: 'Teams 6 to 10. Extra space for larger robots.',
  ),
  ClassroomInfo(
    number: 7,
    category: 'autonomous',
    location: 'Building B, 1st Floor',
    capacity: 5,
    notes: 'Teams 11 to 15. Projector available for code display.',
  ),
  ClassroomInfo(
    number: 8,
    category: 'autonomous',
    location: 'Building B, 1st Floor',
    capacity: 5,
    notes: 'Teams 16 to 20. Projector available for code display.',
  ),

  // All Terrain — Classrooms 9 to 11
  ClassroomInfo(
    number: 9,
    category: 'all_terrain',
    location: 'Building C, Ground Floor',
    capacity: 5,
    notes: 'Teams 1 to 5. Wide corridors for large robot testing.',
  ),
  ClassroomInfo(
    number: 10,
    category: 'all_terrain',
    location: 'Building C, Ground Floor',
    capacity: 5,
    notes: 'Teams 6 to 10. Wide corridors for large robot testing.',
  ),
  ClassroomInfo(
    number: 11,
    category: 'all_terrain',
    location: 'Building C, 1st Floor',
    capacity: 5,
    notes: 'Teams 11 to 15. Access to outdoor testing area nearby.',
  ),

  // Junior — Classrooms 12 to 15
  ClassroomInfo(
    number: 12,
    category: 'junior',
    location: 'Building D, Ground Floor',
    capacity: 6,
    notes: 'Teams 1 to 6. Mentors available in this room.',
  ),
  ClassroomInfo(
    number: 13,
    category: 'junior',
    location: 'Building D, Ground Floor',
    capacity: 6,
    notes: 'Teams 7 to 12. Mentors available in this room.',
  ),
  ClassroomInfo(
    number: 14,
    category: 'junior',
    location: 'Building D, 1st Floor',
    capacity: 6,
    notes: 'Teams 13 to 18. Whiteboard available for planning.',
  ),
  ClassroomInfo(
    number: 15,
    category: 'junior',
    location: 'Building D, 1st Floor',
    capacity: 6,
    notes: 'Teams 19 to 24. Whiteboard available for planning.',
  ),
];

String classroomCategoryName(String category) {
  const names = {
    'line_follower': 'Line Follower',
    'autonomous': 'Autonomous',
    'all_terrain': 'All Terrain',
    'junior': 'Junior',
  };
  return names[category] ?? category;
}
