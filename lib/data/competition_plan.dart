class PlanEntry {
  final String time;
  final String event;
  final String details;
  final String type; // 'competition' | 'ceremony' | 'meal' | 'admin'

  const PlanEntry({
    required this.time,
    required this.event,
    required this.details,
    required this.type,
  });
}

final List<PlanEntry> competitionPlan = [
  PlanEntry(
    time: '07:30',
    event: 'Setup & Preparation',
    details: 'Organizers and judges set up all competition arenas and equipment.',
    type: 'admin',
  ),
  PlanEntry(
    time: '08:00',
    event: 'Check-in Opens',
    details:
        'All teams register at the entrance desk, receive official badges, and get their classroom assignment card. Teams must be present before 09:00.',
    type: 'admin',
  ),
  PlanEntry(
    time: '09:00',
    event: 'Opening Ceremony',
    details:
        'Welcome speech by the ARE president, presentation of judges, overview of competition rules, and safety briefing. Attendance mandatory.',
    type: 'ceremony',
  ),
  PlanEntry(
    time: '09:30',
    event: 'Teams Move to Classrooms',
    details:
        'All teams go to their assigned classrooms to do final preparations and robot checks.',
    type: 'admin',
  ),
  PlanEntry(
    time: '10:00',
    event: 'Line Follower Competition Starts',
    details:
        'First round of Line Follower competition in Arena A. Teams are called one by one from their classrooms.',
    type: 'competition',
  ),
  PlanEntry(
    time: '11:00',
    event: 'Autonomous Competition Starts',
    details:
        'First round of Autonomous competition in Arena B. Teams are called from classrooms 5 to 8.',
    type: 'competition',
  ),
  PlanEntry(
    time: '12:00',
    event: 'All Terrain Competition Starts',
    details:
        'First round of All Terrain competition in Arena C. Teams from classrooms 9 to 11 are called.',
    type: 'competition',
  ),
  PlanEntry(
    time: '13:00',
    event: 'Lunch Break',
    details:
        'All competitions pause. Lunch is served in the main cafeteria. Teams are free to rest and prepare for afternoon rounds.',
    type: 'meal',
  ),
  PlanEntry(
    time: '14:00',
    event: 'Junior Competition Starts',
    details:
        'Junior competition begins in Arena D. Teams from classrooms 12 to 15 are called.',
    type: 'competition',
  ),
  PlanEntry(
    time: '14:30',
    event: 'Finals Round Begins',
    details:
        'Top teams from each category compete in the finals rounds. Results from morning rounds determine who qualifies.',
    type: 'competition',
  ),
  PlanEntry(
    time: '16:00',
    event: 'Deliberation',
    details:
        'All competitions end. Judges deliberate, calculate final scores, and prepare the results.',
    type: 'admin',
  ),
  PlanEntry(
    time: '16:30',
    event: 'Closing Ceremony & Awards',
    details:
        'Results announcement for all categories, trophy and certificate distribution, group photos.',
    type: 'ceremony',
  ),
  PlanEntry(
    time: '17:30',
    event: 'End of Event',
    details: 'Official end of the ARE competition day. Safe travels!',
    type: 'admin',
  ),
];
