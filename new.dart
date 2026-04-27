// C:/Users/Motin/StudioProjects/music_app/lib/screen/home_screen.dart-er moddhe update kora hoyeche
onLongPress: () {showDialog
(
context: context,
builder: (context) => AlertDialog(
backgroundColor: AppColors.cardBg,
title: const Text('Delete Playlist?', style: TextStyle(color: Colors.white)),
content: Text('Are you sure you want to delete "${playlist.playlist}"?',
style: const TextStyle(color: Colors.white70)),
actions: [
TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
TextButton(
onPressed: () async {
// Delete operation
bool success = await _musicController.deletePlaylist(playlist.id);
if (mounted) {
Navigator.pop(context); // Dialog bondho hobe
if (success) {
await _loadData(); // List refresh hobe
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Playlist deleted successfully')),
);
} else {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Failed to delete playlist')),
);
}
}
},
child: const Text('DELETE', style: TextStyle(color: Colors.red)),
),
],
),
);
}
,