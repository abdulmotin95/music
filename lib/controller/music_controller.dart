import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:just_audio/just_audio.dart';

class MusicController {

  static final MusicController _instance = MusicController._internal();
  factory MusicController() => _instance;
  MusicController._internal() {

    _audioPlayer.currentIndexStream.listen((index) {
      if (index != null && _currentPlaylist.isNotEmpty) {
        _addToRecentlyPlayed(_currentPlaylist[index]);
      }
    });
  }

  final OnAudioQuery _audioQuery = OnAudioQuery();
  final AudioPlayer _audioPlayer = AudioPlayer();

  AudioPlayer get audioPlayer => _audioPlayer;


  Stream<int?> get currentIndexStream => _audioPlayer.currentIndexStream;
  

  Stream<PlayerState> get playerStateStream => _audioPlayer.playerStateStream;


  List<SongModel> _currentPlaylist = [];
  List<SongModel> get currentPlaylist => _currentPlaylist;


  final ValueNotifier<List<SongModel>> recentlyPlayedNotifier = ValueNotifier<List<SongModel>>([]);
  List<SongModel> get recentlyPlayed => recentlyPlayedNotifier.value;

  void _addToRecentlyPlayed(SongModel song) {
    List<SongModel> updatedList = List.from(recentlyPlayedNotifier.value);
    

    updatedList.removeWhere((item) => item.id == song.id);
    updatedList.insert(0, song);
    

    if (updatedList.length > 20) {
      updatedList.removeLast();
    }
    
    recentlyPlayedNotifier.value = updatedList;
  }

  Future<bool> requestPermission() async {
    PermissionStatus status = await Permission.storage.request();
    if (status.isDenied) {
      status = await Permission.audio.request();
    }
    return status.isGranted;
  }

  Future<List<SongModel>> fetchSongs() async {
    return await _audioQuery.querySongs(
      sortType: null,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
  }

  Future<bool> deleteSong(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print("Error deleting file: $e");
      return false;
    }
  }

  Future<void> playPlaylist(List<SongModel> songs, int initialIndex) async {
    try {
      _currentPlaylist = songs;
      final playlist = ConcatenatingAudioSource(
        children: songs.map((song) => AudioSource.uri(Uri.parse(song.uri!))).toList(),
      );
      await _audioPlayer.setAudioSource(playlist, initialIndex: initialIndex);
      _audioPlayer.play();
    } catch (e) {
      print("Error playing playlist: $e");
    }
  }

  Future<void> playSong(SongModel song) async {
    try {
      _currentPlaylist = [song];
      await _audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(song.uri!)));
      _audioPlayer.play();
    } catch (e) {
      print("Error playing song: $e");
    }
  }

  void pauseSong() {
    _audioPlayer.pause();
  }
  
  void resumeSong() {
    _audioPlayer.play();
  }

  void playNext() => _audioPlayer.seekToNext();
  void playPrevious() => _audioPlayer.seekToPrevious();

  void toggleRepeat() {
    if (_audioPlayer.loopMode == LoopMode.off) {
      _audioPlayer.setLoopMode(LoopMode.one);
    } else {
      _audioPlayer.setLoopMode(LoopMode.off);
    }
  }

  void toggleShuffle() {
    _audioPlayer.setShuffleModeEnabled(!_audioPlayer.shuffleModeEnabled);
  }
}