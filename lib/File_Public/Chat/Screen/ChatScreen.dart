import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:profix/File_Public/Chat/Models/ChatMessageModel.dart';
import 'package:profix/File_Public/Chat/Service/ChatbotApiService.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';

class ChatScreen extends StatefulWidget {
  final String? initialChatId;
  final String contactName;

  const ChatScreen({
    super.key,
    this.initialChatId,
    this.contactName = 'Profix AI',
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<ChatMessageModel> _messages = [];

  String? _chatId;
  bool _isLoadingHistory = true;
  bool _isSending = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _initChat();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initChat() async {
    setState(() {
      _isLoadingHistory = true;
      _errorText = null;
    });

    try {
      String? chatId = widget.initialChatId;

      if (chatId == null || chatId.isEmpty) {
        try {
          final existingChats = await ChatbotApiService.getChats();
          if (existingChats.isNotEmpty) {
            chatId = existingChats.first.chatId;
          }
        } catch (_) {
          chatId = await TokenStorage.getLastChatId();
        }
      }

      if (chatId != null && chatId.isNotEmpty) {
        _chatId = chatId;
        final history = await ChatbotApiService.getChatMessages(_chatId!);
        _messages.addAll(history);
        await TokenStorage.saveLastChatId(_chatId!);
      } else {
        final newChat = await ChatbotApiService.createNewChat();
        _chatId = newChat.chatId;
        await TokenStorage.saveLastChatId(_chatId!);
      }
    } catch (e) {
      _errorText = ' Error loading chat history. Please try again.';
    } finally {
      setState(() => _isLoadingHistory = false);
      _scrollToBottom();
    }
  }

  Future<void> _handleSend() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _chatId == null || _isSending) return;

    final userMessage = ChatMessageModel(
      message: text,
      chatId: _chatId!,
      isUser: true,
    );

    setState(() {
      _messages.add(userMessage);
      _isSending = true;
      _textController.clear();
    });
    _scrollToBottom();

    try {
      final response = await ChatbotApiService.sendMessage(
        message: text,
        chatId: _chatId!,
      );

      setState(() {
        _messages.add(
          ChatMessageModel(
            message: response.message,
            chatId: response.chatId,
            isUser: false,
          ),
        );
      });
    } catch (e) {
      setState(() {
        _messages.add(
          ChatMessageModel(
            message: 'Error sending message. Please try again.',
            chatId: _chatId!,
            isUser: false,
          ),
        );
      });
    } finally {
      setState(() => _isSending = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF3F1ED),
      body: Stack(
        children: [
          _buildBackground(),
          Column(
            children: [
              _buildGlassAppBar(context),
              Expanded(
                child: _isLoadingHistory
                    ? const Center(child: CircularProgressIndicator())
                    : _errorText != null && _messages.isEmpty
                    ? _buildErrorState()
                    : _buildMessagesList(),
              ),
              _buildGlassInputBar(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFEDEBE6),
              const Color(0xFFF6F4F0),
              const Color(0xFFE9ECEF),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -40,
              child: _blurBlob(180, const Color(0xFF8FB4FF).withOpacity(0.25)),
            ),
            Positioned(
              bottom: 120,
              left: -60,
              child: _blurBlob(220, const Color(0xFFFFC1A6).withOpacity(0.2)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blurBlob(double size, Color color) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }

  Widget _buildGlassAppBar(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 10,
            bottom: 14,
            left: 12,
            right: 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.45),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withOpacity(0.5),
                width: 0.8,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.contactName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1C1C1E),
                  ),
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessagesList() {
    if (_messages.isEmpty) {
      return Center(
        child: Text(
          'No messages yet. Start the conversation!',
          style: TextStyle(color: Colors.black.withOpacity(0.4), fontSize: 15),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: _messages.length + (_isSending ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _messages.length) {
          return _buildTypingIndicator();
        }
        final msg = _messages[index];
        return _buildBubble(msg);
      },
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_errorText ?? '', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          TextButton(onPressed: _initChat, child: const Text('Try Again')),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: _glassBubble(
        isUser: false,
        child: const SizedBox(width: 36, height: 18, child: _TypingDots()),
      ),
    );
  }

  Widget _buildBubble(ChatMessageModel msg) {
    final alignment = msg.isUser ? Alignment.centerRight : Alignment.centerLeft;
    final crossAxis = msg.isUser
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: crossAxis,
        children: [
          Align(
            alignment: alignment,
            child: _glassBubble(
              isUser: msg.isUser,
              child: Text(
                msg.message,
                style: TextStyle(
                  fontSize: 16.5,
                  height: 1.35,
                  color: msg.isUser ? Colors.white : const Color(0xFF1C1C1E),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              _formatTime(msg.timestamp),
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.black.withOpacity(0.45),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassBubble({required bool isUser, required Widget child}) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(22),
          topRight: const Radius.circular(22),
          bottomLeft: Radius.circular(isUser ? 22 : 6),
          bottomRight: Radius.circular(isUser ? 6 : 22),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: BoxDecoration(
              gradient: isUser
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF0A84FF).withOpacity(0.92),
                        const Color(0xFF0066E0).withOpacity(0.88),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.55),
                        Colors.white.withOpacity(0.30),
                      ],
                    ),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(22),
                topRight: const Radius.circular(22),
                bottomLeft: Radius.circular(isUser ? 22 : 6),
                bottomRight: Radius.circular(isUser ? 6 : 22),
              ),
              border: Border.all(
                color: isUser
                    ? Colors.white.withOpacity(0.35)
                    : Colors.white.withOpacity(0.65),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isUser ? const Color(0xFF0A84FF) : Colors.black)
                      .withOpacity(isUser ? 0.20 : 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildGlassInputBar() {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).padding.bottom + 85,
        top: 10,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.55),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withOpacity(0.7),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 8),
                Icon(
                  Icons.location_on_outlined,
                  size: 22,
                  color: Colors.black.withOpacity(0.55),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _handleSend(),
                    decoration: const InputDecoration(
                      hintText: 'Type to message....',
                      hintStyle: TextStyle(color: Color(0x99000000)),
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1C1C1E),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _sendButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sendButton() {
    return GestureDetector(
      onTap: _isSending ? null : _handleSend,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0A84FF).withOpacity(0.95),
              const Color(0xFF0058CC),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0A84FF).withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: _isSending
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (_controller.value - (i * 0.2)) % 1.0;
            final scale = 0.6 + 0.4 * (1 - (t - 0.5).abs() * 2).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.45),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
