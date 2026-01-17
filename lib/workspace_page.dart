import 'package:flutter/material.dart';
import 'supabase_api_service.dart';

class WorkspacePage extends StatefulWidget {
  const WorkspacePage({super.key});

  @override
  State<WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends State<WorkspacePage> {
  final TextEditingController _linkController = TextEditingController();
  double _progress = 0.0;
  List<Map<String, dynamic>> milestones = [];
  bool loading = true;
  String? error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final workspaceId = args?['id'];
    if (workspaceId != null) {
      _fetchWorkspace(workspaceId);
    } else {
      setState(() {
        loading = false;
        error = 'No workspace ID provided.';
      });
    }
  }

  Future<void> _fetchWorkspace(dynamic id) async {
    setState(() { loading = true; error = null; });
    try {
      final api = SupabaseApiService();
      final result = await api.getWorkspaceById(id);
      setState(() {
        _progress = (result?['progress'] ?? 0.0).toDouble();
        milestones = (result?['milestones'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A148C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Workspace', style: TextStyle(color: Colors.white)),
      ),
      backgroundColor: const Color(0xFF9C27B0),
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4A148C), Color(0xFF9C27B0)],
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
              ),
            ),
          ),
          loading
              ? const Center(child: CircularProgressIndicator())
              : error != null
                  ? Center(child: Text(error!, style: const TextStyle(color: Colors.white)))
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 60),
                          _buildWorkspaceHeader(),
                          const SizedBox(height: 30),
                          Container(
                            width: double.infinity,
                            constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height * 0.8),
                            padding: const EdgeInsets.all(25),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildProgressCard(),
                                const SizedBox(height: 30),
                                const Text("Project Milestones", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 15),
                                if (milestones.isEmpty)
                                  const Center(child: Text('No milestones yet.', style: TextStyle(color: Colors.grey)))
                                else
                                  ...milestones.map((m) => _milestoneTile(m['title'] ?? '', m['status'] ?? '', m['isDone'] ?? false)),
                                const SizedBox(height: 30),
                                const Text("Submit Work", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _linkController,
                                  decoration: InputDecoration(
                                    hintText: "Paste GitHub or Drive Link",
                                    filled: true,
                                    fillColor: Colors.grey[100],
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons.send, color: Colors.purple),
                                      onPressed: _submitLink,
                                    ),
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

  Widget _buildWorkspaceHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
          const Text("Active Workspace", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.forum, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Project Completion", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("${(_progress * 100).toInt()}%", style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 15),
          LinearProgressIndicator(
            value: _progress,
            backgroundColor: Colors.white,
            color: Colors.purple,
            minHeight: 10,
          ),
        ],
      ),
    );
  }

  Widget _milestoneTile(String title, String status, bool isDone) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, color: isDone ? Colors.green : Colors.grey),
      title: Text(title, style: TextStyle(fontWeight: isDone ? FontWeight.normal : FontWeight.bold)),
      trailing: Text(status, style: TextStyle(color: isDone ? Colors.green : Colors.orange, fontSize: 12)),
    );
  }

  void _submitLink() {
    if (_linkController.text.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Link shared with Company Manager")),
      );
      _linkController.clear();
    }
  }
}