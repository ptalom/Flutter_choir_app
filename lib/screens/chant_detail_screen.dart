import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:just_audio/just_audio.dart';
import '../models/chant.dart';

class ChantDetailScreen extends StatelessWidget {
  final Chant chant;

  const ChantDetailScreen({super.key, required this.chant});

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(
      fontWeight: FontWeight.bold,
      color: Colors.blueAccent,
      fontSize: 16,
    );
    const valueStyle = TextStyle(
      fontSize: 16,
      color: Colors.black87,
    );

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(chant.title),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Paroles'),
              Tab(text: 'Traduction'),
              Tab(text: 'Audios'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 🔹 PAROLES
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(text: 'Année : ', style: labelStyle),
                              TextSpan(text: '${chant.year ?? "-"}', style: valueStyle),
                            ],
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(text: 'Auteur : ', style: labelStyle),
                              TextSpan(text: '${chant.author ?? "-"}', style: valueStyle),
                            ],
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(text: 'Style : ', style: labelStyle),
                              TextSpan(text: '${chant.style ?? "-"}', style: valueStyle),
                            ],
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(text: 'Gamme : ', style: labelStyle),
                              TextSpan(text: '${chant.key ?? "-"}', style: valueStyle),
                            ],
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(text: 'Tempo : ', style: labelStyle),
                              TextSpan(text: '${chant.tempo ?? "-"}', style: valueStyle),
                            ],
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(text: 'Thème : ', style: labelStyle),
                              TextSpan(text: '${chant.theme ?? "-"}', style: valueStyle),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    chant.lyrics ?? 'Pas de paroles',
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.8,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.justify,
                  ),
                ],
              ),
            ),

            // 🔹 TRADUCTION
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Text(
                chant.translation ?? 'Pas de traduction',
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.8,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.justify,
              ),
            ),

            // 🔹 AUDIOS
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AudioPlayerWidget(label: "Soprano", url: chant.audioSoprano),
                  AudioPlayerWidget(label: "Alto", url: chant.audioAlto),
                  AudioPlayerWidget(label: "Ténor", url: chant.audioTenor),
                  AudioPlayerWidget(label: "Basse", url: chant.audioBass),
                  AudioPlayerWidget(label: "Ensemble", url: chant.audioFull),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AudioPlayerWidget extends StatefulWidget {
  final String? url;
  final String label;

  const AudioPlayerWidget({super.key, this.url, required this.label});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late final AudioPlayer player;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    player = AudioPlayer();
  }

  Future<void> _loadAudio() async {
    if (widget.url == null) return;

    setState(() => isLoading = true);

    try {
      String downloadUrl = widget.url!;
      if (widget.url!.startsWith('gs://')) {
        downloadUrl =
            await FirebaseStorage.instance.refFromURL(widget.url!).getDownloadURL();
      }

      await player.setUrl(downloadUrl);
    } catch (e) {
      debugPrint("Erreur audio: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                )),
            const SizedBox(height: 8),
            StreamBuilder<PlayerState>(
              stream: player.playerStateStream,
              builder: (context, snapshot) {
                final playing = snapshot.data?.playing ?? false;
                return Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        playing ? Icons.pause_circle : Icons.play_circle,
                        size: 36,
                      ),
                      onPressed: () async {
                        if (!playing) {
                          if (player.duration == null) await _loadAudio();
                          await player.play();
                        } else {
                          await player.pause();
                        }
                      },
                    ),
                    Expanded(
                      child: StreamBuilder<Duration>(
                        stream: player.positionStream,
                        builder: (context, snapshot) {
                          final position = snapshot.data ?? Duration.zero;
                          final total = player.duration ?? Duration.zero;
                          return Slider(
                            value: position.inMilliseconds
                                .clamp(0, total.inMilliseconds)
                                .toDouble(),
                            max: total.inMilliseconds.toDouble(),
                            onChanged: (value) {
                              player.seek(Duration(milliseconds: value.toInt()));
                            },
                          );
                        },
                      ),
                    ),
                    StreamBuilder<Duration>(
                      stream: player.positionStream,
                      builder: (context, snapshot) {
                        final pos = snapshot.data ?? Duration.zero;
                        final total = player.duration ?? Duration.zero;
                        String format(Duration d) =>
                            d.toString().split('.').first.padLeft(8, "0");
                        return Text(
                          "${format(pos)} / ${format(total)}",
                          style: const TextStyle(fontSize: 12),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}