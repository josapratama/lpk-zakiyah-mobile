import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'chat_bot_page.dart';
import '../../settings/screens/invite_friends_page.dart';
import '../../../shared/widgets/search_widget.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: MessengerPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MessengerPage extends StatefulWidget {
  @override
  _MessengerPageState createState() => _MessengerPageState();
}

class _MessengerPageState extends State<MessengerPage> {
  final TextEditingController _messageController = TextEditingController();
  final List<String> messages = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Chat'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Iconsax.search_normal, size: 20),
            onPressed: _onSearchPressed,
            tooltip: 'Cari',
          ),
          IconButton(
            icon: const Icon(Iconsax.message_question, size: 20),
            onPressed: _openChatBot,
            tooltip: 'ChatBot AI',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Text(
                      'Mulai Percakapan.',
                      style: TextStyle(fontSize: 15),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.all(12),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          margin: EdgeInsets.symmetric(vertical: 5),
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(messages[index]),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        onPressed: _inviteFriends,
        tooltip: 'Undang Teman',
        child: Icon(
          Iconsax.user_add,
          size: 22,
          color: Colors.black, // 🔥 Ikon sekarang berwarna hitam
        ),
      ),
    );
  }

  void _onSearchPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SearchPage()),
    );
  }

  void _inviteFriends() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => InviteFriendsPage()),
    );
  }

  void _openChatBot() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ChatBotPage()),
    );
  }
}
