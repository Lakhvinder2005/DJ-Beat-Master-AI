import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  runApp(const DJBeatMasterApp());
}

class DJBeatMasterApp extends StatelessWidget {
  const DJBeatMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DJ Beat Master AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090B12),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const DJStudio(),
    );
  }
}

class DJStudio extends StatefulWidget {
  const DJStudio({super.key});

  @override
  State<DJStudio> createState() => _DJStudioState();
}

class _DJStudioState extends State<DJStudio> {
  final AudioPlayer playerA = AudioPlayer();
  final AudioPlayer playerB = AudioPlayer();

  String? songA;
  String? songB;

  double volumeA = 0.8;
  double volumeB = 0.8;
  double crossfader = 0.5;

  bool loadingA = false;
  bool loadingB = false;

  Future<void> importSong(bool deckA) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.audio,
      );

      if (file == null || file.path == null) return;

      if (deckA) {
        setState(() => loadingA = true);

        await playerA.setFilePath(file.path!);
        await playerA.setVolume(volumeA * (1 - crossfader));

        if (!mounted) return;

        setState(() {
          songA = file.name;
          loadingA = false;
        });
      } else {
        setState(() => loadingB = true);

        await playerB.setFilePath(file.path!);
        await playerB.setVolume(volumeB * crossfader);

        if (!mounted) return;

        setState(() {
          songB = file.name;
          loadingB = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingA = false;
        loadingB = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio import failed: $e')),
      );
    }
  }

  Future<void> updateMixer() async {
    await playerA.setVolume(volumeA * (1 - crossfader));
    await playerB.setVolume(volumeB * crossfader);
  }

  Future<void> togglePlayer(AudioPlayer player) async {
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }

    if (mounted) setState(() {});
  }

  String formatDuration(Duration? duration) {
    if (duration == null) return '00:00';

    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget deck({
    required String title,
    required String? song,
    required AudioPlayer player,
    required bool isLoading,
    required bool isA,
  }) {
    final accent = isA
        ? const Color(0xFF9B7BFF)
        : const Color(0xFF22D3A6);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151925),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.graphic_eq, color: accent, size: 25),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
              ),
              const Spacer(),
              Icon(
                player.playing ? Icons.play_circle : Icons.pause_circle,
                color: accent,
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            song ?? 'No song imported',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: isLoading ? null : () => importSong(isA),
            icon: const Icon(Icons.library_music),
            label: Text(isLoading ? 'Loading...' : 'IMPORT SONG'),
          ),

          const SizedBox(height: 10),

          StreamBuilder<Duration?>(
            stream: player.durationStream,
            builder: (context, durationSnapshot) {
              final duration = durationSnapshot.data ?? Duration.zero;

              return StreamBuilder<Duration>(
                stream: player.positionStream,
                builder: (context, positionSnapshot) {
                  final position =
                      positionSnapshot.data ?? Duration.zero;

                  final max = duration.inMilliseconds.toDouble();
                  final current = position.inMilliseconds
                      .toDouble()
                      .clamp(0.0, max > 0 ? max : 1.0);

                  return Column(
                    children: [
                      Slider(
                        value: current,
                        min: 0,
                        max: max > 0 ? max : 1,
                        activeColor: accent,
                        onChanged: max <= 0
                            ? null
                            : (value) {
                                player.seek(
                                  Duration(
                                    milliseconds: value.toInt(),
                                  ),
                                );
                              },
                      ),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formatDuration(position),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            formatDuration(duration),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
          ),

          const SizedBox(height: 8),

          Center(
            child: IconButton.filled(
              onPressed: song == null
                  ? null
                  : () => togglePlayer(player),
              iconSize: 34,
              icon: Icon(
                player.playing ? Icons.pause : Icons.play_arrow,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'VOLUME',
            style: TextStyle(color: accent, fontSize: 12),
          ),

          Slider(
            value: isA ? volumeA : volumeB,
            min: 0,
            max: 1,
            divisions: 100,
            activeColor: accent,
            label:
                '${((isA ? volumeA : volumeB) * 100).round()}%',
            onChanged: (value) {
              setState(() {
                if (isA) {
                  volumeA = value;
                } else {
                  volumeB = value;
                }
              });
              updateMixer();
            },
          ),

          Center(
            child: Text(
              '${((isA ? volumeA : volumeB) * 100).round()}%',
              style: TextStyle(color: accent),
            ),
          ),
        ],
      ),
    );
  }

  Widget mixerPanel() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF151925),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.tune, color: Color(0xFFC4B5FD)),
              SizedBox(width: 8),
              Text(
                'DJ CROSS MIXER',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('DECK A'),
              Text('CROSS FADER'),
              Text('DECK B'),
            ],
          ),

          Slider(
            value: crossfader,
            min: 0,
            max: 1,
            divisions: 100,
            activeColor: const Color(0xFFA78BFA),
            onChanged: (value) {
              setState(() => crossfader = value);
              updateMixer();
            },
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('A'),
              Text('${(crossfader * 100).round()}%'),
              const Text('B'),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: songA == null
                      ? null
                      : () => togglePlayer(playerA),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('PLAY A'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: songB == null
                      ? null
                      : () => togglePlayer(playerB),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('PLAY B'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: songA == null && songB == null
                  ? null
                  : () async {
                      await playerA.pause();
                      await playerB.pause();
                      if (mounted) setState(() {});
                    },
              icon: const Icon(Icons.stop),
              label: const Text('STOP BOTH'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    playerA.dispose();
    playerB.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DJ BEAT MASTER AI',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: const Icon(
          Icons.graphic_eq,
          color: Color(0xFFC4B5FD),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF30205D),
                  Color(0xFF111827),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROFESSIONAL DJ WORKSPACE',
                  style: TextStyle(color: Color(0xFFC4B5FD)),
                ),
                SizedBox(height: 10),
                Text(
                  'Create Your Remix',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Two decks • Audio mixer • Crossfader',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          sectionTitle('DECK A - REFERENCE SONG'),

          deck(
            title: 'PLAYER A',
            song: songA,
            player: playerA,
            isLoading: loadingA,
            isA: true,
          ),

          sectionTitle('DECK B - TARGET SONG'),

          deck(
            title: 'PLAYER B',
            song: songB,
            player: playerB,
            isLoading: loadingB,
            isA: false,
          ),

          sectionTitle('MIXING CONSOLE'),

          mixerPanel(),

          const SizedBox(height: 25),

          const Center(
            child: Text(
              'DJ BEAT MASTER AI • VERSION 2.0',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
