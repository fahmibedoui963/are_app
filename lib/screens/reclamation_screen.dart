import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';
import '../models/reclamation.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';

// ─────────────────────────────────────────────────────────
// ENTRY POINT — splits by role
// ─────────────────────────────────────────────────────────
class ReclamationScreen extends StatelessWidget {
  final bool embedded;
  const ReclamationScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    return AuthService().isAdmin
        ? _AdminReclamationScreen(embedded: embedded)
        : _UserReclamationScreen(embedded: embedded);
  }
}

// ─────────────────────────────────────────────────────────
// USER VIEW — fill info then write reclamation
// ─────────────────────────────────────────────────────────
class _UserReclamationScreen extends StatefulWidget {
  final bool embedded;
  const _UserReclamationScreen({this.embedded = false});

  @override
  State<_UserReclamationScreen> createState() => _UserReclamationScreenState();
}

class _UserReclamationScreenState extends State<_UserReclamationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseService();

  final _robotNameCtrl = TextEditingController();
  final _universityCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _robotNameCtrl.dispose();
    _universityCtrl.dispose();
    _nameCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);

    final reclamation = Reclamation(
      id: const Uuid().v4(),
      robotName: _robotNameCtrl.text.trim(),
      university: _universityCtrl.text.trim(),
      participantName: _nameCtrl.text.trim(),
      message: _messageCtrl.text.trim(),
      isResolved: false,
      createdAt: DateTime.now(),
    );

    await _db.addReclamation(reclamation);

    if (mounted) {
      setState(() {
        _sending = false;
        _sent = true;
      });
    }
  }

  void _reset() {
    _robotNameCtrl.clear();
    _universityCtrl.clear();
    _nameCtrl.clear();
    _messageCtrl.clear();
    setState(() => _sent = false);
  }

  Widget _buildBody() {
    if (_sent) return _buildSuccess();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.primaryGold.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppTheme.primaryGold.withOpacity(0.3)),
              ),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppTheme.darkGold, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Fill in your information first, then describe your request. An organizer will handle it as soon as possible.',
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppTheme.darkGold,
                        height: 1.5),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 24),

            // ── Section 1: Identity ──
            _SectionHeader(title: '👤  Your Information'),
            const SizedBox(height: 12),

            _buildField(
              controller: _robotNameCtrl,
              label: 'Robot Name',
              hint: 'Your robot\'s name',
              icon: Icons.smart_toy_outlined,
              validator: (v) =>
                  v!.trim().isEmpty ? 'Robot name is required' : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _universityCtrl,
              label: 'University / School',
              hint: 'e.g. ENSI Tunis',
              icon: Icons.school_outlined,
              validator: (v) =>
                  v!.trim().isEmpty ? 'University is required' : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _nameCtrl,
              label: 'Your Name',
              hint: 'First and last name',
              icon: Icons.person_outline_rounded,
              validator: (v) =>
                  v!.trim().isEmpty ? 'Your name is required' : null,
            ),

            // ── Section 2: Message ──
            const SizedBox(height: 24),
            _SectionHeader(title: '✉️  Your Request'),
            const SizedBox(height: 12),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Message',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _messageCtrl,
                  maxLines: 5,
                  style: GoogleFonts.poppins(fontSize: 14),
                  validator: (v) {
                    if (v!.trim().isEmpty) return 'Please describe your request';
                    if (v.trim().length < 10) {
                      return 'Message must be at least 10 characters';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText:
                        'Describe your request or issue in detail...',
                    hintStyle:
                        GoogleFonts.poppins(color: AppTheme.textGrey),
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Send button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _sending ? null : _send,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _sending
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.black),
                      )
                    : Text('Send Request',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: AppTheme.autonomousColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  size: 50, color: AppTheme.autonomousColor),
            ),
            const SizedBox(height: 24),
            Text('Request Sent!',
                style: GoogleFonts.poppins(
                    fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text(
              'Your request has been received.\nAn organizer will handle it as soon as possible.',
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppTheme.textGrey,
                  height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add_rounded),
                label: Text('Send Another Request',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.primaryGold),
                  foregroundColor: AppTheme.darkGold,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _reset,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          style: GoogleFonts.poppins(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon:
                Icon(icon, color: AppTheme.primaryGold, size: 20),
          ),
        ),
      ],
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
        title: Text('Submit a Request',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: _buildBody(),
    );
  }
}

// ─────────────────────────────────────────────────────────
// ADMIN VIEW — see all reclamations
// ─────────────────────────────────────────────────────────
class _AdminReclamationScreen extends StatefulWidget {
  final bool embedded;
  const _AdminReclamationScreen({this.embedded = false});

  @override
  State<_AdminReclamationScreen> createState() =>
      _AdminReclamationScreenState();
}

class _AdminReclamationScreenState extends State<_AdminReclamationScreen> {
  final _db = DatabaseService();
  List<Reclamation> _all = [];
  List<Reclamation> _filtered = [];
  bool _loading = true;
  String _filter = 'all'; // 'all' | 'pending' | 'resolved'

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _db.getReclamations();
    // newest first
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (mounted) {
      setState(() {
        _all = list;
        _applyFilter();
        _loading = false;
      });
    }
  }

  void _applyFilter() {
    setState(() {
      switch (_filter) {
        case 'pending':
          _filtered = _all.where((r) => !r.isResolved).toList();
          break;
        case 'resolved':
          _filtered = _all.where((r) => r.isResolved).toList();
          break;
        default:
          _filtered = List.from(_all);
      }
    });
  }

  Future<void> _markResolved(Reclamation r) async {
    await _db.markReclamationResolved(r.id);
    _load();
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}'
        '  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryGold));
    }

    final pending = _all.where((r) => !r.isResolved).length;

    return Column(children: [
      // Stats bar
      Container(
        margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(children: [
          _StatChip(
            label: 'Total',
            count: _all.length,
            color: AppTheme.primaryGold,
          ),
          const SizedBox(width: 12),
          _StatChip(
            label: 'Pending',
            count: pending,
            color: Colors.orange,
          ),
          const SizedBox(width: 12),
          _StatChip(
            label: 'Resolved',
            count: _all.length - pending,
            color: AppTheme.autonomousColor,
          ),
        ]),
      ),

      // Filter tabs
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          _FilterTab(
            label: 'All',
            selected: _filter == 'all',
            onTap: () { setState(() => _filter = 'all'); _applyFilter(); },
          ),
          const SizedBox(width: 8),
          _FilterTab(
            label: 'Pending',
            selected: _filter == 'pending',
            color: Colors.orange,
            onTap: () { setState(() => _filter = 'pending'); _applyFilter(); },
          ),
          const SizedBox(width: 8),
          _FilterTab(
            label: 'Resolved',
            selected: _filter == 'resolved',
            color: AppTheme.autonomousColor,
            onTap: () { setState(() => _filter = 'resolved'); _applyFilter(); },
          ),
        ]),
      ),

      // List
      Expanded(
        child: _filtered.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox_rounded,
                        size: 60, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      _filter == 'all'
                          ? 'No requests yet'
                          : 'No ${_filter} requests',
                      style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textGrey),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                color: AppTheme.primaryGold,
                onRefresh: _load,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
                  itemCount: _filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final r = _filtered[i];
                    return Container(
                      decoration: BoxDecoration(
                        color: AppTheme.cardWhite,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: r.isResolved
                              ? AppTheme.autonomousColor.withOpacity(0.3)
                              : Colors.orange.withOpacity(0.3),
                        ),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header row
                            Row(children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor:
                                    AppTheme.primaryGold.withOpacity(0.15),
                                child: Text(
                                  r.participantName.isNotEmpty
                                      ? r.participantName[0].toUpperCase()
                                      : '?',
                                  style: GoogleFonts.poppins(
                                      color: AppTheme.darkGold,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(r.participantName,
                                        style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14)),
                                    Text(
                                      '${r.robotName}  •  ${r.university}',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AppTheme.textGrey),
                                    ),
                                  ],
                                ),
                              ),
                              // Status badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: r.isResolved
                                      ? AppTheme.autonomousColor
                                          .withOpacity(0.12)
                                      : Colors.orange.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  r.isResolved ? 'Resolved' : 'Pending',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: r.isResolved
                                        ? AppTheme.autonomousColor
                                        : Colors.orange.shade700,
                                  ),
                                ),
                              ),
                            ]),

                            const SizedBox(height: 12),
                            const Divider(height: 1),
                            const SizedBox(height: 12),

                            // Message
                            Text('Request:',
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppTheme.textGrey,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(r.message,
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: AppTheme.textDark)),

                            const SizedBox(height: 12),

                            // Date + resolve button
                            Row(children: [
                              const Icon(Icons.access_time_rounded,
                                  size: 13, color: AppTheme.textGrey),
                              const SizedBox(width: 4),
                              Text(_formatDate(r.createdAt),
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppTheme.textGrey)),
                              const Spacer(),
                              if (!r.isResolved)
                                GestureDetector(
                                  onTap: () => _markResolved(r),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.autonomousColor,
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                              Icons.check_rounded,
                                              color: Colors.white,
                                              size: 14),
                                          const SizedBox(width: 4),
                                          Text('Mark Resolved',
                                              style: GoogleFonts.poppins(
                                                  fontSize: 11,
                                                  color: Colors.white,
                                                  fontWeight:
                                                      FontWeight.w600)),
                                        ]),
                                  ),
                                ),
                            ]),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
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
        title: Text('Requests',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: _buildBody(),
    );
  }
}

// ─── Small helpers ───────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(title,
          style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryGold)),
      const SizedBox(width: 10),
      Expanded(
          child: Divider(color: AppTheme.primaryGold.withOpacity(0.3))),
    ]);
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _StatChip(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(children: [
          Text('$count',
              style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color)),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: AppTheme.textGrey)),
        ]),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.selected,
    this.color = AppTheme.primaryGold,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? color : color.withOpacity(0.3)),
        ),
        child: Text(label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : color,
            )),
      ),
    );
  }
}
