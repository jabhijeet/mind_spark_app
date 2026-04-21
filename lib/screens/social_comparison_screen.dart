import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/social_comparison_provider.dart';
import '../models/social_comparison.dart';
import '../widgets/stat_cards.dart';

/// Screen for anonymous score sharing and social comparison.
class SocialComparisonScreen extends StatefulWidget {
  const SocialComparisonScreen({super.key});

  @override
  State<SocialComparisonScreen> createState() => _SocialComparisonScreenState();
}

class _SocialComparisonScreenState extends State<SocialComparisonScreen> {
  final List<String> _difficultyFilters = ['All', 'easy', 'medium', 'hard'];
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadComparisons();
    });
  }

  Future<void> _loadComparisons() async {
    final provider = context.read<SocialComparisonProvider>();
    final difficulty = _selectedFilter == 'All' ? null : _selectedFilter;
    await provider.loadComparisons(difficulty: difficulty);
  }

  Future<void> _showNicknameDialog() async {
    final provider = context.read<SocialComparisonProvider>();
    final currentNickname = provider.userNickname ?? '';
    
    final TextEditingController controller = TextEditingController(
      text: currentNickname,
    );
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Nickname'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter a nickname (optional)',
            border: OutlineInputBorder(),
          ),
          maxLength: 20,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await provider.setNickname(controller.text.trim());
              }
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Score Comparison'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: _showNicknameDialog,
            tooltip: 'Set Nickname',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadComparisons,
        child: Consumer<SocialComparisonProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                // Filter chips
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Wrap(
                    spacing: 8,
                    children: _difficultyFilters.map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return FilterChip(
                        label: Text(
                          filter == 'All' ? 'All Difficulties' : filter,
                          style: TextStyle(
                            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedFilter = filter);
                            _loadComparisons();
                          }
                        },
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        selectedColor: colorScheme.primary,
                        checkmarkColor: colorScheme.onPrimary,
                      );
                    }).toList(),
                  ),
                ),

                // Statistics card
                _buildStatisticsCard(provider),

                // Leaderboard title
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Leaderboard',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${provider.comparisons.length} participants',
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),

                // Leaderboard list
                Expanded(
                  child: provider.comparisons.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.leaderboard,
                                size: 64,
                                color: colorScheme.onSurface.withValues(alpha: 0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No scores to compare yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Complete a quiz to see how you compare!',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: colorScheme.onSurface.withValues(alpha: 0.4),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: provider.comparisons.length,
                          itemBuilder: (context, index) {
                            final comparison = provider.comparisons[index];
                            final isCurrentUser = index == 0; // Assuming first is current user
                            
                            return _buildLeaderboardItem(
                              comparison,
                              index + 1,
                              isCurrentUser,
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Build statistics card.
  Widget _buildStatisticsCard(SocialComparisonProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;

    return FutureBuilder(
      future: provider.getStatistics(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox();
        }

        final stats = snapshot.data!;
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Community Statistics',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Stats grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.5,
                  children: [
                    StatRowCard(
                      title: 'Average Score',
                      value: stats.formattedAverageScore,
                      icon: Icons.assessment,
                      color: colorScheme.primary,
                    ),
                    StatRowCard(
                      title: 'Median Score',
                      value: stats.formattedMedianScore,
                      icon: Icons.mediation,
                      color: colorScheme.secondary,
                    ),
                    StatRowCard(
                      title: 'Top 10%',
                      value: stats.formattedTop10Percentile,
                      icon: Icons.emoji_events,
                      color: colorScheme.tertiary,
                    ),
                    StatRowCard(
                      title: 'Participants',
                      value: '${stats.totalParticipants}',
                      icon: Icons.people,
                      color: colorScheme.primary.withValues(alpha: 0.7),
                    ),
                  ],
                ),
                
                // Difficulty distribution
                if (stats.difficultyDistribution.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'By Difficulty',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: stats.difficultyDistribution.entries.map((entry) {
                      final avgScore = stats.averageScoreByDifficulty[entry.key] ?? 0.0;
                      return Chip(
                        label: Text(
                          '${entry.key}: ${(avgScore * 100).toStringAsFixed(1)}%',
                        ),
                        backgroundColor: _getDifficultyColor(entry.key),
                        labelStyle: TextStyle(color: colorScheme.onPrimary),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// Build leaderboard item.
  Widget _buildLeaderboardItem(
    SocialComparison comparison,
    int rank,
    bool isCurrentUser,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: isCurrentUser ? 4 : 2,
      color: isCurrentUser ? colorScheme.primary.withValues(alpha: 0.05) : null,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Rank
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _getRankColor(rank),
                shape: BoxShape.circle,
              ),
              child: Text(
                '$rank',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: rank <= 3 ? colorScheme.onPrimary : colorScheme.onSurface,
                ),
              ),
            ),
            
            const SizedBox(width: 12),
            
            // User info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        comparison.displayName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isCurrentUser ? colorScheme.primary : colorScheme.onSurface,
                        ),
                      ),
                      if (isCurrentUser) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'You',
                            style: TextStyle(
                              fontSize: 10,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Chip(
                        label: Text(
                          comparison.difficulty,
                          style: const TextStyle(fontSize: 10),
                        ),
                        backgroundColor: _getDifficultyColor(comparison.difficulty),
                        labelStyle: TextStyle(color: colorScheme.onPrimary),
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        comparison.formattedScore,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'IQ: ${comparison.iqScore}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Performance indicator
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: SocialComparison.getPerformanceColor(
                      comparison.performanceCategory,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    comparison.performanceCategory,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SocialComparison.getPerformanceColor(
                        comparison.performanceCategory,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${comparison.formattedAccuracy} accuracy',
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Get color for rank.
  Color _getRankColor(int rank) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (rank) {
      case 1:
        return colorScheme.tertiary;
      case 2:
        return colorScheme.onSurface.withValues(alpha: 0.4);
      case 3:
        return colorScheme.error.withValues(alpha: 0.7);
      default:
        return colorScheme.onSurface.withValues(alpha: 0.15);
    }
  }

  /// Get color for difficulty.
  Color _getDifficultyColor(String difficulty) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return colorScheme.secondary;
      case 'medium':
        return colorScheme.tertiary;
      case 'hard':
        return colorScheme.error;
      default:
        return colorScheme.onSurface.withValues(alpha: 0.3);
    }
  }
}