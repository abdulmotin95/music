import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../core/app_color.dart';

class SelectSongsScreen extends StatefulWidget {
  final PlaylistModel playlist;
  final List<SongModel> allSongs;

  const SelectSongsScreen({
    super.key,
    required this.playlist,
    required this.allSongs,
  });

  @override
  State<SelectSongsScreen> createState() => _SelectSongsScreenState();
}

class _SelectSongsScreenState extends State<SelectSongsScreen> {
  final Set<int> _selectedSongIds = {};
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Select Songs',
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_selectedSongIds.isNotEmpty)
            TextButton(
              onPressed: _isSaving ? null : _doneSelection,
              child: _isSaving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primaryPink,
                ),
              )
                  : const Text(
                'DONE',
                style: TextStyle(
                  color: AppColors.primaryPink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: ListView.builder(
        itemCount: widget.allSongs.length,
        itemBuilder: (context, index) {
          final song = widget.allSongs[index];
          final isSelected = _selectedSongIds.contains(song.id);

          return ListTile(
            leading: QueryArtworkWidget(
              id: song.id,
              type: ArtworkType.AUDIO,
              nullArtworkWidget:
              const Icon(Icons.music_note, color: AppColors.primaryPink),
            ),
            title: Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white),
            ),
            subtitle: Text(
              song.artist ?? 'Unknown',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            trailing: Checkbox(
              value: isSelected,
              activeColor: AppColors.primaryPink,
              checkColor: Colors.white,
              onChanged: (value) {
                setState(() {
                  value == true
                      ? _selectedSongIds.add(song.id)
                      : _selectedSongIds.remove(song.id);
                });
              },
            ),
            onTap: () {
              setState(() {
                isSelected
                    ? _selectedSongIds.remove(song.id)
                    : _selectedSongIds.add(song.id);
              });
            },
          );
        },
      ),
    );
  }

  void _doneSelection() {
    setState(() => _isSaving = true);


    Navigator.pop(context, _selectedSongIds.toList());
  }
}