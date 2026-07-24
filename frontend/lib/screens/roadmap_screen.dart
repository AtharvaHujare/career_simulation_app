import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../theme.dart';
import '../../api_config.dart';

class RoadmapScreen extends ConsumerStatefulWidget {
  const RoadmapScreen({super.key});

  @override
  ConsumerState<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends ConsumerState<RoadmapScreen> {
  bool _isLoading = true;
  bool _isGenerating = false;
  Map<String, dynamic>? _roadmapJson;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchRoadmap();
  }

  Future<void> _fetchRoadmap() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final rm = await ref.read(apiServiceProvider).getRoadmap();
      // Backend returns { id, user_id, career_id, roadmap_json: { "Month 1": "...", ... } }
      final json = rm['roadmap_json'];
      setState(() {
        _roadmapJson = json is Map<String, dynamic> ? json : null;
        _isLoading = false;
      });
    } catch (e) {
      // 404 means no roadmap yet — that's fine
      setState(() {
        _roadmapJson = null;
        _isLoading = false;
      });
    }
  }

  Future<void> _generateRoadmap() async {
    setState(() { _isGenerating = true; _errorMessage = null; });
    try {
      final rm = await ref.read(apiServiceProvider).generateRoadmap();
      final json = rm['roadmap_json'];
      setState(() {
        _roadmapJson = json is Map<String, dynamic> ? json : null;
        _isGenerating = false;
      });
      if (_roadmapJson == null) {
        setState(() => _errorMessage = 'Roadmap generated but format was unexpected. Please try again.');
      }
    } catch (e) {
      setState(() {
        _isGenerating = false;
        _errorMessage = 'Failed to generate roadmap: $e';
      });
    }
  }

  Future<void> _downloadPdf() async {
    final token = ref.read(storageServiceProvider).getToken();
    final url = Uri.parse('${ApiConfig.baseUrl}/roadmap/pdf?token=$token');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My AI Roadmap'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_roadmapJson != null)
            IconButton(icon: const Icon(Icons.picture_as_pdf), onPressed: _downloadPdf),
          if (_roadmapJson != null)
            IconButton(
              icon: _isGenerating
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.refresh),
              onPressed: _isGenerating ? null : _generateRoadmap,
              tooltip: 'Regenerate Roadmap',
            ),
        ],
      ),
      body: _roadmapJson == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.map_outlined, size: 80, color: Colors.white30),
                    const SizedBox(height: 24),
                    const Text(
                      'No roadmap yet.',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Make sure your career goal is set in your profile, then generate your AI-powered roadmap.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent), textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: _isGenerating ? null : _generateRoadmap,
                      icon: _isGenerating
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(_isGenerating ? 'Generating with AI...' : 'Generate AI Roadmap'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPurple,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _fetchRoadmap,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryPurple.withOpacity(0.3), AppTheme.primaryIndigo.withOpacity(0.3)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.5)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Colors.amber),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your personalized 6-month AI career roadmap',
                            style: TextStyle(fontSize: 15, color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Month cards
                  ..._roadmapJson!.entries.toList().asMap().entries.map((entry) {
                    final idx = entry.key;
                    final month = entry.value.key;
                    final description = entry.value.value.toString();
                    final colors = [
                      AppTheme.primaryPurple,
                      AppTheme.primaryIndigo,
                      AppTheme.accentEmerald,
                      Colors.orange,
                      Colors.pinkAccent,
                      Colors.tealAccent,
                    ];
                    final color = colors[idx % colors.length];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Month indicator
                          Column(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: color, width: 2),
                                ),
                                child: Center(
                                  child: Text(
                                    '${idx + 1}',
                                    style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                              ),
                              if (idx < _roadmapJson!.length - 1)
                                Container(
                                  width: 2,
                                  height: 40,
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  color: color.withOpacity(0.3),
                                ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          // Content
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceDark,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: color.withOpacity(0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    month,
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    description,
                                    style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xDEFFFFFF)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
