import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'startpage.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final List<String> _questions = [
    "Which activity do you enjoy most?",
    "What tool do you use the most?",
    "Describe your ideal project.",
  ];

  final List<Map<String, String>> _messages = [];
  final List<String> _answers = [];
  int _currentQuestion = 0;
  final TextEditingController _controller = TextEditingController();

  bool _showChat = true;
  bool _isThinking = false;
  bool _isComplete = false;
  bool _canRetry = false;

  @override
  void initState() {
    super.initState();
    _addBotMessage(
      'Hi, I’m DecodeMe. I’ll chat with you about what you enjoy, then suggest an ICT career direction. ${_questions[_currentQuestion]}',
    );
  }

  Future<void> _addBotMessage(String message) async {
    final messageIndex = _messages.length;
    setState(() {
      _messages.add({'type': 'bot', 'text': ''});
    });

    for (int i = 0; i <= message.length; i++) {
      await Future.delayed(const Duration(milliseconds: 25));
      if (!mounted) return;
      setState(() {
        _messages[messageIndex]['text'] = message.substring(0, i);
      });
    }
  }

  void _addUserMessage(String message) {
    _messages.add({'type': 'user', 'text': message});
  }

  Future<void> _submitAnswer() async {
    if (_isThinking || _isComplete) return;
    if (_canRetry) {
      await _getRecommendation();
      return;
    }
    final answer = _controller.text.trim();
    if (answer.isEmpty) return;

    setState(() {
      _addUserMessage(answer);
      _answers.add(answer);
      _controller.clear();
    });

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    if (_currentQuestion < _questions.length - 1) {
      _currentQuestion++;
      await _addBotMessage(_questions[_currentQuestion]);
    } else {
      await _getRecommendation();
    }
  }

  Future<void> _getRecommendation() async {
    setState(() {
      _isThinking = true;
      _canRetry = false;
      _messages.add({'type': 'bot', 'text': 'Let me think that through…'});
    });
    final thinkingMessageIndex = _messages.length - 1;
    final predictionData = await _fetchModelPrediction(_answers);
    if (!mounted) return;

    setState(() {
      _isThinking = false;
      if (predictionData == null) {
        _messages[thinkingMessageIndex]['text'] =
            'I couldn’t reach my career matching service. Tap the arrow to try again.';
        _canRetry = true;
        return;
      }

      final field = predictionData['final_subfield'] ?? 'an ICT field';
      final job = predictionData['recommended_job'] ?? 'an ICT professional';
      _messages[thinkingMessageIndex]['text'] =
          'Based on what you shared, your answers align most with $field. A role to explore is $job.\n\nWould you like to try another career chat?';
      _isComplete = true;
    });
  }

  void _restartChat() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  Future<Map<String, dynamic>?> _fetchModelPrediction(
    List<String> answers,
  ) async {
    try {
      const configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
      const isProduction = bool.fromEnvironment('dart.vm.product');
      final baseUrl =
          configuredBaseUrl.isNotEmpty
              ? configuredBaseUrl
              : isProduction
              ? Uri.base.origin
              : 'http://127.0.0.1:5000';

      final url = Uri.parse('$baseUrl/predict'); // your model server URL
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'answers': answers}),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        print('Error from backend: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception during HTTP request: $e');
      return null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildMessage(Map<String, String> message) {
    final isBot = message['type'] == 'bot';
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment:
            isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: screenWidth * 0.7),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isBot ? Colors.white : const Color(0xFFDCEFF7),
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message['text']!,
                style: const TextStyle(color: Colors.black87, fontSize: 17),
                softWrap: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F9),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back to home',
                    onPressed:
                        () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StartScreen(),
                          ),
                        ),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Image.asset('assets/bgs/logo.png', height: 42),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DecodeMe AI',
                        style: TextStyle(
                          color: Color(0xFF17324D),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'ICT career guide',
                        style: TextStyle(
                          color: Color(0xFF738596),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _restartChat,
                    icon: const Icon(Icons.refresh),
                    label: const Text('New chat'),
                  ),
                ],
              ),
            ),
            Expanded(
              child:
                  _showChat
                      ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                                vertical: 5.0,
                              ),
                              child: Text(
                                'Tell me what you enjoy and I’ll help you explore a career direction.',
                                style: const TextStyle(
                                  color: Color(0xFF52687A),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: ListView.builder(
                                itemCount: _messages.length,
                                itemBuilder: (context, index) {
                                  return _buildMessage(_messages[index]);
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: TextField(
                                controller: _controller,
                                onSubmitted: (_) => _submitAnswer(),
                                readOnly: _isThinking || _isComplete,
                                maxLines: 3,
                                minLines: 1,
                                maxLength: 500,
                                decoration: InputDecoration(
                                  hintText:
                                      _isComplete
                                          ? 'Start a new chat to explore another path'
                                          : _canRetry
                                          ? 'Tap the arrow to retry your result'
                                          : 'Write a message…',
                                  hintStyle: const TextStyle(fontSize: 16),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                    horizontal: 20,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide.none,
                                  ),
                                  fillColor: Colors.white,
                                  filled: true,
                                  suffixIcon: IconButton(
                                    icon:
                                        _isThinking
                                            ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                            : Icon(
                                              _canRetry
                                                  ? Icons.refresh
                                                  : Icons.arrow_upward,
                                            ),
                                    onPressed: _submitAnswer,
                                  ),
                                  counterText: '',
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                      : const SizedBox.expand(),
            ),
          ],
        ),
      ),
    );
  }
}
