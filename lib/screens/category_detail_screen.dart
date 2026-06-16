import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../data/categories_info.dart';
import 'home_screen.dart';
import 'pdf_viewer_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class CategoryDetailScreen extends StatelessWidget {
  final String categoryId;
  final CatMeta meta;

  const CategoryDetailScreen({
    super.key,
    required this.categoryId,
    required this.meta,
  });

  @override
  Widget build(BuildContext context) {
    CategoryDescription? info;
    try {
      info = categoriesInfo.firstWhere((c) => c.id == categoryId);
    } catch (_) {
      info = null;
    }

    if (info == null) {
      return Scaffold(
        appBar: AppBar(title: Text(meta.title)),
        body: const Center(child: Text('Category info not found.')),
      );
    }

    final color = meta.color;

    return Scaffold(
      backgroundColor: AppTheme.bgBeige,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: color,
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 60),
                    Container(
                      width: 58, height: 58,
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle),
                      child: Icon(meta.icon, color: Colors.white, size: 30),
                    ),
                    const SizedBox(height: 10),
                    Text(info.name,
                        style: GoogleFonts.poppins(
                            fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text('Competition Rules & Specifications',
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Overview}
                  _Section(
                    icon: '📖',
                    title: 'Overview',
                    color: color,
                    child: Text(info.overview,
                        style: GoogleFonts.poppins(
                            fontSize: 14, height: 1.6, color: AppTheme.textDark)),
                  ),
                  const SizedBox(height: 14),

                  // Maquette
                  _Section(
                    icon: '🗺️',
                    title: 'Arena / Maquette',
                    color: color,
                    child: Text(info.maquette,
                        style: GoogleFonts.poppins(
                            fontSize: 14, height: 1.6, color: AppTheme.textDark)),
                  ),
                  const SizedBox(height: 14),

                  // Dimensions
                  _Section(
                    icon: '📐',
                    title: 'Robot Specifications',
                    color: color,
                    child: Column(
                      children: info.dimensions.entries.map((e) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: color.withOpacity(0.15)),
                          ),
                          child: Row(
                            children: [
                              Text(e.key,
                                  style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: AppTheme.textGrey,
                                      fontWeight: FontWeight.w500)),
                              const Spacer(),
                              Text(e.value,
                                  style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: color)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Rules
                  _Section(
                    icon: '📋',
                    title: 'Rules',
                    color: color,
                    child: Column(
                      children: info.rules.asMap().entries.map((e) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 24, height: 24,
                                decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle),
                                child: Center(
                                  child: Text('${e.key + 1}',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(e.value,
                                    style: GoogleFonts.poppins(
                                        fontSize: 13, height: 1.5)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 14),
                  _Section(
                    icon: '📄',
                    title: 'Official Document',
                    color: color,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        if (Theme.of(context).platform == TargetPlatform.iOS ||
                            Theme.of(context).platform == TargetPlatform.android) {
                          // MOBILE: Push to your PDF Viewer Screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PDFViewerScreen(
                                title: '${info!.name} Rules',
                                path: 'CDC-JUNIOR.pdf',
                              ),
                            ),
                          );
                        } else {
                          // CHROME / WEB: Open in a new tab
                          // Note: Web assets are served from the 'assets/' folder
                          final String webPath = 'assets/CDC-JUNIOR.pdf';
                          try {
                            await launchUrl(Uri.parse(webPath), mode: LaunchMode.externalApplication);
                          } catch (e) {
                            debugPrint('Could not launch $webPath');
                          }
                        }
                      },
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text('Open PDF Guide'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 45),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Penalties
                  _Section(
                    icon: '⚠️',
                    title: 'Penalties',
                    color: Colors.orange,
                    child: Column(
                      children: info.penalties.map((p) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.warning_amber_rounded,
                                  size: 16, color: Colors.orange),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(p,
                                    style: GoogleFonts.poppins(
                                        fontSize: 13, height: 1.5)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Scoring
                  _Section(
                    icon: '🏆',
                    title: 'Scoring System',
                    color: color,
                    child: Text(info.scoring,
                        style: GoogleFonts.poppins(
                            fontSize: 14, height: 1.6, color: AppTheme.textDark)),
                  ),
                  if (info.pdfPath != null) ...[
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PDFViewerScreen(
                              title: '${info!.name} Rules',
                              path: info.pdfPath!,
                            ),
                          ),
                        );
                      },
                  ),
                  ],
                  const SizedBox(height: 14),

                  // Summary row
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryChip(
                          icon: Icons.refresh_rounded,
                          label: 'Rounds',
                          value: '${info.rounds}',
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryChip(
                          icon: Icons.meeting_room_rounded,
                          label: 'Location',
                          value: info.classrooms,
                          color: color,
                        ),
                      ),
                    ],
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
}

// ─── Reusable Widgets ────────────────────────────────────

class _Section extends StatelessWidget {
  final String icon;
  final String title;
  final Color color;
  final Widget child;

  const _Section({
    required this.icon,
    required this.title,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(title,
                  style: GoogleFonts.poppins(
                      fontSize: 15, fontWeight: FontWeight.w700, color: color)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(label,
              style: GoogleFonts.poppins(fontSize: 11, color: AppTheme.textGrey)),
          const SizedBox(height: 2),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.w700, color: color),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
