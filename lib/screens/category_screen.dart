import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/participant.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'add_participant_screen.dart';
import 'participant_detail_screen.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryId;
  final CatMeta meta;

  const CategoryScreen({super.key, required this.categoryId, required this.meta});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _db = DatabaseService();
  List<Participant> _all = [];
  List<Participant> _filtered = [];
  bool _loading = true;
  final _searchController = TextEditingController();
  String _sortBy = 'newest'; // 'newest' | 'alpha'

  Color get _color => widget.meta.color;
  String get _title => widget.meta.title;
  bool get _isAdmin => AuthService().isAdmin;

  @override
  void initState() {
    super.initState();
    _load();
    _searchController.addListener(_filter);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _db.getParticipants(widget.categoryId);
    if (mounted) {
      setState(() {
        _all = list;
        _loading = false;
        _filter();
      });
    }
  }

  void _filter() {
    final q = _searchController.text.toLowerCase();
    List<Participant> result = q.isEmpty
        ? List.from(_all)
        : _all.where((p) =>
            p.teamLeaderName.toLowerCase().contains(q) ||
            p.robotName.toLowerCase().contains(q) ||
            p.university.toLowerCase().contains(q)).toList();

    if (_sortBy == 'alpha') {
      result.sort((a, b) => a.robotName.compareTo(b.robotName));
    } else {
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    setState(() => _filtered = result);
  }

  Future<void> _toggleLunch(Participant participant) async {
    final updated = participant.copyWith(hasEatenLunch: !participant.hasEatenLunch);
    await _db.updateParticipant(updated);
    _load();
  }

  Future<void> _toggleHomologation(Participant participant) async {
    final updated = participant.copyWith(isHomologated: !participant.isHomologated);
    await _db.updateParticipant(updated);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      appBar: AppBar(
        backgroundColor: _color,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(_title,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white)),
        actions: [
          // Sort button
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort_rounded, color: Colors.white),
            onSelected: (v) {
              setState(() => _sortBy = v);
              _filter();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'newest',
                child: Row(children: [
                  Icon(Icons.access_time_rounded, size: 18,
                      color: _sortBy == 'newest' ? _color : AppTheme.textGrey),
                  const SizedBox(width: 8),
                  Text('Newest first', style: GoogleFonts.poppins(fontSize: 14,
                      fontWeight: _sortBy == 'newest' ? FontWeight.w700 : FontWeight.normal)),
                ]),
              ),
              PopupMenuItem(
                value: 'alpha',
                child: Row(children: [
                  Icon(Icons.sort_by_alpha_rounded, size: 18,
                      color: _sortBy == 'alpha' ? _color : AppTheme.textGrey),
                  const SizedBox(width: 8),
                  Text('Alphabetical', style: GoogleFonts.poppins(fontSize: 14,
                      fontWeight: _sortBy == 'alpha' ? FontWeight.w700 : FontWeight.normal)),
                ]),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text('${_filtered.length} team${_filtered.length == 1 ? '' : 's'}',
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.poppins(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search by name, robot or university...',
                prefixIcon: Icon(Icons.search_rounded, color: _color),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _filter();
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator(color: _color))
                : _filtered.isEmpty
                    ? _buildEmpty()
                    : RefreshIndicator(
                        color: _color,
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _ParticipantCard(
                            participant: _filtered[i],
                            color: _color,
                            isAdmin: _isAdmin,
                            onTap: () async {
                              await Navigator.push(context, MaterialPageRoute(
                                builder: (_) => ParticipantDetailScreen(
                                  participant: _filtered[i],
                                  categoryColor: _color,
                                ),
                              ));
                              _load();
                            },
                            onToggleLunch: _isAdmin ? () => _toggleLunch(_filtered[i]) : null,
                            onToggleHomologation: _isAdmin ? () => _toggleHomologation(_filtered[i]) : null,
                          ),
                        ),
                      ),
          ),
        ],
      ),
      // Only admin sees the add button
      floatingActionButton: _isAdmin
          ? FloatingActionButton.extended(
              backgroundColor: _color,
              foregroundColor: Colors.white,
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(
                  builder: (_) => AddParticipantScreen(
                    categoryId: widget.categoryId,
                    categoryColor: _color,
                    categoryTitle: _title,
                  ),
                ));
                _load();
              },
              icon: const Icon(Icons.add_rounded),
              label: Text('Add Team',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            )
          : null,
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.group_off_rounded, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            _searchController.text.isNotEmpty ? 'No results found' : 'No teams yet',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textGrey),
          ),
          const SizedBox(height: 6),
          Text(
            _searchController.text.isNotEmpty
                ? 'Try a different search term'
                : _isAdmin ? 'Tap + to add the first team' : 'No teams registered yet',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}

class _ParticipantCard extends StatelessWidget {
  final Participant participant;
  final Color color;
  final bool isAdmin;
  final VoidCallback onTap;
  final VoidCallback? onToggleLunch;
  final VoidCallback? onToggleHomologation;

  const _ParticipantCard({
    required this.participant,
    required this.color,
    required this.isAdmin,
    required this.onTap,
    this.onToggleLunch,
    this.onToggleHomologation,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            // Main content row
            Row(
              children: [
                // Color bar
                Container(
                  width: 5, 
                  height: isAdmin ? 108 : 88,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                  ),
                ),
                // Avatar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: color.withOpacity(0.15),
                    child: Text(
                      participant.teamLeaderName.isNotEmpty
                          ? participant.teamLeaderName[0].toUpperCase()
                          : '?',
                      style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                  ),
                ),
                // Info
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(participant.robotName,
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 3),
                        Text('Leader: ${participant.teamLeaderName}',
                            style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textGrey)),
                        const SizedBox(height: 2),
                        Text(participant.university,
                            style: GoogleFonts.poppins(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
                // Lock/chevron icon
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Icon(
                    isAdmin ? Icons.chevron_right_rounded : Icons.visibility_rounded,
                    color: Colors.grey.shade400,
                    size: isAdmin ? 22 : 18,
                  ),
                ),
              ],
            ),
            
            // Admin quick actions
            if (isAdmin) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    // Lunch toggle
                    Expanded(
                      child: GestureDetector(
                        onTap: onToggleLunch,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: participant.hasEatenLunch 
                                ? Colors.green.withOpacity(0.15) 
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: participant.hasEatenLunch 
                                  ? Colors.green 
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                participant.hasEatenLunch 
                                    ? Icons.check_circle_rounded 
                                    : Icons.restaurant_outlined,
                                size: 16,
                                color: participant.hasEatenLunch 
                                    ? Colors.green 
                                    : Colors.grey.shade600,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Lunch',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: participant.hasEatenLunch 
                                        ? Colors.green 
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Homologation toggle
                    Expanded(
                      child: GestureDetector(
                        onTap: onToggleHomologation,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: participant.isHomologated 
                                ? Colors.blue.withOpacity(0.15) 
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: participant.isHomologated 
                                  ? Colors.blue 
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                participant.isHomologated 
                                    ? Icons.verified_rounded 
                                    : Icons.rule_outlined,
                                size: 16,
                                color: participant.isHomologated 
                                    ? Colors.blue 
                                    : Colors.grey.shade600,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Homologation',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: participant.isHomologated 
                                        ? Colors.blue 
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
