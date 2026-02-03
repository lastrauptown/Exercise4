import 'package:flutter/material.dart';
import 'package:bubble/bubble.dart';
import 'package:dialog_flowtter/dialog_flowtter.dart';
import '../services/dialogflow_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final DialogFlowService _dialogFlowService = DialogFlowService();
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _dialogFlowService.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    String text = _controller.text;
    if (text.isEmpty) return;

    setState(() {
      _messages.add({
        "message": Message(text: DialogText(text: [text])),
        "isUser": true
      });
      _isLoading = true;
    });

    _controller.clear();

    try {
      DetectIntentResponse? response = await _dialogFlowService.sendMessage(text);

      setState(() {
        _isLoading = false;
        if (response != null && response.queryResult != null) {
          final msgs = response.queryResult!.fulfillmentMessages;
          if (msgs != null && msgs.isNotEmpty) {
            for (final m in msgs) {
              _messages.add({"message": m, "isUser": false});
            }
          } else {
            _messages.add({
              "message": Message(text: DialogText(text: [""])),
              "isUser": false
            });
          }
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages.add({
          "message": Message(text: DialogText(text: ["Error: $e"])),
          "isUser": false
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ChatGPT Flutter'),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final messageObj = _messages[index];
                final Message message = messageObj['message'];
                final bool isUser = messageObj['isUser'];
                return _buildMessageBubble(message, isUser);
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message message, bool isUser) {
    return Bubble(
      margin: const BubbleEdges.only(top: 10),
      alignment: isUser ? Alignment.topRight : Alignment.topLeft,
      nip: isUser ? BubbleNip.rightTop : BubbleNip.leftTop,
      color: isUser ? const Color.fromARGB(255, 225, 255, 199) : Colors.white,
      child: Text(
        message.text?.text?.first ?? '',
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: Colors.grey[200],
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration.collapsed(
                hintText: 'Ask anything...',
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            color: Colors.teal,
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}
