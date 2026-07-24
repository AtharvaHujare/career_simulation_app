import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _analysis;

  @override
  void initState() {
    super.initState();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    setState(() => _isLoading = true);
    final profile = ref.read(authProvider).profile;
    if (profile == null || profile['career_goal'] == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final careers = await ref.read(apiServiceProvider).getCareers();
      final career = careers.firstWhere(
          (c) => c['name'] == profile['career_goal'],
          orElse: () => null);
      if (career != null) {
        final analysis =
            await ref.read(apiServiceProvider).getCareerAnalysis(career['id']);
        setState(() {
          _analysis = analysis;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(authProvider).profile;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final goal = profile?['career_goal'] ?? 'Set a Career Goal';
    final readiness = _analysis?['readiness_score'] ?? 0;
    final progress = _analysis?['progress_percentage'] ?? 0;
    final missingSkills =
        List<String>.from(_analysis?['missing_skills'] ?? []);
    final nextSkill = _analysis?['recommended_next_skill'] ?? 'None';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadAnalysis,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Goal Card
              _GoalCard(goal: goal),
              const SizedBox(height: 16),

              // Stats Row — stacks into 2 columns always, no overflow
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Readiness',
                      value: '$readiness',
                      unit: '/ 100',
                      color: AppTheme.primaryPurple,
                      icon: Icons.military_tech_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'Skill Progress',
                      value: '$progress',
                      unit: '%',
                      color: AppTheme.primaryIndigo,
                      icon: Icons.trending_up_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Progress bar
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Overall Progress',
                              style: TextStyle(color: Colors.white70)),
                          Text('$progress%',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.accentEmerald)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (progress as num).toDouble() / 100,
                          minHeight: 10,
                          backgroundColor: AppTheme.surfaceLight,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.accentEmerald),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Next Skill Card
              Card(
                color: AppTheme.primaryIndigo.withOpacity(0.15),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.yellow.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.bolt, color: Colors.yellow),
                  ),
                  title: const Text('Next Recommended Skill',
                      style: TextStyle(fontSize: 12, color: Colors.white54)),
                  subtitle: Text(
                    nextSkill,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Missing Skills
              if (missingSkills.isNotEmpty) ...[
                Text('Skills to Learn',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                ...missingSkills
                    .map((s) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            dense: true,
                            leading: const Icon(Icons.circle_outlined,
                                color: Colors.white38, size: 18),
                            title: Text(s,
                                style: const TextStyle(fontSize: 15)),
                          ),
                        ))
                    .toList(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final String goal;
  const _GoalCard({required this.goal});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryPurple.withOpacity(0.4),
            AppTheme.primaryIndigo.withOpacity(0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🎯 Career Goal',
              style: TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 6),
          Text(
            goal,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.accentEmerald,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.2), Colors.transparent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(value,
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: color)),
                const SizedBox(width: 2),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(unit,
                      style:
                          const TextStyle(fontSize: 12, color: Colors.white54)),
                ),
              ],
            ),
            Text(title,
                style:
                    const TextStyle(fontSize: 11, color: Colors.white54)),
          ],
        ),
      ),
    );
  }
}
