import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<_OnboardData> _pages = [
    _OnboardData(
      icon: Icons.school,
      title: 'Welcome to EDU-MR',
      desc: 'Your platform for collaborative learning and project management.'
    ),
    _OnboardData(
      icon: Icons.group,
      title: 'Team Collaboration',
      desc: 'Work together with your team to achieve your goals.'
    ),
    _OnboardData(
      icon: Icons.workspace_premium,
      title: 'Marketplace',
      desc: 'Find and join exciting projects and gigs.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A148C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Onboarding', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, i) => _OnboardScreen(data: _pages[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) => _dot(i)),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _currentPage == _pages.length - 1
                      ? () => Navigator.pushReplacementNamed(context, '/')
                      : () => _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                  child: Text(_currentPage == _pages.length - 1 ? 'Get Started' : 'Next'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(int i) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: i == _currentPage ? Colors.purple : Colors.purple[100],
          shape: BoxShape.circle,
        ),
      );
}

class _OnboardData {
  final IconData icon;
  final String title;
  final String desc;
  const _OnboardData({required this.icon, required this.title, required this.desc});
}

class _OnboardScreen extends StatelessWidget {
  final _OnboardData data;
  const _OnboardScreen({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(data.icon, size: 100, color: Colors.purple),
          const SizedBox(height: 40),
          Text(data.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Text(data.desc.tr(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, color: Colors.black54)),
        ],
      ),
    );
  }
}
