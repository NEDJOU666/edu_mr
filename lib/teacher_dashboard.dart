import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'supabase_api_service.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  List<Map<String, dynamic>> _projects = [];
  bool _loading = true;
  String? _selectedCategory;
  final List<String> _categories = ['All', 'Cybersecurity', 'AI', 'Web', 'Design'];

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  Future<void> _fetchProjects() async {
    setState(() => _loading = true);
    try {
      final allProjects = await SupabaseApiService().getProjects();
      // Filter: assigned to student, not supervised
      final filtered = allProjects.where((p) => p['student_id'] != null && (p['supervisor_id'] == null || p['supervisor_id'] == '') && (_selectedCategory == null || _selectedCategory == 'All' || p['category'] == _selectedCategory)).toList();
      setState(() {
        _projects = filtered;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _onCategoryChanged(String? cat) {
    setState(() { _selectedCategory = cat; });
    _fetchProjects();
  }

  void _requestSupervision(Map<String, dynamic> project) async {
    // Implement your logic to send a supervision request (e.g., update project, send notification, etc.)
    // For now, just show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Supervision request sent for ${project['title'] ?? 'project'}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9C27B0),
      body: Stack(
        children: [
          // Background Gradient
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
                const Icon(Icons.school, size: 70, color: Colors.white),
                const Text("Teacher Portal", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                Consumer<UserProvider>(
                  builder: (context, userProvider, _) => Text(
                    userProvider.name,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 30),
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
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Project Discovery", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      // Category filter
                      DropdownButton<String>(
                        value: _selectedCategory ?? 'All',
                        items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                        onChanged: _onCategoryChanged,
                        isExpanded: true,
                      ),
                      const SizedBox(height: 15),
                      _loading
                          ? const Center(child: CircularProgressIndicator())
                          : _projects.isEmpty
                              ? const Center(child: Text('No projects available for supervision.'))
                              : Column(
                                  children: _projects.map((project) => Card(
                                    child: ListTile(
                                      title: Text(project['title'] ?? 'No Title'),
                                      subtitle: Text('Category: ${project['category'] ?? 'N/A'}\nStudent: ${project['student_id'] ?? 'N/A'}'),
                                      trailing: ElevatedButton(
                                        onPressed: () => _requestSupervision(project),
                                        child: const Text('Request Supervision'),
                                      ),
                                    ),
                                  )).toList(),
                                ),
                      const SizedBox(height: 30),
                      const Text("Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: BorderSide(color: Colors.grey.shade100),
                        ),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: Colors.purple[50], borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.settings, color: Color(0xFF9C27B0)),
                          ),
                          title: const Text("Account Settings", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          subtitle: const Text("Manage your profile and preferences", style: TextStyle(fontSize: 12)),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                          onTap: () {
                            Navigator.pushNamed(context, 'settings');
                          },
                        ),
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
}