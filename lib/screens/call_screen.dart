import 'package:flutter/material.dart';
import 'package:videosdk/videosdk.dart';
import 'package:permission_handler/permission_handler.dart';

class CallScreen extends StatefulWidget {
  final String roomId;
  final String userName;
  final bool isVideoCall;
  final bool isGroup;

  const CallScreen({
    super.key,
    required this.roomId,
    required this.userName,
    this.isVideoCall = true,
    this.isGroup = false,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  Room? _room;
  List<Participant> _participants = [];
  bool _isMicEnabled = true;
  bool _isCamEnabled = true;
  bool _isInitialized = false;

  // ⚠️ ЗАМЕНИ НА СВОЙ ТОКЕН с https://videosdk.live/
  final String token = "YOUR_VIDEOSDK_TOKEN";

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    await [Permission.camera, Permission.microphone].request();
    _initializeMeeting();
  }

  void _initializeMeeting() {
    _room = VideoSDK.createRoom(
      roomId: widget.roomId,
      token: token,
      displayName: widget.userName,
      micEnabled: _isMicEnabled,
      camEnabled: _isCamEnabled,
    );

    _room?.on(Events.roomJoined, () {
      if (mounted) setState(() => _isInitialized = true);
    });

    _room?.on(Events.participantJoined, (Participant participant) {
      if (mounted) _updateParticipants();
    });

    _room?.on(Events.participantLeft, (String participantId) {
      if (mounted) _updateParticipants();
    });

    _room?.on(Events.streamEnabled, (Stream stream, Participant participant) {
      if (mounted) _updateParticipants();
    });

    _room?.on(Events.streamDisabled, (Stream stream, Participant participant) {
      if (mounted) _updateParticipants();
    });

    _room?.join();
  }

  void _updateParticipants() {
    setState(() {
      _participants = _room?.participants.values.toList() ?? [];
    });
  }

  // ИСПРАВЛЕНО: Правильное переключение камер с обработкой null
  void _switchCamera() async {
    try {
      // Получаем список всех доступных видео-устройств (может быть null)
      List<VideoDeviceInfo>? cameras = await VideoSDK.getVideoDevices();
      
      // Проверяем, что список не null и в нем больше одной камеры
      if (cameras != null && cameras.length > 1) {
        // Получаем текущую камеру
        VideoDeviceInfo? selectedCam = _room?.selectedCam;
        
        // Ищем камеру, которая не совпадает с текущей по ID
        VideoDeviceInfo nextCam = cameras.firstWhere(
          (cam) => cam.deviceId != selectedCam?.deviceId,
          orElse: () => cameras.first,
        );
        
        // Передаем объект в метод переключения
        _room?.changeCam(nextCam);
        
        debugPrint("✅ Камера переключена на: ${nextCam.label}");
      } else {
        debugPrint("ℹ️ Нет доступных камер для переключения");
      }
    } catch (e) {
      debugPrint("❌ Ошибка переключения камеры: $e");
    }
  }

  void _toggleMic() {
    setState(() {
      if (_isMicEnabled) {
        _room?.muteMic();
      } else {
        _room?.unmuteMic();
      }
      _isMicEnabled = !_isMicEnabled;
    });
  }

  void _toggleCam() {
    setState(() {
      if (_isCamEnabled) {
        _room?.disableCam();
      } else {
        _room?.enableCam();
      }
      _isCamEnabled = !_isCamEnabled;
    });
  }

  void _endCall() {
    _room?.leave();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: !_isInitialized
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.cyan),
                  SizedBox(height: 20),
                  Text("Подключение...", style: TextStyle(color: Colors.white)),
                ],
              ),
            )
          : Stack(
              children: [
                // Основная сетка видео
                if (_participants.isNotEmpty)
                  GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: _participants.length,
                    itemBuilder: (context, index) => ParticipantTile(
                      participant: _participants[index],
                    ),
                  )
                else
                  const Center(
                    child: Text("Ожидание участников...", style: TextStyle(color: Colors.white)),
                  ),

                // Локальное видео (PiP)
                if (_room?.localParticipant != null)
                  Positioned(
                    bottom: 100,
                    right: 20,
                    child: Container(
                      width: 100,
                      height: 150,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.cyan, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ParticipantTile(
                        participant: _room!.localParticipant!,
                        isLocal: true,
                      ),
                    ),
                  ),

                // Кнопки управления
                Positioned(
                  bottom: 40,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.grey[900]?.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Микрофон
                        _buildControlButton(
                          icon: _isMicEnabled ? Icons.mic : Icons.mic_off,
                          color: _isMicEnabled ? Colors.cyan : Colors.red,
                          onTap: _toggleMic,
                        ),

                        // Завершение звонка
                        _buildControlButton(
                          icon: Icons.call_end,
                          color: Colors.red,
                          size: 50,
                          onTap: _endCall,
                        ),

                        // Переключение камеры (только для видео)
                        if (widget.isVideoCall)
                          _buildControlButton(
                            icon: Icons.flip_camera_ios,
                            color: Colors.cyan,
                            onTap: _switchCamera,
                          ),

                        // Включение/выключение камеры (только для видео)
                        if (widget.isVideoCall)
                          _buildControlButton(
                            icon: _isCamEnabled ? Icons.videocam : Icons.videocam_off,
                            color: _isCamEnabled ? Colors.cyan : Colors.red,
                            onTap: _toggleCam,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    double size = 40,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }

  @override
  void dispose() {
    _room?.leave();
    super.dispose();
  }
}

class ParticipantTile extends StatelessWidget {
  final Participant participant;
  final bool isLocal;

  const ParticipantTile({
    super.key,
    required this.participant,
    this.isLocal = false,
  });

  @override
  Widget build(BuildContext context) {
    // Ищем видео-стрим
    Stream? videoStream;
    participant.streams.forEach((key, stream) {
      if (stream.kind == 'video') {
        videoStream = stream;
      }
    });

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.cyan.withOpacity(0.3), width: 1),
      ),
      child: Stack(
        children: [
          // Видео
          if (videoStream != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: RTCVideoView(
                videoStream!.renderer!,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              ),
            )
          else
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.cyan.withOpacity(0.1),
                child: Text(
                  participant.displayName[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 30,
                    color: Colors.cyan,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          // Имя участника
          Positioned(
            bottom: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLocal)
                    const Icon(Icons.person, size: 10, color: Colors.cyan),
                  const SizedBox(width: 2),
                  Text(
                    isLocal ? "Вы" : participant.displayName,
                    style: const TextStyle(color: Colors.white, fontSize: 10),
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