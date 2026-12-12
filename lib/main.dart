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
      title: 'DJ Beat Master AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090B12),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const StudioHome(),
    );
  }
}

class StudioHome extends StatefulWidget {
  const StudioHome({super.key});

  @override
  State<StudioHome> createState() => _StudioHomeState();
}

class _StudioHomeState extends State<StudioHome> {
  final AudioPlayer _player = AudioPlayer();

  String? _songPath;
  String? _songName;

  String? _referenceSongPath;
  String? _referenceSongName;

  String _status = 'Import a song to begin your remix';
  int _tab = 0;
  bool _loading = false;

  Future<void> _pickSong({bool reference = false}) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.audio,
      );

      if (file == null || file.path == null) return;

      if (reference) {
        setState(() {
          _referenceSongPath = file.path;
          _referenceSongName = file.name;
          _status = 'Reference song imported successfully';
        });
      } else {
        setState(() => _loading = true);

        await _player.setFilePath(file.path!);

        if (!mounted) return;

        setState(() {
          _songPath = file.path;
          _songName = file.name;
          _status = 'Target song loaded successfully';
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _status = 'Unable to import audio. Try MP3 or WAV.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import error: $e')),
      );
    }
  }

  void _featureMessage(String feature) {
    setState(() {
      _status = '$feature is selected. AI engine is not connected yet.';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature: Coming in the next update'),
      ),
    );
  }

  Future<void> _togglePlayback() async {
    if (_songPath == null) return;

    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _studioPage(),
      _toolsPage(),
      _projectsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.graphic_eq, color: Color(0xFFC4B5FD)),
            SizedBox(width: 10),
            Text(
              'DJ Beat Master AI',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _pickSong(),
            icon: const Icon(Icons.file_upload_outlined),
            tooltip: 'Import song',
          ),
        ],
      ),
      body: SafeArea(child: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) {
          setState(() => _tab = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Studio',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune),
            label: 'AI Tools',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_music),
            label: 'Projects',
          ),
        ],
      ),
    );
  }

  Widget _studioPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF30205D),
                Color(0xFF111827),
              ],
            ),
            border: Border.all(color: const Color(0xFF6650A4)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR AI REMIX WORKSPACE',
                style: TextStyle(
                  color: Color(0xFFC4B5FD),
                  letterSpacing: 1.3,
                  fontSize: 11,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Create a new sound.',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Match beats • Separate stems • Build DJ remixes',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _pickSong(),
          icon: const Icon(Icons.add_circle_outline),
          label: const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Text('IMPORT TARGET SONG (MP3 / WAV)'),
          ),
        ),
        const SizedBox(height: 14),
        _sectionTitle('CURRENT TRACK'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _panelDecoration(),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFF35245F),
                child: Icon(
                  Icons.music_note,
                  color: Color(0xFFD8B4FE),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _songName ?? 'No song selected',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _loading ? 'Loading audio...' : _status,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _songPath == null || _loading
                    ? null
                    : _togglePlayback,
                icon: Icon(
                  _player.playing ? Icons.pause : Icons.play_arrow,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _sectionTitle('AI REMIX TOOLS'),
        GridView.count(
          crossAxisCount:
              MediaQuery.of(context).size.width > 650 ? 3 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.18,
          children: [
            _toolCard(
              Icons.sync,
              'Beat Matcher',
              'Match the reference groove',
              () => _featureMessage('Beat Matcher'),
            ),
            _toolCard(
              Icons.auto_awesome,
              'Auto Remix',
              'Create a new arrangement',
              () => _featureMessage('Auto Remix'),
            ),
            _toolCard(
              Icons.graphic_eq,
              'Stem Extractor',
              'Vocals, drums, bass & music',
              () => _featureMessage('Stem Extractor'),
            ),
            _toolCard(
              Icons.loop,
              'Loop Maker',
              'Build 4/8/16-bar loops',
              () => _featureMessage('Loop Maker'),
            ),
            _toolCard(
              Icons.speed,
              'BPM & Key',
              'Detect tempo and musical key',
              () => _featureMessage('BPM & Key'),
            ),
            _toolCard(
              Icons.equalizer,
              'Mixer & Export',
              'Mix tracks and export audio',
              () => _featureMessage('Mixer & Export'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Note: AI beat analysis, stem separation, remix generation and audio export require a separate processing engine.',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _toolsPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _sectionTitle('REFERENCE-BASED REMIX'),
        const Text(
          'Import two songs. Use one as a reference and the other as your target song.',
        ),
        const SizedBox(height: 16),
        _largeAction(
          '1. Import reference remix',
          Icons.library_music,
          () => _pickSong(reference: true),
        ),
        _songInfo(
          'Reference Song',
          _referenceSongName,
          _referenceSongPath,
        ),
        const SizedBox(height: 10),
        _largeAction(
          '2. Import target song',
          Icons.queue_music,
          () => _pickSong(),
        ),
        _songInfo(
          'Target Song',
          _songName,
          _songPath,
        ),
        const SizedBox(height: 10),
        _largeAction(
          '3. Analyse beat and arrangement',
          Icons.analytics_outlined,
          () => _featureMessage('Reference Analysis'),
        ),
        _largeAction(
          '4. Build a new remix',
          Icons.auto_awesome,
          () => _featureMessage('Remix Generation'),
        ),
        const SizedBox(height: 16),
        _sectionTitle('PLANNED STEM OUTPUTS'),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text('Vocals')),
            Chip(label: Text('Drums / Dhol')),
            Chip(label: Text('Bass')),
            Chip(label: Text('Melody')),
            Chip(label: Text('Other Music')),
          ],
        ),
      ],
    );
  }

  Widget _projectsPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _sectionTitle('MY PROJECTS'),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'Your saved remix projects will appear here once project saving is implemented.',
            ),
          ),
        ),
      ],
    );
  }

  Widget _songInfo(String title, String? name, String? path) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          const Icon(Icons.music_note, color: Color(0xFFC4B5FD)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                Text(
                  name ?? 'Not imported',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (path != null)
            const Icon(Icons.check_circle, color: Colors.green),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
          fontSize: 13,
        ),
      ),
    );
  }

  BoxDecoration _panelDecoration() {
    return BoxDecoration(
      color: const Color(0xFF151925),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white12),
    );
  }

  Widget _toolCard(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: _panelDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: const Color(0xFFC4B5FD),
              size: 25,
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 2,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _largeAction(
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        tileColor: const Color(0xFF151925),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        leading: Icon(
          icon,
          color: const Color(0xFFC4B5FD),
        ),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
