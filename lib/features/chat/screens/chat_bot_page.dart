import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChatBotPage extends StatefulWidget {
  @override
  _ChatBotPageState createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _chat = [];
  bool _isLoading = false;

  final String geminiApiKey =
      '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';

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _chat.add({'user': text});
      _isLoading = true;
      _controller.clear();
    });

    final botResponse = await _fetchBotResponse(text);

    setState(() {
      _chat.add({'bot': botResponse});
      _isLoading = false;
    });
  }

  Future<String> _fetchBotResponse(String prompt) async {
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $geminiApiKey',
    };

    List<Map<String, String>> messagesForAPI = [];

    for (var msg in _chat) {
      if (msg.containsKey('user')) {
        messagesForAPI.add({'role': 'user', 'content': msg['user']!});
      } else if (msg.containsKey('bot')) {
        messagesForAPI.add({'role': 'assistant', 'content': msg['bot']!});
      }
    }

    messagesForAPI.add({'role': 'user', 'content': prompt});

    final body = jsonEncode({
      'model': 'gpt-3.5-turbo',
      'messages': messagesForAPI,
      'max_tokens': 1000,
      'temperature': 0.5,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      print("===== OPENAI RESPONSE =====");
      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final choices = data['choices'];
        if (choices != null && choices.isNotEmpty) {
          final botMessage = choices[0]['message']['content'];
          return botMessage.trim();
        } else {
          return "⚠️ Tidak ada respons dari AI.";
        }
      } else {
        return "❌ Gagal: ${response.statusCode} - ${response.reasonPhrase}";
      }
    } catch (e) {
      print("EXCEPTION: $e");
      return "⚠️ Exception: ${e.toString()}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ChatBot AI"),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: _chat.length,
              itemBuilder: (context, index) {
                final msg = _chat[index];
                final isUser = msg.containsKey('user');
                final message = isUser ? msg['user']! : msg['bot']!;
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 6),
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green[100] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(message),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(),
            ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Tulis pertanyaan...",
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send, color: Colors.green),
                  onPressed: _isLoading ? null : _sendMessage,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
