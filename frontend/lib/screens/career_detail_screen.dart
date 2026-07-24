import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../theme.dart';

class CareerDetailScreen extends ConsumerStatefulWidget {
  final int careerId;
  const CareerDetailScreen({super.key, required this.careerId});

  @override
  ConsumerState<CareerDetailScreen> createState() => _CareerDetailScreenState();
}

class _CareerDetailScreenState extends ConsumerState<CareerDetailScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _career;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    try {
      final careers = await ref.read(apiServiceProvider).getCareers();
      final career = careers.firstWhere((c) => c['id'] == widget.careerId, orElse: () => null);
      setState(() {
        _career = career;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_career == null) return const Scaffold(body: Center(child: Text('Career not found')));

    final skills = _career!['required_skills'] as List<dynamic>? ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(_career!['name']), backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('About this Career', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(_career!['description'] ?? '', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 32),
            Text('Average Salary', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(_career!['average_salary'] ?? 'Unknown', style: const TextStyle(fontSize: 20, color: AppTheme.accentEmerald, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            Text('Required Skills', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skills.map((s) => Chip(label: Text(s['name']))).toList(),
            )
          ],
        ),
      ),
    );
  }
}
