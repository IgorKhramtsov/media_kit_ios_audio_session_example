import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

const _hostAudioUrl =
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
const _videoUrl =
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());
  runApp(const DemoApp());
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'iosManageAudioSession',
      home: DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  bool iosManageAudioSession = true;

  final ja.AudioPlayer _hostPlayer = ja.AudioPlayer();
  bool _hostReady = false;

  Player? _mkPlayer;
  VideoController? _mkController;

  @override
  void initState() {
    super.initState();
    _initHostPlayer();
  }

  Future<void> _initHostPlayer() async {
    await _hostPlayer.setLoopMode(ja.LoopMode.one);
    await _hostPlayer.setUrl(_hostAudioUrl);
    if (mounted) setState(() => _hostReady = true);
  }

  @override
  void dispose() {
    _hostPlayer.dispose();
    _mkPlayer?.dispose();
    super.dispose();
  }

  Future<void> _toggleHost() async {
    if (_hostPlayer.playing) {
      await _hostPlayer.pause();
    } else {
      await _hostPlayer.play();
    }
    setState(() {});
  }

  Future<void> _createMk() async {
    final p = Player(
      configuration: PlayerConfiguration(
        iosManageAudioSession: iosManageAudioSession,
      ),
    );
    final c = VideoController(p);
    await p.open(Media(_videoUrl));
    setState(() {
      _mkPlayer = p;
      _mkController = c;
    });
  }

  Future<void> _disposeMk() async {
    final p = _mkPlayer;
    if (p == null) return;
    await p.dispose();
    setState(() {
      _mkPlayer = null;
      _mkController = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hostPlaying = _hostPlayer.playing;
    final mkActive = _mkPlayer != null;
    return Scaffold(
      appBar: AppBar(title: const Text('iosManageAudioSession')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '1. Start host audio (just_audio loops a track).\n'
            '2. Create the media_kit Player, then dispose it.\n'
            '3. Listen: with iosManageAudioSession=true the host audio is '
            'silenced when mpv deactivates the shared AVAudioSession on '
            'dispose. With false the host audio survives.',
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('iosManageAudioSession'),
            subtitle: Text(
              iosManageAudioSession
                  ? 'true (default) — mpv owns AVAudioSession'
                  : 'false — embedder owns AVAudioSession',
            ),
            value: iosManageAudioSession,
            onChanged: mkActive
                ? null
                : (v) => setState(() => iosManageAudioSession = v),
          ),
          ListTile(
            title: Text(
              hostPlaying ? 'Host audio: playing' : 'Host audio: stopped',
            ),
            trailing: ElevatedButton(
              onPressed: _hostReady ? _toggleHost : null,
              child: Text(hostPlaying ? 'Stop' : 'Start'),
            ),
          ),
          ListTile(
            title: Text(
              mkActive
                  ? 'media_kit Player: alive'
                  : 'media_kit Player: disposed',
            ),
            trailing: ElevatedButton(
              onPressed: mkActive ? _disposeMk : _createMk,
              child: Text(mkActive ? 'Dispose' : 'Create'),
            ),
          ),
          if (_mkController != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Video(controller: _mkController!),
              ),
            ),
        ],
      ),
    );
  }
}
