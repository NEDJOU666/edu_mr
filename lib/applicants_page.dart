import 'package:flutter/material.dart';
import 'supabase_api_service.dart';

class ApplicantsPage extends StatefulWidget {
  const ApplicantsPage({super.key});

  @override
  State<ApplicantsPage> createState() => _ApplicantsPageState();
}

class _ApplicantsPageState extends State<ApplicantsPage> {
  List<Map<String, dynamic>> candidates = [];
  bool loading = true;
  String? error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final projectId = args?['id'];
    if (projectId != null) {
      _fetchApplicants(projectId);
    } else {
      _fetchAllApplicants();
    }
  }

  Future<void> _fetchApplicants(dynamic id) async {
    setState(() { loading = true; error = null; });
    try {
      final api = SupabaseApiService();
      final result = await api.getApplicantsByProjectId(id);
      setState(() {
        candidates = result;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _fetchAllApplicants() async {
    setState(() { loading = true; error = null; });
    try {
      final api = SupabaseApiService();
      // Fetch all applicants (no project filter)
      final result = await api.get('applicants');
      setState(() {
        candidates = result;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A148C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A148C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Project Applicants', style: TextStyle(color: Colors.white)),
      ),
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)],
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 60),
              const Text("Project Applicants", 
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                  ),
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : error != null
                          ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
                          : candidates.isEmpty
                              ? const Center(child: Text('No applicants yet.', style: TextStyle(color: Colors.grey)))
                              : ListView.builder(
                                  itemCount: candidates.length,
                                  itemBuilder: (context, index) {
                                    final person = candidates[index];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 15),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                      color: const Color(0xFFF3E5F5),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: Colors.purple,
                                          child: Text("${person['score'] ?? ''}", style: const TextStyle(color: Colors.white)),
                                        ),
                                        title: Text(person['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                                        subtitle: Text("Exam Score: ${person['score'] ?? ''}/10"),
                                        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                                        onTap: () => _showHireDialog(context, person['name'] ?? ''),
                                      ),
                                    );
                                  },
                                ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showHireDialog(BuildContext context, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Hire $name?"),
        content: const Text("By clicking 'Hire', the student will be notified and a workspace will be created."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Review Profile")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () => Navigator.pop(context),
            child: const Text("Hire Now", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}