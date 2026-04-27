import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:just_audio/just_audio.dart';
import '../controller/music_controller.dart';
import '../core/app_color.dart';

class NowPlayingScreen extends StatefulWidget {
  final List<SongModel> songs;
  final int initialIndex;
  final MusicController controller;

  const NowPlayingScreen({
    super.key,
    required this.songs,
    required this.initialIndex,
    required this.controller,
  });

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  bool _isPlaying = true;
  LoopMode _loopMode = LoopMode.off;
  bool _isShuffle = false;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    _playCurrentPlaylist();


    widget.controller.audioPlayer.playingStream.listen((playing) {
      if (mounted) setState(() => _isPlaying = playing);
    });

    widget.controller.audioPlayer.loopModeStream.listen((mode) {
      if (mounted) setState(() => _loopMode = mode);
    });

    widget.controller.audioPlayer.shuffleModeEnabledStream.listen((enabled) {
      if (mounted) setState(() => _isShuffle = enabled);
    });


    widget.controller.audioPlayer.currentIndexStream.listen((index) {
      if (mounted && index != null) {
        setState(() => _currentIndex = index);
      }
    });
  }

  void _playCurrentPlaylist() {
    widget.controller.playPlaylist(widget.songs, widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = widget.songs[_currentIndex];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('NOW PLAYING',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14, letterSpacing: 2)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Center(
              child: Container(
                height: 300,
                width: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryPink.withValues(alpha: 0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: QueryArtworkWidget(
                    id: currentSong.id,
                    type: ArtworkType.AUDIO,
                    artworkHeight: 300,
                    artworkWidth: 300,
                    nullArtworkWidget: Container(
                      color: AppColors.cardBg,
                      child: const Icon(Icons.music_note, size: 100, color: AppColors.primaryPink),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),


            Text(
              currentSong.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              currentSong.artist ?? 'Unknown Artist',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),

            const SizedBox(height: 40),


            StreamBuilder<Duration>(
              stream: widget.controller.audioPlayer.positionStream,
              builder: (context, snapshot) {
                final position = snapshot.data ?? Duration.zero;
                final total = widget.controller.audioPlayer.duration ?? Duration.zero;

                return Column(
                  children: [
                    Slider(
                      activeColor: AppColors.primaryPink,
                      inactiveColor: AppColors.divider,
                      value: position.inSeconds.toDouble(),
                      max: total.inSeconds.toDouble() > 0 ? total.inSeconds.toDouble() : 1.0,
                      onChanged: (value) {
                        widget.controller.audioPlayer.seek(Duration(seconds: value.toInt()));
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_formatDuration(position), style: const TextStyle(color: AppColors.textSecondary)),
                          Text(_formatDuration(total), style: const TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 30),


            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(Icons.shuffle,
                      color: _isShuffle ? AppColors.primaryPink : AppColors.iconColor),
                  onPressed: () => widget.controller.toggleShuffle(),
                ),
                IconButton(
                  icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 45),
                  onPressed: () => widget.controller.playPrevious(),
                ),
                GestureDetector(
                  onTap: () {
                    if (_isPlaying) {
                      widget.controller.pauseSong();
                    } else {
                      widget.controller.audioPlayer.play();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryPink,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 45),
                  onPressed: () => widget.controller.playNext(),
                ),
                IconButton(
                  icon: Icon(
                      _loopMode == LoopMode.one ? Icons.repeat_one : Icons.repeat,
                      color: _loopMode != LoopMode.off ? AppColors.primaryPink : AppColors.iconColor),
                  onPressed: () => widget.controller.toggleRepeat(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }
}