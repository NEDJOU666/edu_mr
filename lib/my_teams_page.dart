import 'package:flutter/material.dart';

class MyTeamsPage extends StatelessWidget {
  const MyTeamsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFE),
      appBar: AppBar(
        title: const Text("Collaboration Hub", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF9C27B0)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- MY TEAMS SECTION ---
            const Text("My Active Teams", 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            // TODO: Fetch and display real teams from Supabase
            const Center(child: Text('No teams found. Join or create a team!')),
            const SizedBox(height: 30),
            
            // --- BADGES SECTION ---
            const Text("Team Achievements", 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            _buildBadgeRow(),
          ],
        ),
      ),
      // PURPLE FLOATING BUTTON FROM SLIDE 4
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF9C27B0),
        child: const Icon(Icons.group_add, color: Colors.white),
        onPressed: () {}, 
      ),
    );
  }

  // FIXED: Changed from variable to a proper method


  Widget _buildBadgeRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _badgeIcon(Icons.speed, "Fast Finish"),
        _badgeIcon(Icons.star, "Top Rated"),
        _badgeIcon(Icons.workspace_premium, "Verified"),
        _badgeIcon(Icons.auto_awesome, "Innovator"),
      ],
    );
  }

  // FIXED: Helper method for Badges
  Widget _badgeIcon(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: const Color(0xFFF3E5F5), 
          child: Icon(icon, color: const Color(0xFF9C27B0), size: 22)),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}