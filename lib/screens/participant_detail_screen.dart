import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/participant.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import 'add_participant_screen.dart';

class ParticipantDetailScreen extends StatelessWidget {
  final Participant participant;
  final Color categoryColor;

  const ParticipantDetailScreen({
    super.key,
    required this.participant,
    required this.categoryColor,
  });

  bool get _isAdmin => AuthService().isAdmin;

  String get _categoryLabel {
    const map = {
      'line_follower': 'Line Follower',
      'autonomous': 'Autonomous',
      'all_terrain': 'All Terrain',
      'junior': 'Junior',
    };
    return map[participant.category] ?? participant.category;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: categoryColor,
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [categoryColor, categoryColor.withOpacity(0.75)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 50),
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white.withOpacity(0.25),
                      child: Text(
                        participant.teamLeaderName.isNotEmpty
                            ? participant.teamLeaderName[0].toUpperCase()
                            : '?',
                        style: GoogleFonts.poppins(
                            fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(participant.robotName,
                        style: GoogleFonts.poppins(
                            fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(_categoryLabel,
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
            // Admin-only edit and delete actions
            actions: _isAdmin
                ? [
                    IconButton(
                      icon: const Icon(Icons.edit_rounded),
                      tooltip: 'Edit',
                      onPressed: () async {
                        await Navigator.push(context, MaterialPageRoute(
                          builder: (_) => AddParticipantScreen(
                            categoryId: participant.category,
                            categoryColor: categoryColor,
                            categoryTitle: _categoryLabel,
                            existing: participant,
                          ),
                        ));
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      tooltip: 'Delete',
                      onPressed: () => _confirmDelete(context),
                    ),
                  ]
                : null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Read-only badge for non-admin
                  if (!_isAdmin)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.lineFollowerColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.lineFollowerColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.visibility_rounded,
                              size: 16, color: AppTheme.lineFollowerColor),
                          const SizedBox(width: 8),
                          Text('View only — contact an admin to make changes',
                              style: GoogleFonts.poppins(
                                  fontSize: 12, color: AppTheme.lineFollowerColor)),
                        ],
                      ),
                    ),

                  _InfoCard(
                    title: '🏫  University',
                    value: participant.university,
                    color: categoryColor,
                  ),
                  const SizedBox(height: 12),
                  _InfoCard(
                    title: '👥  Team Members',
                    color: categoryColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _MemberRow(
                            label: 'Team Leader',
                            name: participant.teamLeaderName,
                            isLeader: true,
                            color: categoryColor),
                        const Divider(height: 18),
                        _MemberRow(
                            label: '2nd Member',
                            name: participant.member2Name,
                            color: categoryColor),
                        if (participant.member3Name.isNotEmpty) ...[
                          const Divider(height: 18),
                          _MemberRow(
                              label: '3rd Member',
                              name: participant.member3Name,
                              color: categoryColor),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoCard(
                    title: '📞  Contact (Team Leader)',
                    color: categoryColor,
                    child: Column(
                      children: [
                        _ContactRow(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: participant.email,
                          color: categoryColor,
                          onCopy: () => _copy(context, participant.email),
                        ),
                        const Divider(height: 18),
                        _ContactRow(
                          icon: Icons.phone_outlined,
                          label: 'Phone',
                          value: participant.phoneNumber,
                          color: categoryColor,
                          onCopy: () => _copy(context, participant.phoneNumber),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoCard(
                    title: '📅  Registered On',
                    value: _formatDate(participant.createdAt),
                    color: categoryColor,
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}'
      '  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  void _copy(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Copied to clipboard', style: GoogleFonts.poppins()),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Team?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
          'This will permanently remove "${participant.robotName}" from the database.',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              await DatabaseService()
                  .deleteParticipant(participant.id, participant.category);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Delete', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable Widgets ────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final String title;
  final String? value;
  final Color color;
  final Widget? child;

  const _InfoCard({required this.title, required this.color, this.value, this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 10),
          if (value != null)
            Text(value!,
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500))
          else if (child != null)
            child!,
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  final String label;
  final String name;
  final bool isLeader;
  final Color color;

  const _MemberRow({
    required this.label,
    required this.name,
    this.isLeader = false,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withOpacity(0.15),
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(label,
                      style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textGrey)),
                  if (isLeader) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Leader',
                          style: GoogleFonts.poppins(
                              fontSize: 10, color: color, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(name, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onCopy;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textGrey)),
              const SizedBox(height: 2),
              Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy_rounded, size: 18),
          color: AppTheme.textGrey,
          onPressed: onCopy,
          tooltip: 'Copy',
        ),
      ],
    );
  }
}
