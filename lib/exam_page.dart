import 'package:flutter/material.dart';
import 'supabase_api_service.dart';

class ExamPage extends StatefulWidget {
  const ExamPage({super.key});

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> {
  int _currentQuestionIndex = 0;
  List<Map<String, dynamic>> _examData = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchExamQuestions();
  }

  Future<void> _fetchExamQuestions() async {
    setState(() { _loading = true; });
    try {
      final api = SupabaseApiService();
      final data = await api.getExamQuestions();
      setState(() {
        _examData = data;
        _loading = false;
      });
    } catch (e) {
      setState(() { _loading = false; });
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
        child: Column(
          children: [
            const SizedBox(height: 60),
            _buildSecurityHeader(),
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
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _examData.isEmpty || _currentQuestionIndex < 0 || _currentQuestionIndex >= _examData.length
                        ? const Center(
                            child: Text(
                              'No exam questions available.',
                              style: TextStyle(fontSize: 20, color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Question ${_currentQuestionIndex + 1} of ${_examData.length}",
                                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 20),
                              Text(
                                _examData[_currentQuestionIndex]["question"] ?? '',
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                              ),
                              const SizedBox(height: 30),
                              ...((_examData[_currentQuestionIndex]["options"] as List?)?.asMap().entries.map((entry) {
                                    return _optionTile(entry.key, entry.value);
                                  }) ?? []),
                              const Spacer(),
                              _buildFooter(),
                            ],
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityHeader() {
    return const Column(
      children: [
        Icon(Icons.lock_person, color: Colors.white, size: 40),
        SizedBox(height: 10),
        Text("Secure Examination", 
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        Text("Supervised by Prof. Okon", 
          style: TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }

  Widget _optionTile(int index, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.purple.withOpacity(0.1)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          radius: 15,
          backgroundColor: const Color(0xFF4A148C),
          child: Text("${index + 1}", style: const TextStyle(color: Colors.white, fontSize: 12)),
        ),
        title: Text(text),
        onTap: () {
          // Logic for selecting answer
        },
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Exit")),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4A148C),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          onPressed: () {
            if (_currentQuestionIndex < _examData.length - 1) {
              setState(() => _currentQuestionIndex++);
            } else {
              _showResultDialog();
            }
          },
          child: Text(_currentQuestionIndex < _examData.length - 1 ? "Next" : "Submit", 
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  void _showResultDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Exam Completed"),
        content: const Text("Your score has been sent to your mentor for final approval."),
        actions: [
          TextButton(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text("Done"))
        ],
      ),
    );
  }
}