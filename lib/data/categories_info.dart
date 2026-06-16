class CategoryDescription {
  final String id;
  final String name;
  final String overview;
  final String maquette;
  final Map<String, String> dimensions;
  final List<String> rules;
  final List<String> penalties;
  final String scoring;
  final int rounds;
  final String classrooms;
  final String? pdfPath;

  const CategoryDescription({
    required this.id,
    required this.name,
    required this.overview,
    required this.maquette,
    required this.dimensions,
    required this.rules,
    required this.penalties,
    required this.scoring,
    required this.rounds,
    required this.classrooms,
    this.pdfPath,
  });
}

final List<CategoryDescription> categoriesInfo = [
  CategoryDescription(
    id: 'line_follower',
    name: 'Line Follower',
    overview:
        'The robot must autonomously follow a black line drawn on a white surface as fast as possible. The track includes straight sections, curves, sharp turns, and intersections. The robot with the fastest time wins.',
    maquette:
        'White PVC surface (3m x 3m). Black line of 2cm width. Track includes: straight sections, 90° turns, 180° U-turns, S-curves, and one intersection. The track layout is revealed only on competition day.',
    dimensions: {
      'Max Width': '20 cm',
      'Max Length': '20 cm',
      'Max Height': '15 cm',
      'Max Weight': '1.5 kg',
      'Min Wheel Size': 'No restriction',
    },
    rules: [
      'Robot must be fully autonomous — no remote control allowed',
      'Robot must start from the START line on judge\'s signal',
      'Robot must not leave the track boundaries for more than 3 seconds',
      'Robot must complete the full track without human intervention',
      'No external computing devices (phones, laptops) once robot starts',
      'Robot must fit within the starting box (20cm x 20cm)',
      'Battery must be safely enclosed — no exposed wiring',
      'Robot must pass safety inspection before competing',
      'Each team gets 3 attempts — best time counts',
      'Time starts when robot crosses the START line',
      'Time stops when robot crosses the FINISH line',
    ],
    penalties: [
      'Leaving the track: 5 second penalty per occurrence',
      'Human intervention during run: run is invalidated',
      'Robot not ready when called: 10 minute wait, then forfeit',
      'Unsafe robot (exposed wires, sharp edges): disqualification',
      'Using remote control: immediate disqualification',
    ],
    scoring: 'Ranked by fastest completion time. Penalties add seconds to time. DNF (Did Not Finish) teams are ranked last.',
    rounds: 3,
    classrooms: 'Classrooms 1 to 4 (Building A)',

  ),

  CategoryDescription(
    id: 'autonomous',
    name: 'Autonomous',
    overview:
        'The robot must navigate an obstacle course completely autonomously, detect and avoid obstacles, and reach the destination point. Points are awarded for obstacles avoided, time, and reaching the goal.',
    maquette:
        'Arena size: 2m x 2m. White floor with colored obstacle zones. Static obstacles (boxes, cylinders) randomly placed before each run. A start zone and end goal zone are marked in green. Obstacles are 10cm to 20cm cubes.',
    dimensions: {
      'Max Width': '30 cm',
      'Max Length': '35 cm',
      'Max Height': '25 cm',
      'Max Weight': '3 kg',
      'Min Clearance': '2 cm from ground',
    },
    rules: [
      'Robot must be fully autonomous — no remote control at any point',
      'Robot must start from the start zone and reach the goal zone',
      'Robot must not knock over more than 2 obstacles per run',
      'Robot must not cross the arena boundaries',
      'No visual markers or pre-programmed paths allowed',
      'Robot must use sensors (ultrasonic, infrared, camera, etc.)',
      'All sensors must be onboard — no external sensors allowed',
      'Battery voltage must not exceed 12V',
      'Each team gets 2 attempts — best score counts',
      'Robot must stop completely inside the goal zone to complete the run',
    ],
    penalties: [
      'Knocking over obstacle: -5 points per obstacle (up to 2)',
      'Knocking over more than 2 obstacles: run invalidated',
      'Robot exits arena: run invalidated',
      'Exceeding time limit (3 minutes): partial score only',
      'Human intervention: run invalidated',
    ],
    scoring: 'Points: reaching goal zone (50 pts) + time bonus (max 30 pts) + obstacles avoided (5 pts each). Max score: 100 pts.',
    rounds: 2,
    classrooms: 'Classrooms 5 to 8 (Building B)',
  ),

  CategoryDescription(
    id: 'all_terrain',
    name: 'All Terrain',
    overview:
        'The robot must traverse a challenging course with varied terrain including ramps, gravel, sand patches, wooden planks, and gaps. Tests robustness, traction, and design quality.',
    maquette:
        'Course length: 5 meters. Terrain elements: 20° incline ramp, gravel section (50cm), sand patch (40cm), wooden plank bridge (30cm wide), step obstacle (5cm height), and a water-resistant zone. All elements are fixed and visible to teams before the run.',
    dimensions: {
      'Max Width': '35 cm',
      'Max Length': '40 cm',
      'Max Height': '30 cm',
      'Max Weight': '4 kg',
      'Ground Clearance': 'Minimum 3 cm recommended',
    },
    rules: [
      'Robot must be fully autonomous OR remote-controlled (both allowed)',
      'If remote-controlled: only one team member operates the controller',
      'Robot must traverse all terrain sections in order',
      'Robot may restart from last completed checkpoint if stuck',
      'Maximum 2 restarts per attempt allowed',
      'Robot must not be physically modified between sections',
      'Wheels/tracks must make contact with the terrain (no flying)',
      'Robot must complete within 5 minutes',
      'Each team gets 2 attempts — best time/score counts',
      'Judge\'s decision on terrain completion is final',
    ],
    penalties: [
      'Restart from checkpoint: +30 seconds per restart',
      'Skipping a terrain section: section score = 0',
      'Physical modification during run: disqualification',
      'Exceeding time limit: partial score for completed sections',
      'Unsafe robot operation: disqualification',
    ],
    scoring: 'Each terrain section completed: 10 points. Time bonus for full completion: up to 40 points. Total: 100 points max.',
    rounds: 2,
    classrooms: 'Classrooms 9 to 11 (Building C)',
  ),

  CategoryDescription(
    id: 'junior',
    name: 'Junior',
    overview:
        'Designed for younger students and beginners. The robot must complete a simple line-following course OR a basic obstacle avoidance task. Emphasis is on learning, creativity, and teamwork rather than speed.',
    maquette:
        'Simple white surface (2m x 2m). Either a thick black line (3cm wide) with only 90° turns, or a simple open arena with 3 large obstacles. Track/arena design is simpler than senior categories to encourage beginners.',
    dimensions: {
      'Max Width': '25 cm',
      'Max Length': '25 cm',
      'Max Height': '20 cm',
      'Max Weight': '2 kg',
      'Allowed Kits': 'Arduino, LEGO Mindstorms, Raspberry Pi, and custom builds',
    },
    rules: [
      'Robot must be autonomous — basic sensors allowed (IR, ultrasonic)',
      'Commercial robot kits (LEGO, Arduino kits) are fully allowed',
      'Teams may use provided starter code with modifications',
      'Mentors may advise but cannot touch the robot during the run',
      'Robot must start on judge\'s signal',
      'Maximum 3 restarts from start position allowed',
      'No time pressure — completion is more important than speed',
      'Teams will present their robot and explain how it works to judges',
      'Presentation counts for 20% of the total score',
      'Spirit award given to most creative design',
    ],
    penalties: [
      'Each restart: no penalty (restarts encouraged for learning)',
      'Exceeding 5 minutes: run stops, partial score given',
      'Unsafe robot: asked to fix before competing, not disqualified',
      'No show after 3 calls: forfeit (but can compete later if space)',
    ],
    scoring: 'Task completion (40 pts) + number of restarts factor (20 pts) + robot presentation (20 pts) + creativity/design (20 pts). Total: 100 points.',
    rounds: 3,
    classrooms: 'Classrooms 12 to 15 (Building D)',
  ),
];
