import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../theme.dart';

class OnboardingWizard extends ConsumerStatefulWidget {
  const OnboardingWizard({super.key});

  @override
  ConsumerState<OnboardingWizard> createState() => _OnboardingWizardState();
}

class _OnboardingWizardState extends ConsumerState<OnboardingWizard> {
  final _pageController = PageController();
  int _currentPage = 0;
  bool _isSaving = false;

  // Step 1
  final _degreeController = TextEditingController();
  final _branchController = TextEditingController();
  final _yearController = TextEditingController();

  // Step 2
  final List<String> _availableSkills = [
    'Python', 'Java', 'C++', 'SQL', 'HTML', 'CSS', 'JavaScript',
    'Git', 'Docker', 'FastAPI', 'React', 'AWS', 'Machine Learning',
    'Data Structures', 'Cybersecurity Basics', 'Agile Management'
  ];
  final List<String> _selectedSkills = [];

  // Step 3
  final List<String> _availableCareers = [
    'Backend Developer', 'Full Stack Developer', 'AI Engineer',
    'Data Engineer', 'Cloud Engineer', 'Cybersecurity Engineer',
    'Product Manager'
  ];
  String? _selectedCareer;

  @override
  void dispose() {
    _pageController.dispose();
    _degreeController.dispose();
    _branchController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < 2) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      setState(() => _currentPage++);
    } else {
      _finish();
    }
  }

  void _back() {
    if (_currentPage > 0) {
      _pageController.previousPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      setState(() => _currentPage--);
    }
  }

  Future<void> _finish() async {
    setState(() => _isSaving = true);
    final data = {
      'degree': _degreeController.text,
      'branch': _branchController.text,
      'year': _yearController.text,
      'skills': _selectedSkills,
      'career_goal': _selectedCareer,
    };
    await ref.read(authProvider.notifier).updateProfile(data);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_buildStep1(), _buildStep2(), _buildStep3()];
    final titles = ['Personal Info', 'Your Skills', 'Career Goal'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentPage]),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: List.generate(3, (i) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: i <= _currentPage
                            ? AppTheme.primaryPurple
                            : AppTheme.surfaceLight,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Step ${_currentPage + 1} of 3',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),

            // Page content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: pages,
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        onPressed: _back,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: AppTheme.surfaceLight),
                          minimumSize: const Size(0, 50),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _next,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              _currentPage == 2 ? 'Finish & Start' : 'Next',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tell us about yourself',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text('This helps us personalize your roadmap.',
              style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 28),
          TextField(
            controller: _degreeController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Degree (e.g. B.Tech)',
              prefixIcon: Icon(Icons.school_outlined),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _branchController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Branch (e.g. Computer Science)',
              prefixIcon: Icon(Icons.code_outlined),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _yearController,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Current Year (e.g. 3rd Year)',
              prefixIcon: Icon(Icons.calendar_today_outlined),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What do you already know?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            '${_selectedSkills.length} selected',
            style: const TextStyle(color: AppTheme.accentEmerald),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: _availableSkills.map((skill) {
              final isSelected = _selectedSkills.contains(skill);
              return FilterChip(
                label: Text(skill),
                selected: isSelected,
                selectedColor: AppTheme.primaryIndigo.withOpacity(0.5),
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 13,
                ),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedSkills.add(skill);
                    } else {
                      _selectedSkills.remove(skill);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Where do you want to go?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text('Pick your target career path.',
              style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 24),
          ..._availableCareers.map((career) {
            final isSelected = _selectedCareer == career;
            return GestureDetector(
              onTap: () => setState(() => _selectedCareer = career),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryIndigo.withOpacity(0.3)
                      : AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryPurple
                        : AppTheme.surfaceLight,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: isSelected
                          ? AppTheme.primaryPurple
                          : Colors.white38,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        career,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected ? Colors.white : Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
