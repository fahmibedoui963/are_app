import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../widgets/plan_timeline.dart';
import 'category_screen.dart';
import 'reclamation_screen.dart';
import 'classroom_screen.dart';
import 'category_detail_screen.dart';
import 'role_selection_screen.dart';

// ─── Shared category metadata ───────────────────────────
class CatMeta {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  const CatMeta(this.id, this.title, this.icon, this.color);
}

final List<CatMeta> allCategories = [
  CatMeta('line_follower', 'Line Follower', Icons.linear_scale_rounded, AppTheme.lineFollowerColor),
  CatMeta('autonomous', 'Autonomous', Icons.precision_manufacturing_rounded, AppTheme.autonomousColor),
  CatMeta('all_terrain', 'All Terrain', Icons.terrain_rounded, AppTheme.allTerrainColor),
  CatMeta('junior', 'Junior', Icons.school_rounded, AppTheme.juniorColor),
];

// ─── Home Screen ────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final _db = DatabaseService();
  Map<String, int> _counts = {};
  bool get _isAdmin => AuthService().isAdmin;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final c = <String, int>{};
    for (final cat in allCategories) {
      c[cat.id] = await _db.getCount(cat.id);
    }
    if (mounted) setState(() => _counts = c);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _isAdmin ? _adminTabs : _userTabs;
    final navItems = _isAdmin ? _adminNavItems : _userNavItems;
    final titles = _isAdmin
        ? ['Home', 'Statistics', 'Classrooms', 'Account']
        : ['Home', 'Chat', 'Info', 'Account'];

    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGold,
        leading: const Padding(
          padding: EdgeInsets.only(left: 14),
          child: Icon(Icons.home_rounded),
        ),
        title: Text(titles[_selectedIndex]),
        actions: [
          if (_isAdmin)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.accentBlack,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('ADMIN',
                  style: GoogleFonts.poppins(
                      color: AppTheme.primaryGold,
                      fontSize: 10,
                      fontWeight: FontWeight.w700)),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                  color: AppTheme.accentBlack,
                  borderRadius: BorderRadius.circular(8)),
              child: Center(
                  child: SizedBox(
                    width: 85,
                    height: 85,
                    child: Image.asset(
                      'assets/logo.png', // Replace with your actual path
                    ),
                  ),

              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: tabs,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.primaryGold,
        indicatorColor: AppTheme.darkGold,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) {
          setState(() => _selectedIndex = i);
          if (i == 0) _loadCounts();
        },
        destinations: navItems,
      ),
    );
  }

  // ─── Admin ─────────────────────────────────────────────

  List<Widget> get _adminTabs => [
        _AdminHomeTab(counts: _counts, onRefresh: _loadCounts),
        ReclamationScreen(embedded: true),
        const ClassroomScreen(embedded: true),
        const _AccountTab(),
      ];

  List<NavigationDestination> get _adminNavItems => const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.inbox_rounded), selectedIcon: Icon(Icons.inbox_rounded), label: 'Request'),
        NavigationDestination(icon: Icon(Icons.meeting_room_outlined), selectedIcon: Icon(Icons.meeting_room_rounded), label: 'Classrooms'),
        NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Account'),
      ];

  // ─── User ──────────────────────────────────────────────

  List<Widget> get _userTabs => [
        const _UserHomeTab(),
        const ReclamationScreen(embedded: true),
        const _UserInfoTab(),
        const _AccountTab(),
      ];

  List<NavigationDestination> get _userNavItems => const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.edit_note_outlined), selectedIcon: Icon(Icons.edit_note_rounded), label: 'Request'),
        NavigationDestination(icon: Icon(Icons.info_outline_rounded), selectedIcon: Icon(Icons.info_rounded), label: 'Info'),
        NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Account'),
      ];
}

// ─── Admin Home Tab ─────────────────────────────────────
class _AdminHomeTab extends StatelessWidget {
  final Map<String, int> counts;
  final VoidCallback onRefresh;
  const _AdminHomeTab({required this.counts, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppTheme.primaryGold,
      onRefresh: () async => onRefresh(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('Competition Categories',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
            Text('Tap to manage participants',
                style: GoogleFonts.poppins(fontSize: 13, color: AppTheme.textGrey)),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 0.95,
                ),
                itemCount: allCategories.length,
                itemBuilder: (ctx, i) {
                  final cat = allCategories[i];
                  return _CategoryCard(
                    meta: cat,
                    count: counts[cat.id] ?? 0,
                    onTap: () async {
                      await Navigator.push(ctx, MaterialPageRoute(
                        builder: (_) => CategoryScreen(categoryId: cat.id, meta: cat),
                      ));
                      onRefresh();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── User Home Tab ──────────────────────────────────────
class _UserHomeTab extends StatelessWidget {
  const _UserHomeTab();

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Welcome banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.primaryGold, AppTheme.darkGold]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome,', style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54)),
                Text(user?.displayName ?? 'Participant',
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('ARE Competition Day 🏆',
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Quick Access', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: [
              _QuickCard(
                icon: Icons.chat_bubble_rounded,
                label: 'Request',
                color: AppTheme.lineFollowerColor,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReclamationScreen())),
              ),
              _QuickCard(
                icon: Icons.calendar_today_rounded,
                label: 'Day Schedule',
                color: AppTheme.primaryGold,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScheduleScreen())),
              ),
              _QuickCard(
                icon: Icons.meeting_room_rounded,
                label: 'Classrooms',
                color: AppTheme.autonomousColor,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClassroomScreen())),
              ),
              _QuickCard(
                icon: Icons.description_rounded,
                label: 'Category Rules',
                color: AppTheme.juniorColor,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryListScreen())),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Competition Categories',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...allCategories.map((cat) => _UserCategoryRow(meta: cat)),
        ],
      ),
    );
  }
}

// ─── User Info Tab ──────────────────────────────────────
class _UserInfoTab extends StatelessWidget {
  const _UserInfoTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('Competition Info',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _InfoTile(
            icon: Icons.calendar_today_rounded,
            title: '📅 Day Schedule',
            subtitle: 'Full timeline of today\'s events',
            color: AppTheme.primaryGold,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScheduleScreen())),
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.meeting_room_rounded,
            title: '🏫 Classrooms',
            subtitle: 'Find your assigned room and building',
            color: AppTheme.autonomousColor,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ClassroomScreen())),
          ),
          const SizedBox(height: 20),
          Text('Category Rules',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...allCategories.map((cat) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _InfoTile(
              icon: cat.icon,
              title: cat.title,
              subtitle: 'Rules, dimensions, scoring & maquette',
              color: cat.color,
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => CategoryDetailScreen(categoryId: cat.id, meta: cat),
              )),
            ),
          )),
        ],
      ),
    );
  }
}

// ─── Stats Tab ──────────────────────────────────────────

// ─── Account Tab ────────────────────────────────────────
// ─── New Stateful Account Tab ──────────────────────────
class _AccountTab extends StatefulWidget {
  const _AccountTab();

  @override
  State<_AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<_AccountTab> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _admins = [
    {'firstName': 'Admin', 'lastName': 'ARE', 'email': 'admin@are.tn', 'phone': '+216 71 000 001'},
    {'firstName': 'Ahmed', 'lastName': 'Ben Salah', 'email': 'ahmed@are.tn', 'phone': '+216 22 111 333'},
    {'firstName': 'Sarra', 'lastName': 'Trabelsi', 'email': 'sarra@are.tn', 'phone': '+216 55 444 666'},
    {'firstName': 'Mehdi', 'lastName': 'Zaid', 'email': 'mehdi@are.tn', 'phone': '+216 98 777 888'},
    {'firstName': 'Amira', 'lastName': 'Gharbi', 'email': 'amira@are.tn', 'phone': '+216 20 555 111'},
  ];

  List<Map<String, String>> _filteredAdmins = [];

  @override
  void initState() {
    super.initState();
    _filteredAdmins = _admins;
    _searchController.addListener(_filterAdmins);
  }

  void _filterAdmins() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredAdmins = _admins.where((admin) {
        return admin['firstName']!.toLowerCase().contains(query) ||
            admin['lastName']!.toLowerCase().contains(query) ||
            admin['email']!.toLowerCase().contains(query) ||
            admin['phone']!.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final bool isAdmin = AuthService().isAdmin; // Uses your existing logic

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          // Profile Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.cardWhite,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
              ],
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGold.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.primaryGold, width: 2),
                      ),
                      child: Icon(
                        isAdmin ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
                        size: 50, color: AppTheme.primaryGold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(Icons.verified_rounded, size: 20, color: isAdmin ? Colors.blue : AppTheme.textGrey),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(user?.displayName ?? 'User Name', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
                Text(user?.email ?? 'email@domain.com', style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textGrey)),
                const SizedBox(height: 12),
                if (isAdmin)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(color: AppTheme.primaryGold, borderRadius: BorderRadius.circular(20)),
                    child: Text('ARE ADMINISTRATOR', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.black)),
                  ),
              ],
            ),
          ),

          // Searchable Admin Directory (Only visible to Admins)
          if (isAdmin) ...[
            const SizedBox(height: 30),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Admin Directory', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search admins...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.cardWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: DataTable(
                  horizontalMargin: 12,
                  columnSpacing: 10,
                  headingRowColor: WidgetStateProperty.all(AppTheme.primaryGold.withOpacity(0.1)),
                  columns: [
                    DataColumn(label: Text('Name', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13))),
                    DataColumn(label: Text('Phone', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 13))),
                  ],
                  rows: _filteredAdmins.map((admin) {
                    return DataRow(cells: [
                      DataCell(Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${admin['firstName']} ${admin['lastName']}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12)),
                          Text(admin['email']!, style: GoogleFonts.poppins(fontSize: 10, color: AppTheme.textGrey)),
                        ],
                      )),
                      DataCell(Text(admin['phone']!, style: GoogleFonts.poppins(fontSize: 11))),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ],

          const SizedBox(height: 40),
          // Logout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
              label: Text('Log Out', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () {
                AuthService().logout();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RoleSelectionScreen()));
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Reusable Widgets ───────────────────────────────────
class _CategoryCard extends StatelessWidget {
  final CatMeta meta;
  final int count;
  final VoidCallback onTap;
  const _CategoryCard({required this.meta, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: meta.color.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: meta.color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(meta.icon, color: meta.color, size: 26),
              ),
              const Spacer(),
              Text(meta.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: meta.color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                child: Text('$count team${count == 1 ? '' : 's'}',
                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: meta.color)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: color.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 10),
            Text(label,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _UserCategoryRow extends StatelessWidget {
  final CatMeta meta;
  const _UserCategoryRow({required this.meta});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => CategoryDetailScreen(categoryId: meta.id, meta: meta),
      )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: meta.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(meta.icon, color: meta.color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(meta.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: meta.color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text('View Rules',
                  style: GoogleFonts.poppins(fontSize: 11, color: meta.color, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _InfoTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: AppTheme.textGrey)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textGrey),
          ],
        ),
      ),
    );
  }
}

// ─── Schedule Screen ─────────────────────────────────────
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Day Schedule'),
      ),
      body: const PlanTimeline(),
    );
  }
}

// ─── Category List Screen ────────────────────────────────
class CategoryListScreen extends StatelessWidget {
  const CategoryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Category Rules'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: allCategories.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) {
          final cat = allCategories[i];
          return GestureDetector(
            onTap: () => Navigator.push(ctx, MaterialPageRoute(
              builder: (_) => CategoryDetailScreen(categoryId: cat.id, meta: cat),
            )),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardWhite,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(color: cat.color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                    child: Icon(cat.icon, color: cat.color, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Text(cat.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16))),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textGrey),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


