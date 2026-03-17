import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'call_screen.dart';
import 'package:audio_session/audio_session.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class ChatDetailScreen extends StatefulWidget {
  final String userName;
  final Map<String, String>? productData;
  final bool? isGroup;

  const ChatDetailScreen({
    super.key, 
    required this.userName, 
    this.productData,
    this.isGroup = false,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final ImagePicker _imagePicker = ImagePicker();
  
  bool _isRecording = false;
  bool _isTyping = false;
  bool _isSendingFile = false;
  int _recordingSeconds = 0;
  Timer? _recordingTimer;
  Timer? _typingTimer;
  
  final List<Map<String, dynamic>> _messages = [
    {"text": "Салам! По поводу товара пишу.", "isMe": true, "isAudio": false, "isFile": false, "isImage": false, "reaction": "", "time": "12:30"},
    {"text": "0:12", "isMe": false, "isAudio": true, "isFile": false, "isImage": false, "reaction": "🤝", "time": "12:31"},
    {"text": "Есть в наличии! Когда подъедешь?", "isMe": false, "isAudio": false, "isFile": false, "isImage": false, "reaction": "", "time": "12:32"},
  ];

  bool _isOnline = true;
  String _lastSeen = "был(а) 5 мин назад";
  
  late GenerativeModel _model;
  bool _isTranslating = false;

  @override
  void initState() {
    super.initState();
    _configureAudioSession();
    _initAIModel();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) _scrollToBottom();
    });
  }

  void _initAIModel() {
    // TODO: Замени на свой API ключ из Google AI Studio
    const apiKey = 'YOUR_GEMINI_API_KEY';
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );
  }

  Future<void> _configureAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.allowBluetooth,
        avAudioSessionMode: AVAudioSessionMode.spokenAudio,
        avAudioSessionRouteSharingPolicy: AVAudioSessionRouteSharingPolicy.defaultPolicy,
        avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
        
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.speech,
          flags: AndroidAudioFlags.none,
          usage: AndroidAudioUsage.voiceCommunication,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: true,
      ));
      print("✅ Аудиосессия настроена");
    } catch (e) {
      print("❌ Ошибка настройки аудиосессии: $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _recordingTimer?.cancel();
    _typingTimer?.cancel();
    super.dispose();
  }

  // --- ПЕРЕВОДЧИК СООБЩЕНИЙ ---
  Future<void> _translateMessage(int index, String text) async {
    if (_isTranslating || text.trim().isEmpty) return;
    
    setState(() => _isTranslating = true);
    
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Colors.cyan),
        ),
      );

      final prompt = '''
        Переведи следующее сообщение на английский язык. 
        Сохрани эмоциональную окраску и сленг.
        
        Сообщение: "$text"
        
        Верни ТОЛЬКО перевод, без пояснений и кавычек.
      ''';
      
      final response = await _model.generateContent([Content.text(prompt)]);
      final translatedText = response.text?.trim() ?? 'Ошибка перевода';

      if (mounted) {
        Navigator.pop(context);
        _showTranslationDialog(text, translatedText);
      }
      
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Ошибка перевода: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isTranslating = false);
    }
  }

  void _showTranslationDialog(String original, String translated) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.cyan.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.translate, color: Colors.cyan),
                  const SizedBox(width: 8),
                  const Text(
                    "Перевод",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white12, height: 30),
              
              const Text(
                "Оригинал:",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  original,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
              
              const SizedBox(height: 16),
              
              const Text(
                "Перевод:",
                style: TextStyle(color: Colors.cyan, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.cyan.withOpacity(0.3)),
                ),
                child: Text(
                  translated,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              
              const SizedBox(height: 20),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Закрыть",
                      style: TextStyle(color: Colors.cyan),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: translated));
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Перевод скопирован"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy, color: Colors.black),
                    label: const Text("Копировать"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- ЛОГИКА ЗВОНКОВ ---
  void _startVideoCall() {
    String roomId = "${widget.userName}_${DateTime.now().millisecondsSinceEpoch}";
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CallScreen(
          roomId: roomId,
          userName: widget.userName,
          isVideoCall: true,
          isGroup: widget.isGroup ?? false,
        ),
      ),
    );
  }

  void _startAudioCall() {
    String roomId = "${widget.userName}_${DateTime.now().millisecondsSinceEpoch}";
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CallScreen(
          roomId: roomId,
          userName: widget.userName,
          isVideoCall: false,
          isGroup: widget.isGroup ?? false,
        ),
      ),
    );
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _recordingSeconds = 0;
    });
    
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _isRecording) {
        setState(() => _recordingSeconds++);
        if (_recordingSeconds >= 120) {
          _stopRecording();
        }
      } else {
        timer.cancel();
      }
    });
  }

  void _stopRecording() {
    if (!_isRecording) return;
    
    _recordingTimer?.cancel();
    
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      
      final minutes = _recordingSeconds ~/ 60;
      final seconds = _recordingSeconds % 60;
      final durationStr = "$minutes:${seconds.toString().padLeft(2, '0')}";
      
      if (_recordingSeconds >= 1) {
        _addMessage(text: durationStr, isAudio: true);
      }
      
      setState(() {
        _isRecording = false;
        _recordingSeconds = 0;
      });
    });
  }

  void _addMessage({
    required String text, 
    bool isAudio = false, 
    bool isImage = false, 
    bool isFile = false
  }) {
    final now = DateTime.now();
    final timeStr = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";

    setState(() {
      _messages.add({
        "text": text,
        "isMe": true,
        "isAudio": isAudio,
        "isImage": isImage,
        "isFile": isFile,
        "reaction": "",
        "time": timeStr,
      });
    });
    _scrollToBottom();
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;
    _addMessage(text: _controller.text.trim());
    _controller.clear();
    setState(() => _isTyping = false);
    _simulateReply();
  }

  void _simulateReply() {
    setState(() => _isTyping = true);
    _scrollToBottom();
    
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isTyping = false);
        
        final now = DateTime.now();
        final timeStr = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
        
        setState(() {
          _messages.add({
            "text": "Понял, брат! Договорились 🤝",
            "isMe": false,
            "isAudio": false,
            "isImage": false,
            "isFile": false,
            "reaction": "",
            "time": timeStr,
          });
        });
        _scrollToBottom();
      }
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.pop(context);
    try {
      final XFile? image = await _imagePicker.pickImage(source: source);
      if (image != null) {
        setState(() => _isSendingFile = true);
        await Future.delayed(const Duration(seconds: 1));
        _addMessage(text: "📷 Фото", isImage: true);
        setState(() => _isSendingFile = false);
      }
    } catch (e) {
      debugPrint("Ошибка выбора фото: $e");
    }
  }

  Future<void> _pickFile() async {
    Navigator.pop(context);
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles();
      if (result != null) {
        setState(() => _isSendingFile = true);
        await Future.delayed(const Duration(seconds: 1));
        final file = result.files.first;
        final size = file.size > 1024 * 1024 
            ? "${(file.size / (1024 * 1024)).toStringAsFixed(1)} MB"
            : "${(file.size / 1024).toStringAsFixed(0)} KB";
        _addMessage(text: "📎 ${file.name} ($size)", isFile: true);
        setState(() => _isSendingFile = false);
      }
    } catch (e) {
      debugPrint("Ошибка выбора файла: $e");
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _showAttachMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildAttachOption(Icons.image, "Галерея", Colors.purple, () => _pickImage(ImageSource.gallery)),
              _buildAttachOption(Icons.camera_alt, "Камера", Colors.pink, () => _pickImage(ImageSource.camera)),
              _buildAttachOption(Icons.insert_drive_file, "Файл", Colors.blue, _pickFile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachOption(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 30, backgroundColor: color, child: Icon(icon, color: Colors.white)),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  void _showMessageActions(int index, Map<String, dynamic> message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ["👍", "❤️", "😂", "🔥", "🙏", "😮"].map((emoji) => InkWell(
                onTap: () {
                  setState(() => _messages[_messages.length - 1 - index]['reaction'] = emoji);
                  Navigator.pop(context);
                },
                child: Text(emoji, style: const TextStyle(fontSize: 30)),
              )).toList(),
            ),
            const Divider(color: Colors.white12, height: 30),
            
            ListTile(
              leading: const Icon(Icons.translate, color: Colors.cyan),
              title: const Text(
                "Перевести",
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _translateMessage(index, message['text']);
              },
            ),
            
            ListTile(
              leading: const Icon(Icons.copy, color: Colors.white),
              title: const Text("Копировать текст", style: TextStyle(color: Colors.white)),
              onTap: () {
                Clipboard.setData(ClipboardData(text: message['text']));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Скопировано"))
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.redAccent),
              title: const Text("Удалить у себя", style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                setState(() => _messages.removeAt(_messages.length - 1 - index));
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.cyan),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.cyan.withOpacity(0.2),
              child: Text(
                widget.userName[0], 
                style: const TextStyle(color: Colors.cyan)
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.userName, 
                    style: const TextStyle(fontSize: 16, color: Colors.white)
                  ),
                  Text(
                    _isTyping ? "печатает..." : (_isOnline ? "в сети" : _lastSeen),
                    style: TextStyle(
                      fontSize: 12, 
                      color: _isTyping ? Colors.cyan : Colors.grey
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _startVideoCall, 
            icon: const Icon(Icons.videocam, color: Colors.cyan)
          ),
          IconButton(
            onPressed: _startAudioCall, 
            icon: const Icon(Icons.call, color: Colors.cyan)
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: true,
              padding: const EdgeInsets.all(15),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[_messages.length - 1 - index];
                final isMe = msg['isMe'];

                return GestureDetector(
                  onLongPress: () => _showMessageActions(index, msg),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.75
                              ),
                              decoration: BoxDecoration(
                                color: isMe ? Colors.cyan : Colors.grey[800],
                                borderRadius: BorderRadius.circular(15).copyWith(
                                  bottomRight: isMe ? const Radius.circular(0) : null,
                                  bottomLeft: !isMe ? const Radius.circular(0) : null,
                                ),
                              ),
                              child: _buildMessageBody(msg),
                            ),
                            if (msg['reaction'] != "")
                              Positioned(
                                bottom: -10,
                                right: isMe ? null : -5,
                                left: isMe ? -5 : null,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[900], 
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.black, width: 1)
                                  ),
                                  child: Text(
                                    msg['reaction'], 
                                    style: const TextStyle(fontSize: 14)
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          msg['time'], 
                          style: const TextStyle(color: Colors.grey, fontSize: 10)
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isSendingFile) 
            const LinearProgressIndicator(
              color: Colors.cyan, 
              backgroundColor: Colors.transparent
            ),
          _buildInputPanel(),
        ],
      ),
    );
  }

  Widget _buildMessageBody(Map<String, dynamic> msg) {
    if (msg['isAudio']) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.play_arrow, 
            color: msg['isMe'] ? Colors.black : Colors.cyan
          ),
          const SizedBox(width: 5),
          const Icon(Icons.analytics_outlined, color: Colors.white24),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              msg['text'], 
              style: TextStyle(color: msg['isMe'] ? Colors.black : Colors.white),
              softWrap: true,
            ),
          ),
        ],
      );
    }
    return Flexible(
      child: Text(
        msg['text'],
        style: TextStyle(
          color: msg['isMe'] ? Colors.black : Colors.white, 
          fontSize: 15
        ),
        softWrap: true,
      ),
    );
  }

  Widget _buildInputPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[900], 
        border: const Border(top: BorderSide(color: Colors.white12))
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              onPressed: _showAttachMenu, 
              icon: const Icon(Icons.add, color: Colors.cyan)
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: Colors.black, 
                  borderRadius: BorderRadius.circular(25)
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (val) => setState(() => _isTyping = val.isNotEmpty),
                  decoration: const InputDecoration(
                    hintText: "Сообщение...", 
                    hintStyle: TextStyle(color: Colors.grey), 
                    border: InputBorder.none
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 5),
            GestureDetector(
              onLongPress: _startRecording,
              onLongPressUp: _stopRecording,
              child: CircleAvatar(
                backgroundColor: Colors.cyan,
                child: IconButton(
                  icon: Icon(
                    _isTyping ? Icons.send : (_isRecording ? Icons.stop : Icons.mic),
                    color: _isRecording ? Colors.red : Colors.black,
                  ),
                  onPressed: _isTyping ? _sendMessage : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}