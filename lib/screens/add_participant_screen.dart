import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';
import '../models/participant.dart';
import '../services/database_service.dart';

class AddParticipantScreen extends StatefulWidget {
  final String categoryId;
  final Color categoryColor;
  final String categoryTitle;
  final Participant? existing;

  const AddParticipantScreen({
    super.key,
    required this.categoryId,
    required this.categoryColor,
    required this.categoryTitle,
    this.existing,
  });

  @override
  State<AddParticipantScreen> createState() => _AddParticipantScreenState();
}

class _AddParticipantScreenState extends State<AddParticipantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseService();
  bool _saving = false;

  late final TextEditingController _robotName;
  late final TextEditingController _university;
  late final TextEditingController _teamLeader;
  late final TextEditingController _member2;
  late final TextEditingController _member3;
  late final TextEditingController _email;
  late final TextEditingController _phone;

  bool get _isEditing => widget.existing != null;
  Color get _color => widget.categoryColor;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _robotName = TextEditingController(text: e?.robotName ?? '');
    _university = TextEditingController(text: e?.university ?? '');
    _teamLeader = TextEditingController(text: e?.teamLeaderName ?? '');
    _member2 = TextEditingController(text: e?.member2Name ?? '');
    _member3 = TextEditingController(text: e?.member3Name ?? '');
    _email = TextEditingController(text: e?.email ?? '');
    _phone = TextEditingController(text: e?.phoneNumber ?? '');
  }

  @override
  void dispose() {
    for (final c in [_robotName, _university, _teamLeader, _member2, _member3, _email, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final p = Participant(
      id: widget.existing?.id ?? const Uuid().v4(),
      robotName: _robotName.text.trim(),
      university: _university.text.trim(),
      teamLeaderName: _teamLeader.text.trim(),
      member2Name: _member2.text.trim(),
      member3Name: _member3.text.trim(),
      email: _email.text.trim(),
      phoneNumber: _phone.text.trim(),
      category: widget.categoryId,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    if (_isEditing) {
      await _db.updateParticipant(p);
    } else {
      await _db.addParticipant(p);
    }

    setState(() => _saving = false);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      appBar: AppBar(
        backgroundColor: _color,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _isEditing ? 'Edit Team' : 'Add Team — ${widget.categoryTitle}',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 16),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Robot Info ──
            _SectionHeader(title: '🤖  Robot Info', color: _color),
            const SizedBox(height: 12),
            _Field(
              controller: _robotName,
              label: 'Robot Name',
              hint: 'e.g. SpeedBot X1',
              icon: Icons.smart_toy_outlined,
              color: _color,
              validator: (v) => v!.trim().isEmpty ? 'Robot name is required' : null,
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _university,
              label: 'University / School',
              hint: 'e.g. ENSI',
              icon: Icons.school_outlined,
              color: _color,
              validator: (v) => v!.trim().isEmpty ? 'University is required' : null,
            ),

            // ── Team Members ──
            const SizedBox(height: 24),
            _SectionHeader(title: '👥  Team Members', color: _color),
            const SizedBox(height: 12),
            _Field(
              controller: _teamLeader,
              label: 'Team Leader Name',
              hint: 'First and last name',
              icon: Icons.person_rounded,
              color: _color,
              validator: (v) {
                if (v!.trim().isEmpty) return 'Team leader name is required';
                if (v.trim().length < 3) return 'Name must be at least 3 characters';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _member2,
              label: '2nd Member Name',
              hint: 'First and last name',
              icon: Icons.person_outline_rounded,
              color: _color,
              validator: (v) => v!.trim().isEmpty ? '2nd member name is required' : null,
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _member3,
              label: '3rd Member Name (optional)',
              hint: 'First and last name',
              icon: Icons.person_outline_rounded,
              color: _color,
            ),

            // ── Contact ──
            const SizedBox(height: 24),
            _SectionHeader(title: '📞  Contact (Team Leader)', color: _color),
            const SizedBox(height: 12),
            _Field(
              controller: _email,
              label: 'Email Address',
              hint: 'teamleader@example.com',
              icon: Icons.email_outlined,
              color: _color,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v!.trim().isEmpty) return 'Email is required';
                final emailRegex = RegExp(r'^[\w\.\-]+@[\w\-]+\.\w+$');
                if (!emailRegex.hasMatch(v.trim())) return 'Enter a valid email address';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _Field(
              controller: _phone,
              label: 'Phone Number',
              hint: 'e.g. +216 XX XXX XXX',
              icon: Icons.phone_outlined,
              color: _color,
              keyboardType: TextInputType.phone,
              validator: (v) {
                if (v!.trim().isEmpty) return 'Phone number is required';
                if (v.trim().length < 8) return 'Phone number must be at least 8 digits';
                if (!RegExp(r'^[0-9\+\s\-]+$').hasMatch(v.trim())) {
                  return 'Phone number can only contain digits, +, - and spaces';
                }
                return null;
              },
            ),

            // ── Save Button ──
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 22, width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(
                        _isEditing ? 'Save Changes' : 'Register Team',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// ─── Section Header ──────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;
  const _SectionHeader({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title,
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(width: 10),
        Expanded(child: Divider(color: color.withOpacity(0.3))),
      ],
    );
  }
}

// ─── Reusable Field ──────────────────────────────────────
class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final Color color;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.color,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: GoogleFonts.poppins(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: color, size: 20),
          ),
        ),
      ],
    );
  }

}
