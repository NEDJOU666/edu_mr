import 'package:flutter/material.dart';
import 'app_routes.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'supabase_api_service.dart';

class CompanyDashboard extends StatefulWidget {
  const CompanyDashboard({super.key});

  @override
  State<CompanyDashboard> createState() => _CompanyDashboardState();
}

class _CompanyDashboardState extends State<CompanyDashboard> {
  List<Map<String, dynamic>> _projects = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  Future<void> _fetchProjects() async {
    setState(() => _loading = true);
    try {
      final projects = await SupabaseApiService().getProjects();
      setState(() {
        _projects = projects;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      // Optionally show error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9C27B0),
      body: Stack(
        children: [
          // 1. Background Gradient
          Container(
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF9C27B0), Color(0xFFE1BEE7)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 60),
                const Icon(Icons.business_center, size: 70, color: Colors.white),
                const Text("Partner Portal", 
                  style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                Consumer<UserProvider>(
                  builder: (context, userProvider, _) => Text(
                    userProvider.name,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 30),
                
                // 2. Floating White Card
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.75,
                  ),
                  padding: const EdgeInsets.all(25),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40), 
                      topRight: Radius.circular(40)
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- STATISTICS SECTION (Visual Wow Factor) ---
                      const Text("Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          _buildStatCard("Active Gigs", _loading ? "..." : _projects.length.toString(), Colors.orange),
                          const SizedBox(width: 15),
                          _buildStatCard("New Apps", "12", Colors.blue),
                        ],
                      ),
                      
                      const SizedBox(height: 30),

                      // Show real gigs/projects
                      if (_loading)
                        const Center(child: CircularProgressIndicator())
                      else if (_projects.isEmpty)
                        const Center(child: Text("No active gigs found."))
                      else
                        Column(
                          children: _projects.map((project) => Card(
                            child: ListTile(
                              title: Text(project['title'] ?? 'No Title'),
                              subtitle: Text(project['description'] ?? ''),
                            ),
                          )).toList(),
                        ),

                      // --- MAIN ACTIONS (Functional Features) ---
                      const Text("Management", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      
                      _companyActionTile(
                        context, 
                        "Post a New Gig", 
                        "Create a project for students", 
                        Icons.add_circle_outline, 
                        AppRoutes.createGig
                      ),
                      
                      _companyActionTile(
                        context, 
                        "Review Applicants", 
                        "12 students waiting for review", 
                        Icons.people_outline, 
                        AppRoutes.applicants
                      ),
                      
                      _companyActionTile(
                        context, 
                        "Active Workspaces", 
                        "Monitor student progress", 
                        Icons.computer, 
                        AppRoutes.workspace
                      ),

                      _companyActionTile(
                        context, 
                        "Payments & Billing", 
                        "View invoices and history", 
                        Icons.account_balance_wallet_outlined, 
                        AppRoutes.wallet
                      ),
                      
                      const SizedBox(height: 20),

                      // --- SETTINGS SECTION ---
                      const Text("Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      
                      _companyActionTile(
                        context, 
                        "Company Settings", 
                        "Manage company profile and preferences", 
                        Icons.settings, 
                        '/settings' // Use string route or add a valid route if needed
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper for Statistics
  Widget _buildStatCard(String label, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(count, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  // Helper for functional tiles
  Widget _companyActionTile(BuildContext context, String title, String subtitle, IconData icon, String route) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15), 
        side: BorderSide(color: Colors.grey.shade100)
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.purple[50], borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: const Color(0xFF9C27B0)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: () {
          print("Navigating to $route"); // Debugging
          Navigator.pushNamed(context, route);
        },
      ),
    );
  }
}