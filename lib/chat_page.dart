
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'supabase_api_service.dart';


class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  List<Map<String, String>> _messages = [];
  bool loading = true;
  String? error;
  String? workspaceId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    workspaceId = args?['id'];
    if (workspaceId != null) {
      _fetchMessages(workspaceId!);
    } else {
      setState(() {
        loading = false;
        error = 'No workspace ID provided.';
      });
    }
  }

  Future<void> _fetchMessages(String id) async {
    setState(() { loading = true; error = null; });
    try {
      final api = SupabaseApiService();
      final result = await api.getMessagesByWorkspaceId(id);
      setState(() {
        _messages = result.map((e) => {
          "sender": e['sender']?.toString() ?? '',
          "text": e['text']?.toString() ?? '',
        }).toList();
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isNotEmpty && workspaceId != null) {
      final api = SupabaseApiService();
      final message = {
        "sender": "You (${Provider.of<UserProvider>(context, listen: false).role})",
        "text": _messageController.text,
      };
      try {
        await api.sendMessage(workspaceId, message);
        _messageController.clear();
        _fetchMessages(workspaceId!);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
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
            _buildChatHeader(),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : error != null
                        ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
                        : Column(
                            children: [
                              Expanded(
                                child: ListView.builder(
                                  itemCount: _messages.length,
                                  itemBuilder: (context, index) => _chatBubble(
                                    _messages[index]['sender']!,
                                    _messages[index]['text']!,
                                    _messages[index]['sender']!.contains("You"),
                                  ),
                                ),
                              ),
                              _buildMessageInput(),
                            ],
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatHeader() {
    return const ListTile(
      leading: CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.groups, color: Colors.white)),
      title: Text("Project Team Alpha", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text("4 Members Online", style: TextStyle(color: Colors.white70, fontSize: 12)),
    );
  }

  Widget _chatBubble(String sender, String text, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF8E24AA) : Colors.grey[200],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isMe ? 15 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sender, style: TextStyle(fontWeight: FontWeight.bold, color: isMe ? Colors.white70 : Colors.purple, fontSize: 10)),
            const SizedBox(height: 5),
            Text(text, style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: "Type a message...",
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 10),
          FloatingActionButton(
            mini: true,
            backgroundColor: const Color(0xFF4A148C),
            onPressed: _sendMessage,
            child: const Icon(Icons.send, color: Colors.white),
          ),
        ],
      ),
    );
  }
}