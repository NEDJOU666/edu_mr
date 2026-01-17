import 'package:flutter/material.dart';

class TeamCollaborationPage extends StatelessWidget {
  const TeamCollaborationPage({super.key});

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
            const SizedBox(height: 60),
            _buildHeader(),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Project Matchmaking", 
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
                    const SizedBox(height: 10),
                    const Text("Find partners with the skills you lack.", 
                      style: TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 20),
                    
                    // Action Buttons
                    Row(
                      children: [
                        _actionBtn(Icons.add_circle, "Post My Idea", Colors.purple),
                        const SizedBox(width: 15),
                        _actionBtn(Icons.search, "Join a Team", Colors.blue),
                      ],
                    ),
                    
                    const SizedBox(height: 30),
                    const Text("Trending Collaborations", 
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    
                    // THE LIST OF STUDENTS SEEKING PARTNERS
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          _collabCard(
                            "FinTech App", 
                            "I have Backend (Node.js), need Frontend (Flutter Expert).",
                            "High",
                          ),
                          _collabCard(
                            "AI Health Bot", 
                            "I have UI/UX skills, need a Python/ML developer.",
                            "Medium",
                          ),
                          _collabCard(
                            "Smart Campus Map", 
                            "I have the idea, need full-stack help!",
                            "Urgent",
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      children: [
        Icon(Icons.handshake_outlined, color: Colors.white, size: 50),
        SizedBox(height: 10),
        Text("Global Collaboration", 
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 5),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _collabCard(String title, String need, String priority) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              _priorityBadge(priority),
            ],
          ),
          const SizedBox(height: 10),
          Text(need, style: const TextStyle(color: Colors.black87, fontSize: 13)),
          const SizedBox(height: 15),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 14, color: Colors.purple),
              const SizedBox(width: 5),
              const Text("Posted by Amaka", style: TextStyle(fontSize: 12, color: Colors.grey)),
              const Spacer(),
              TextButton(
                onPressed: () {}, // Link to ChatPage
                child: const Text("Message & Join", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _priorityBadge(String p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: p == "Urgent" ? Colors.red[50] : Colors.purple[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(p, style: TextStyle(color: p == "Urgent" ? Colors.red : Colors.purple, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}