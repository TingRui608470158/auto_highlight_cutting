import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// 相機錄影畫面
/// 使用系統相機錄影，相容 ASUS 等裝置（繞過 CameraX 初始化問題）
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isRecording = false;
  String? _lastVideoPath;

  Future<void> _requestPermissions() async {
    await [
      Permission.camera,
      Permission.microphone,
    ].request();
  }

  Future<void> _recordVideo() async {
    final hasCamera = await Permission.camera.isGranted;
    final hasMic = await Permission.microphone.isGranted;

    if (!hasCamera || !hasMic) {
      await _requestPermissions();
      if (!mounted) return;
      final retryCamera = await Permission.camera.isGranted;
      final retryMic = await Permission.microphone.isGranted;
      if (!retryCamera || !retryMic) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('需要相機與麥克風權限才能拍攝影片'),
          ),
        );
        return;
      }
    }

    if (_isRecording) return;
    setState(() => _isRecording = true);

    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (mounted) {
        setState(() {
          _isRecording = false;
          _lastVideoPath = video?.path;
        });
        if (video != null) {
          try {
            await Gal.requestAccess(toAlbum: true);
            await Gal.putVideo(video.path, album: 'Auto Highlight Cutting');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('影片已儲存至相簿「Auto Highlight Cutting」'),
                  duration: Duration(seconds: 3),
                ),
              );
            }
          } on GalException catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('儲存至相簿失敗：${e.type.message}')),
              );
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isRecording = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('錄影失敗：$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.videocam,
                size: 80,
                color: Colors.white54,
              ),
              const SizedBox(height: 24),
              Text(
                '點擊下方按鈕開啟系統相機錄影',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              if (_lastVideoPath != null) ...[
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    '上次錄製：$_lastVideoPath',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              const SizedBox(height: 48),
              GestureDetector(
                onTap: _isRecording ? null : _recordVideo,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecording ? Colors.grey : Colors.white,
                    border: Border.all(
                      color: _isRecording ? Colors.grey : Colors.white,
                      width: 4,
                    ),
                  ),
                  child: _isRecording
                      ? const Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            color: Colors.black54,
                            strokeWidth: 2,
                          ),
                        )
                      : null,
                ),
              ),
              if (_isRecording)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Text(
                    '請在系統相機中錄製...',
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
