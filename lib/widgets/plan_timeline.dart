import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/competition_plan.dart';
import '../theme/app_theme.dart';

class PlanTimeline extends StatelessWidget {
  const PlanTimeline({super.key});

  Color _typeColor(String type) {
    switch (type) {
      case 'competition':
        return AppTheme.lineFollowerColor;
      case 'ceremony':
        return AppTheme.primaryGold;
      case 'meal':
        return AppTheme.autonomousColor;
      default:
        return AppTheme.textGrey;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'competition':
        return Icons.emoji_events_rounded;
      case 'ceremony':
        return Icons.celebration_rounded;
      case 'meal':
        return Icons.restaurant_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'competition':
        return 'Competition';
      case 'ceremony':
        return 'Ceremony';
      case 'meal':
        return 'Break';
      default:
        return 'Organization';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: competitionPlan.length,
      itemBuilder: (context, index) {
        final entry = competitionPlan[index];
        final color = _typeColor(entry.type);
        final isLast = index == competitionPlan.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline line
              SizedBox(
                width: 60,
                child: Column(
                  children: [
                    Text(
                      entry.time,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.bgBeige, width: 2),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: color.withOpacity(0.25),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Event card
              Expanded(
                child: Container(
                  margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(_typeIcon(entry.type),
                                    color: color, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  _typeLabel(entry.type),
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.event,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.details,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppTheme.textGrey,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
