import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ChatBotPage extends StatefulWidget {
  const ChatBotPage({super.key});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _chat = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  String get apiKey => dotenv.env['OPENAI_API_KEY'] ?? '';

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('API key tidak ditemukan. Periksa file .env'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _chat.add({'user': text});
      _isLoading = true;
      _controller.clear();
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    final botResponse = await _fetchBotResponse(text);

    setState(() {
      _chat.add({'bot': botResponse});
      _isLoading = false;
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<String> _fetchBotResponse(String prompt) async {
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    List<Map<String, String>> messagesForAPI = [
      {
        'role': 'system',
        'content':
            'Kamu adalah asisten AI yang membantu siswa LPK Zakiyah. Jawab dengan ramah, informatif, dan dalam bahasa Indonesia.'
      }
    ];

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
      'temperature': 0.7,
    });

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final choices = data['choices'];
        if (choices != null && choices.isNotEmpty) {
          final botMessage = choices[0]['message']['content'];
          return botMessage.trim();
        } else {
          return "⚠️ Tidak ada respons dari AI.";
        }
      } else if (response.statusCode == 401) {
        return "❌ API key tidak valid. Periksa kembali API key Anda.";
      } else if (response.statusCode == 429) {
        return "⚠️ Terlalu banyak permintaan. Tunggu sebentar dan coba lagi.";
      } else {
        return "❌ Error ${response.statusCode}: ${response.reasonPhrase}";
      }
    } catch (e) {
      return "⚠️ Koneksi error: ${e.toString()}";
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(lang.t('chatbot_title')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_chat.isNotEmpty)
            IconButton(
              icon: const Icon(Iconsax.trash),
              onPressed: () {
                setState(() {
                  _chat.clear();
                });
              },
              tooltip: lang.t('clear_chat'),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _chat.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Iconsax.message_question,
                            size: 64, color: AppColors.border),
                        SizedBox(height: AppSpacing.lg),
                        Text(
                          lang.t('ask_anything'),
                          style:
                              TextStyle(fontSize: AppTypography.titleLarge, color: AppColors.textSecondary),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          lang.t('start_conversation'),
                          style:
                              TextStyle(fontSize: AppTypography.titleSmall, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: _chat.length,
                    itemBuilder: (context, index) {
                      final msg = _chat[index];
                      final isUser = msg.containsKey('user');
                      final message = isUser ? msg['user']! : msg['bot']!;
                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isUser ? AppColors.primary : Colors.white,
                            borderRadius: AppSpacing.roundedLg,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            message,
                            style: TextStyle(
                              color: isUser ? Colors.white : AppColors.textPrimary,
                              fontSize: AppTypography.titleMedium,
                              height: 1.4,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_isLoading)
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: AppSpacing.roundedLg,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(width: AppSpacing.md),
                        Text(
                          lang.t('ai_typing'),
                          style:
                              TextStyle(color: AppColors.textSecondary, fontSize: AppTypography.titleSmall),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.backgroundGrey,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: lang.t('type_message'),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Iconsax.send_1),
                      color: AppColors.cardBackground,
                      onPressed: _isLoading ? null : _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
