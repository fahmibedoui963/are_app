import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/participant.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';

// ─────────────────────────────────────────────────────────
// ENTRY POINT — splits by role automatically
// ─────────────────────────────────────────────────────────
class ClassroomScreen extends StatelessWidget {
  final bool embedded;
  const ClassroomScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    return AuthService().isAdmin
        ? _AdminClassroomScreen(embedded: embedded)
        : _UserClassroomScreen(embedded: embedded);
  }
}

// ─────────────────────────────────────────────────────────
// USER VIEW — search by robot name → find classroom number
// ─────────────────────────────────────────────────────────
class _UserClassroomScreen extends StatefulWidget {
  final bool embedded;
  const _UserClassroomScreen({this.embedded = false});

  @override
  State<_UserClassroomScreen> createState() => _UserClassroomScreenState();
}

class _UserClassroomScreenState extends State<_UserClassroomScreen> {
  final _db = DatabaseService();
  final _searchController = TextEditingController();

  bool _searched = false;
  bool _searching = false;
  int? _foundClassroom;
  String? _foundClassroomName;
  Participant? _foundParticipant;

  Future<void> _search() async {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return;

    setState(() {
      _searching = true;
      _searched = false;
      _foundClassroom = null;
      _foundClassroomName = null;
      _foundParticipant = null;
    });

    // Search all categories for matching robot name
    const categories = ['line_follower', 'autonomous', 'all_terrain', 'junior'];
    Participant? match;

    // Exact match first
    for (final cat in categories) {
      final list = await _db.getParticipants(cat);
      try {
        match = list.firstWhere(
            (p) => p.robotName.toLowerCase() == query);
        break;
      } catch (_) {}
    }

    // Partial match fallback
    if (match == null) {
      for (final cat in categories) {
        final list = await _db.getParticipants(cat);
        try {
          match = list.firstWhere(
              (p) => p.robotName.toLowerCase().contains(query));
          break;
        } catch (_) {}
      }
    }

    if (match == null) {
      if (mounted) setState(() { _searched = true; _searching = false; });
      return;
    }

    // Find which classroom this participant is in
    int? classroomNumber;
    String classroomName = '';
    for (int i = 1; i <= 15; i++) {
      final ids = await _db.getClassroomParticipantIds(i);
      if (ids.contains(match.id)) {
        classroomNumber = i;
        classroomName = await _db.getClassroomName(i);
        break;
      }
    }

    if (mounted) {
      setState(() {
        _searching = false;
        _searched = true;
        _foundParticipant = match;
        _foundClassroom = classroomNumber;
        _foundClassroomName = classroomName;
      });
    }
  }

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'line_follower': return AppTheme.lineFollowerColor;
      case 'autonomous':    return AppTheme.autonomousColor;
      case 'all_terrain':   return AppTheme.allTerrainColor;
      case 'junior':        return AppTheme.juniorColor;
      default:              return AppTheme.textGrey;
    }
  }

  String _categoryLabel(String cat) {
    const map = {
      'line_follower': 'Line Follower',
      'autonomous':    'Autonomous',
      'all_terrain':   'All Terrain',
      'junior':        'Junior',
    };
    return map[cat] ?? cat;
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),

          // Icon header
          Container(
            width: 76, height: 76,
            decoration: BoxDecoration(
              color: AppTheme.primaryGold.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.meeting_room_rounded,
                size: 38, color: AppTheme.primaryGold),
          ),
          const SizedBox(height: 20),

          Text(
            'Find Your Classroom',
            style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark),
          ),
          const SizedBox(height: 8),
          Text(
            'Write your robot\'s name below\nto find which classroom you are assigned to.',
            style: GoogleFonts.poppins(
                fontSize: 14, color: AppTheme.textGrey, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Search bar + button
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: GoogleFonts.poppins(fontSize: 14),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Write your robot\'s name...',
                    prefixIcon: const Icon(Icons.smart_toy_outlined,
                        color: AppTheme.primaryGold),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searched = false;
                                _foundClassroom = null;
                                _foundParticipant = null;
                              });
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _search,
                child: Container(
                  width: 52, height: 52,
                  decoration: const BoxDecoration(
                      color: AppTheme.primaryGold, shape: BoxShape.circle),
                  child: _searching
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Icon(Icons.search_rounded,
                          color: Colors.white, size: 26),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Result section
          if (_searched) _buildResult(),
        ],
      ),
    );
  }

  Widget _buildResult() {
    // Not found in database
    if (_foundParticipant == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Column(children: [
          Icon(Icons.search_off_rounded, size: 40, color: Colors.red.shade400),
          const SizedBox(height: 12),
          Text('Robot not found',
              style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.red.shade600)),
          const SizedBox(height: 6),
          Text(
            'No robot named "${_searchController.text.trim()}" was found.\nCheck the spelling or contact an organizer.',
            style: GoogleFonts.poppins(
                fontSize: 13, color: Colors.red.shade400, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ]),
      );
    }

    // Found participant but not assigned to any classroom
    if (_foundClassroom == null) {
      return Column(children: [
        _RobotCard(
          participant: _foundParticipant!,
          color: _categoryColor(_foundParticipant!.category),
          categoryLabel: _categoryLabel(_foundParticipant!.category),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Column(children: [
            Icon(Icons.pending_rounded, size: 38, color: Colors.orange.shade400),
            const SizedBox(height: 10),
            Text('Not assigned yet',
                style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.orange.shade700)),
            const SizedBox(height: 6),
            Text(
              'Your team is registered but not yet\nassigned to a classroom.\nPlease check with an organizer at the entrance.',
              style: GoogleFonts.poppins(
                  fontSize: 13, color: Colors.orange.shade600, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
      ]);
    }

    // Found + assigned — show classroom number prominently
    final displayName = (_foundClassroomName?.isNotEmpty == true)
        ? _foundClassroomName!
        : 'Classroom $_foundClassroom';

    return Column(children: [
      _RobotCard(
        participant: _foundParticipant!,
        color: _categoryColor(_foundParticipant!.category),
        categoryLabel: _categoryLabel(_foundParticipant!.category),
      ),
      const SizedBox(height: 16),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primaryGold, AppTheme.darkGold],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryGold.withOpacity(0.45),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(children: [
          const Icon(Icons.meeting_room_rounded, color: Colors.white, size: 34),
          const SizedBox(height: 10),
          Text('Your Classroom',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54)),
          const SizedBox(height: 4),
          Text(
            '$_foundClassroom',
            style: GoogleFonts.poppins(
                fontSize: 72,
                fontWeight: FontWeight.w900,
                color: Colors.black,
                height: 1),
          ),
          const SizedBox(height: 6),
          Text(displayName,
              style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87),
              textAlign: TextAlign.center),
        ]),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) return _buildBody();
    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text('Find My Classroom',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: _buildBody(),
    );
  }
}

// ─── Robot info card (used in results) ──────────────────
class _RobotCard extends StatelessWidget {
  final Participant participant;
  final Color color;
  final String categoryLabel;

  const _RobotCard({
    required this.participant,
    required this.color,
    required this.categoryLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: color.withOpacity(0.15),
          child: Text(
            participant.teamLeaderName.isNotEmpty
                ? participant.teamLeaderName[0].toUpperCase()
                : '?',
            style: GoogleFonts.poppins(
                color: color, fontWeight: FontWeight.w800, fontSize: 20),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(participant.robotName,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 3),
            Text('Leader: ${participant.teamLeaderName}',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppTheme.textGrey)),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8)),
              child: Text(categoryLabel,
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: color,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
        const Icon(Icons.check_circle_rounded,
            color: AppTheme.autonomousColor, size: 26),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────
// ADMIN VIEW — grid of 15 classrooms
// ─────────────────────────────────────────────────────────
class _AdminClassroomScreen extends StatefulWidget {
  final bool embedded;
  const _AdminClassroomScreen({this.embedded = false});

  @override
  State<_AdminClassroomScreen> createState() => _AdminClassroomScreenState();
}

class _AdminClassroomScreenState extends State<_AdminClassroomScreen> {
  final _db = DatabaseService();
  Map<int, String> _names = {};
  Map<int, List<String>> _assigned = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final names = <int, String>{};
    final assigned = <int, List<String>>{};
    for (int i = 1; i <= 15; i++) {
      names[i] = await _db.getClassroomName(i);
      assigned[i] = await _db.getClassroomParticipantIds(i);
    }
    if (mounted) {
      setState(() { _names = names; _assigned = assigned; _loading = false; });
    }
  }

  void _showRenameDialog(int number) {
    final ctrl = TextEditingController(text: _names[number] ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Name Classroom $number',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: GoogleFonts.poppins(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'e.g. Line Follower Group A',
            hintStyle: GoogleFonts.poppins(color: AppTheme.textGrey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              await _db.setClassroomName(number, ctrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
              _load();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGold,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Save',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryGold));
    }
    return RefreshIndicator(
      color: AppTheme.primaryGold,
      onRefresh: _load,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        itemCount: 15,
        itemBuilder: (ctx, index) {
          final number = index + 1;
          final name = _names[number] ?? '';
          final count = _assigned[number]?.length ?? 0;

          return GestureDetector(
            onTap: () async {
              await Navigator.push(ctx, MaterialPageRoute(
                builder: (_) => ClassroomDetailScreen(
                  classroomNumber: number,
                  classroomName: name,
                ),
              ));
              _load();
            },
            onLongPress: () => _showRenameDialog(number),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.cardWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: name.isNotEmpty
                      ? AppTheme.primaryGold.withOpacity(0.4)
                      : Colors.grey.shade200,
                ),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: name.isNotEmpty
                          ? AppTheme.primaryGold
                          : Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text('$number',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: name.isNotEmpty
                                ? Colors.black
                                : Colors.grey,
                          )),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      name.isNotEmpty ? name : 'Classroom $number',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: name.isNotEmpty
                            ? AppTheme.textDark
                            : AppTheme.textGrey,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: count > 0
                          ? AppTheme.primaryGold.withOpacity(0.15)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count team${count == 1 ? '' : 's'}',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: count > 0
                            ? AppTheme.darkGold
                            : AppTheme.textGrey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Hold to rename',
                      style: GoogleFonts.poppins(
                          fontSize: 9, color: Colors.grey.shade400)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) return _buildBody();
    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text('Classrooms',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: _buildBody(),
    );
  }
}

// ─────────────────────────────────────────────────────────
// CLASSROOM DETAIL — participants inside one classroom
// ─────────────────────────────────────────────────────────
class ClassroomDetailScreen extends StatefulWidget {
  final int classroomNumber;
  final String classroomName;

  const ClassroomDetailScreen({
    super.key,
    required this.classroomNumber,
    required this.classroomName,
  });

  @override
  State<ClassroomDetailScreen> createState() => _ClassroomDetailScreenState();
}

class _ClassroomDetailScreenState extends State<ClassroomDetailScreen> {
  final _db = DatabaseService();
  List<Participant> _assigned = [];
  bool _loading = true;

  String get _title => widget.classroomName.isNotEmpty
      ? widget.classroomName
      : 'Classroom ${widget.classroomNumber}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final ids = await _db.getClassroomParticipantIds(widget.classroomNumber);
    const categories = ['line_follower', 'autonomous', 'all_terrain', 'junior'];
    final participants = <Participant>[];
    for (final cat in categories) {
      final list = await _db.getParticipants(cat);
      for (final p in list) {
        if (ids.contains(p.id)) participants.add(p);
      }
    }
    if (mounted) {
      setState(() { _assigned = participants; _loading = false; });
    }
  }

  void _showAddSheet() async {
    const categories = ['line_follower', 'autonomous', 'all_terrain', 'junior'];
    final all = <Participant>[];
    for (final cat in categories) {
      all.addAll(await _db.getParticipants(cat));
    }
    final assignedIds = _assigned.map((p) => p.id).toSet();
    final available = all.where((p) => !assignedIds.contains(p.id)).toList();

    if (!mounted) return;

    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          all.isEmpty
              ? 'No participants registered yet.'
              : 'All teams are already assigned to a classroom.',
          style: GoogleFonts.poppins(),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddParticipantSheet(
        available: available,
        onAdd: (p) async {
          await _db.addParticipantToClassroom(widget.classroomNumber, p.id);
          _load();
        },
      ),
    );
  }

  void _remove(Participant p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Remove Team?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
          'Remove "${p.robotName}" from $_title?\n\nThe team will NOT be deleted — only removed from this classroom.',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              await _db.removeParticipantFromClassroom(
                  widget.classroomNumber, p.id);
              if (ctx.mounted) Navigator.pop(ctx);
              _load();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Remove',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Color _catColor(String cat) {
    switch (cat) {
      case 'line_follower': return AppTheme.lineFollowerColor;
      case 'autonomous':    return AppTheme.autonomousColor;
      case 'all_terrain':   return AppTheme.allTerrainColor;
      case 'junior':        return AppTheme.juniorColor;
      default:              return AppTheme.textGrey;
    }
  }

  String _catLabel(String cat) {
    const map = {
      'line_follower': 'Line Follower',
      'autonomous':    'Autonomous',
      'all_terrain':   'All Terrain',
      'junior':        'Junior',
    };
    return map[cat] ?? cat;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_title,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700, fontSize: 16)),
          Text('Classroom ${widget.classroomNumber}',
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.black54)),
        ]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '${_assigned.length} team${_assigned.length == 1 ? '' : 's'}',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: Colors.black54),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold))
          : _assigned.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.meeting_room_outlined,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text('No teams assigned',
                          style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textGrey)),
                      const SizedBox(height: 6),
                      Text('Tap the button to add teams',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.grey.shade400)),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: _assigned.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final p = _assigned[i];
                    final color = _catColor(p.category);
                    return Container(
                      decoration: BoxDecoration(
                        color: AppTheme.cardWhite,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Row(children: [
                        Container(
                          width: 5, height: 84,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(14)),
                          ),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 14),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: color.withOpacity(0.15),
                            child: Text(
                              p.teamLeaderName.isNotEmpty
                                  ? p.teamLeaderName[0].toUpperCase()
                                  : '?',
                              style: GoogleFonts.poppins(
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.robotName,
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14)),
                                const SizedBox(height: 2),
                                Text('Leader: ${p.teamLeaderName}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppTheme.textGrey)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: color.withOpacity(0.12),
                                      borderRadius:
                                          BorderRadius.circular(8)),
                                  child: Text(_catLabel(p.category),
                                      style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: color,
                                          fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                              Icons.remove_circle_outline_rounded,
                              color: Colors.red,
                              size: 22),
                          onPressed: () => _remove(p),
                        ),
                      ]),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: Colors.black,
        onPressed: _showAddSheet,
        icon: const Icon(Icons.person_add_rounded),
        label: Text('Add Team',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// ADD PARTICIPANT BOTTOM SHEET
// ─────────────────────────────────────────────────────────
class _AddParticipantSheet extends StatefulWidget {
  final List<Participant> available;
  final Future<void> Function(Participant) onAdd;
  const _AddParticipantSheet({required this.available, required this.onAdd});

  @override
  State<_AddParticipantSheet> createState() => _AddParticipantSheetState();
}

class _AddParticipantSheetState extends State<_AddParticipantSheet> {
  final _ctrl = TextEditingController();
  late List<Participant> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = widget.available;
    _ctrl.addListener(() {
      final q = _ctrl.text.toLowerCase();
      setState(() {
        _filtered = widget.available
            .where((p) =>
                p.robotName.toLowerCase().contains(q) ||
                p.teamLeaderName.toLowerCase().contains(q))
            .toList();
      });
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Color _catColor(String cat) {
    switch (cat) {
      case 'line_follower': return AppTheme.lineFollowerColor;
      case 'autonomous':    return AppTheme.autonomousColor;
      case 'all_terrain':   return AppTheme.allTerrainColor;
      case 'junior':        return AppTheme.juniorColor;
      default:              return AppTheme.textGrey;
    }
  }

  String _catLabel(String cat) {
    const map = {
      'line_follower': 'Line Follower',
      'autonomous':    'Autonomous',
      'all_terrain':   'All Terrain',
      'junior':        'Junior',
    };
    return map[cat] ?? cat;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppTheme.bgBeige,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(children: [
        Container(
          width: 40, height: 4,
          margin: const EdgeInsets.only(top: 12, bottom: 16),
          decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Text('Select a Team',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w700)),
            const Spacer(),
            Text('${_filtered.length} available',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppTheme.textGrey)),
          ]),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _ctrl,
            style: GoogleFonts.poppins(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search team...',
              prefixIcon: const Icon(Icons.search_rounded,
                  color: AppTheme.primaryGold),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              filled: true,
              fillColor: AppTheme.cardWhite,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _filtered.isEmpty
              ? Center(
                  child: Text('No teams found',
                      style:
                          GoogleFonts.poppins(color: AppTheme.textGrey)))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  itemCount: _filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) {
                    final p = _filtered[i];
                    final color = _catColor(p.category);
                    return GestureDetector(
                      onTap: () async {
                        await widget.onAdd(p);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.cardWhite,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 6),
                          ],
                        ),
                        child: Row(children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: color.withOpacity(0.15),
                            child: Text(
                              p.teamLeaderName.isNotEmpty
                                  ? p.teamLeaderName[0].toUpperCase()
                                  : '?',
                              style: GoogleFonts.poppins(
                                  color: color,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.robotName,
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14)),
                                Text(p.teamLeaderName,
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppTheme.textGrey)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                color: color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8)),
                            child: Text(_catLabel(p.category),
                                style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: color,
                                    fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.add_circle_rounded,
                              color: AppTheme.primaryGold, size: 22),
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
