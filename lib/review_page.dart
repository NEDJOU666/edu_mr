
import 'package:flutter/material.dart';
import 'supabase_api_service.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  double _gradeValue = 75.0;
  final TextEditingController _feedbackController = TextEditingController();
  bool loading = true;
  String? error;
  Map<String, dynamic>? reviewData;
  String? projectId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    projectId = args?['id'];
    if (projectId != null) {
      _fetchReviewData(projectId!);
    } else {
      setState(() {
        loading = false;
        error = 'No project ID provided.';
      });
    }
  }

  Future<void> _fetchReviewData(String id) async {
    setState(() { loading = true; error = null; });
    try {
      final api = SupabaseApiService();
      final result = await api.getReviewsByProjectId(id);
      setState(() {
        reviewData = result.isNotEmpty ? result.first : null;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _submitReview() async {
    if (projectId == null) return;
    setState(() { loading = true; });
    try {
      final api = SupabaseApiService();
      final body = {
        'grade': _gradeValue.round(),
        'feedback': _feedbackController.text,
      };
      await api.addReview(projectId, body);
      setState(() { loading = false; });
      _showCompletionDialog();
    } catch (e) {
      setState(() { loading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit review: $e')),
      );
    }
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
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
                : Column(
                    children: [
                      const SizedBox(height: 60),
                      _buildHeader(),
                      const SizedBox(height: 20),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(30),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(40),
                              topRight: Radius.circular(40),
                            ),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Project Submission", 
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
                                const SizedBox(height: 10),
                                _projectSummaryCard(),
                                const SizedBox(height: 30),
                                Text("Grade: ${_gradeValue.round()}%", 
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                Slider(
                                  value: _gradeValue,
                                  min: 0,
                                  max: 100,
                                  activeColor: const Color(0xFF4A148C),
                                  inactiveColor: Colors.purple[50],
                                  onChanged: (value) => setState(() => _gradeValue = value),
                                ),
                                const SizedBox(height: 20),
                                const Text("Mentor Feedback", 
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _feedbackController,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    hintText: "Enter your evaluation here...",
                                    filled: true,
                                    fillColor: Colors.grey[100],
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                                  ),
                                ),
                                const SizedBox(height: 40),
                                _buildSubmitButton(),
                              ],
                            ),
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
        Icon(Icons.assignment_turned_in, color: Colors.white, size: 50),
        SizedBox(height: 10),
        Text("Final Evaluation", 
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        Text("Bridging the Gap to Industry", style: TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }

  Widget _projectSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Team Alpha", style: TextStyle(fontWeight: FontWeight.bold)),
              Icon(Icons.link, color: Color(0xFF4A148C), size: 18),
            ],
          ),
          Divider(),
          Text("Project: Eco-Tracker (Backend + Frontend)", 
            style: TextStyle(fontSize: 13, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4A148C),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: _submitReview,
        child: const Text("Approve & Release Payment", 
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Evaluation Complete"),
        content: const Text("The grade has been recorded and the company payment has been released to the students' wallets."),
        actions: [
          TextButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), 
            child: const Text("Return to Dashboard")
          ),
        ],
      ),
    );
  }
}