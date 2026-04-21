import 'package:flutter/material.dart' hide Badge;
import 'package:provider/provider.dart';
import '../providers/gamification_provider.dart';
import '../models/badge.dart';
import '../models/user_progress.dart';

/// Screen for browsing achievements and badges.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gamification = context.watch<GamificationProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final achievements = gamification.achievementsWithProgress;
    final earnedBadges = gamification.earnedBadges;
    final recentAchievements = gamification.recentAchievements;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements & Badges'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats overview
            _buildStatsOverview(context, gamification),
            const SizedBox(height: 24),

            // Recent unlocks
            if (recentAchievements.isNotEmpty) ...[
              Text(
                'Recent Unlocks',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: recentAchievements.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final a = recentAchievements[index];
                    return _buildRecentUnlockCard(context, a);
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],

            // All Achievements
            Text(
              'Achievements',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${achievements.where((a) => a.isCompleted).length} of ${achievements.length} completed',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 12),
            ...achievements.map((a) => _buildAchievementTile(context, a)),

            const SizedBox(height: 24),

            // All Badges
            Text(
              'Badges',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${earnedBadges.length} of ${Badges.getAll().length} earned',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 12),
            _buildBadgesGrid(context, gamification),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsOverview(
      BuildContext context, GamificationProvider gamification) {
    final colorScheme = Theme.of(context).colorScheme;
    final stats = gamification.achievementStats;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildOverviewStat(
              icon: Icons.emoji_events,
              value: '${stats['completed'] ?? 0}',
              label: 'Achievements',
              color: Colors.amber,
            ),
            Container(
              width: 1,
              height: 40,
              color: colorScheme.onSurface.withValues(alpha: 0.1),
            ),
            _buildOverviewStat(
              icon: Icons.shield,
              value: '${gamification.earnedBadges.length}',
              label: 'Badges',
              color: colorScheme.primary,
            ),
            Container(
              width: 1,
              height: 40,
              color: colorScheme.onSurface.withValues(alpha: 0.1),
            ),
            _buildOverviewStat(
              icon: Icons.star,
              value: '${stats['points'] ?? 0}',
              label: 'Points',
              color: Colors.orange,
            ),
            Container(
              width: 1,
              height: 40,
              color: colorScheme.onSurface.withValues(alpha: 0.1),
            ),
            _buildOverviewStat(
              icon: Icons.local_fire_department,
              value: '${stats['streak'] ?? 0}',
              label: 'Streak',
              color: Colors.deepOrange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewStat({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildRecentUnlockCard(
      BuildContext context, AchievementWithProgress achievement) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary.withValues(alpha: 0.1),
            colorScheme.secondary.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            achievement.achievement.icon,
            style: const TextStyle(fontSize: 28),
          ),
          const SizedBox(height: 8),
          Text(
            achievement.achievement.title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementTile(
      BuildContext context, AchievementWithProgress achievement) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSecret = achievement.achievement.isSecret && !achievement.isCompleted;
    final progress = achievement.achievement.targetValue > 0
        ? (achievement.progress.currentValue / achievement.achievement.targetValue)
            .clamp(0.0, 1.0)
        : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: achievement.isCompleted
          ? colorScheme.primaryContainer.withValues(alpha: 0.3)
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: achievement.isCompleted
                    ? Colors.amber.withValues(alpha: 0.2)
                    : colorScheme.onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  isSecret ? '❓' : achievement.achievement.icon,
                  style: TextStyle(
                    fontSize: 24,
                    color: achievement.isCompleted ? null : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isSecret ? 'Secret Achievement' : achievement.achievement.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: achievement.isCompleted
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isSecret
                        ? 'Keep playing to discover this achievement!'
                        : achievement.achievement.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Progress bar
                  if (!isSecret)
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor:
                                colorScheme.onSurface.withValues(alpha: 0.1),
                            color: achievement.isCompleted
                                ? Colors.amber
                                : colorScheme.primary,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${achievement.progress.currentValue}/${achievement.achievement.targetValue}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color:
                                colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // Points / Completed check
            if (achievement.isCompleted)
              Icon(Icons.check_circle, color: Colors.amber, size: 28)
            else
              Text(
                '+${achievement.achievement.points}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface.withValues(alpha: 0.4),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgesGrid(
      BuildContext context, GamificationProvider gamification) {
    final allBadges = Badges.getAll();
    final earnedBadgeIds =
        gamification.earnedBadges.map((b) => b.badgeId).toSet();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: allBadges.length,
      itemBuilder: (context, index) {
        final badge = allBadges[index];
        final isEarned = earnedBadgeIds.contains(badge.id);

        return _buildBadgeCard(context, badge, isEarned);
      },
    );
  }

  Widget _buildBadgeCard(BuildContext context, Badge badge, bool isEarned) {
    final colorScheme = Theme.of(context).colorScheme;
    final tierColor = _getTierColor(badge.tier);

    return Container(
      decoration: BoxDecoration(
        color: isEarned
            ? tierColor.withValues(alpha: 0.1)
            : colorScheme.onSurface.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEarned
              ? tierColor.withValues(alpha: 0.4)
              : colorScheme.onSurface.withValues(alpha: 0.1),
          width: isEarned ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            badge.icon,
            style: TextStyle(
              fontSize: 32,
              color: isEarned ? null : Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              badge.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isEarned
                    ? colorScheme.onSurface
                    : colorScheme.onSurface.withValues(alpha: 0.4),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isEarned
                  ? tierColor.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              badge.tier.name.toUpperCase(),
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: isEarned
                    ? tierColor
                    : colorScheme.onSurface.withValues(alpha: 0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getTierColor(BadgeTier tier) {
    switch (tier) {
      case BadgeTier.bronze:
        return const Color(0xFFCD7F32);
      case BadgeTier.silver:
        return const Color(0xFFC0C0C0);
      case BadgeTier.gold:
        return Colors.amber;
      case BadgeTier.platinum:
        return const Color(0xFF6C63FF);
      case BadgeTier.diamond:
        return const Color(0xFF00BCD4);
    }
  }
}
