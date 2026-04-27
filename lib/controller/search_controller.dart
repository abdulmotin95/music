import 'package:on_audio_query/on_audio_query.dart';

class MusicSearchController {

  List<SongModel> filterSongs(List<SongModel> allSongs, String query) {
    if (query.isEmpty) {
      return allSongs;
    }
    return allSongs.where((song) {
      final title = song.title.toLowerCase();
      final artist = (song.artist ?? 'Unknown Artist').toLowerCase();
      final searchQuery = query.toLowerCase();

      return title.contains(searchQuery) || artist.contains(searchQuery);
    }).toList();
  }
}