import 'package:flutter/material.dart';

class IdeaGeneratorPage extends StatefulWidget {
  const IdeaGeneratorPage({super.key});

  @override
  State<IdeaGeneratorPage> createState() => _IdeaGeneratorPageState();
}

class _IdeaGeneratorPageState extends State<IdeaGeneratorPage> {
  // TODO: Fetch real project ideas from Supabase or an API
  Map<String, String>? _suggestedProject;

  void _getNewIdea() {
    // TODO: Implement real idea generation logic
    setState(() {
      _suggestedProject = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A148C), Color(0xFF8E24AA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 70),
            const Icon(Icons.psychology, size: 70, color: Colors.white),
            const Text(
              "Edu-MR Proposer",
              style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Bridging the skill gap with ideas",
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 30),
            
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(45),
                    topRight: Radius.circular(45),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_suggestedProject == null) ...[
                      const Icon(Icons.lightbulb_circle, size: 100, color: Color(0xFF8E24AA)),
                      const SizedBox(height: 20),
                      const Text(
                        "Ready to build something?",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        "We suggest project ideas based on current academic trends and industry needs.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                    ] else ...[
                      _buildIdeaCard(),
                    ],
                    const SizedBox(height: 50),
                    _buildButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdeaCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF4A148C).withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("SUGGESTED PROJECT", style: TextStyle(fontSize: 12, color: Color(0xFF4A148C), fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFF4A148C), borderRadius: BorderRadius.circular(10)),
                child: Text(_suggestedProject!['level']!, style: const TextStyle(color: Colors.white, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(_suggestedProject!['title']!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(_suggestedProject!['desc']!, style: const TextStyle(color: Colors.black54, height: 1.4)),
          const Divider(height: 30),
          const Text("Skills Required:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          Text(_suggestedProject!['skills']!, style: const TextStyle(color: Color(0xFF8E24AA), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4A148C),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: _getNewIdea,
        child: Text(
          _suggestedProject == null ? "Generate Project Idea" : "Suggest Another",
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}