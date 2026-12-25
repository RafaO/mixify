import 'package:flutter/material.dart';
import 'package:mixafy/database_helper.dart';
import 'package:mixafy/entities/artist.dart';
import 'package:mixafy/entities/mix.dart';
import 'package:mixafy/theme.dart';
import 'package:mixafy/widgets/cover_art.dart';
import 'package:mixafy/widgets/message_view.dart';

class MixListScreen extends StatefulWidget {
  final List<Mix> mixes;
  final ValueChanged<Mix> onMixSelected;

  const MixListScreen({
    super.key,
    required this.mixes,
    required this.onMixSelected,
  });

  @override
  State<MixListScreen> createState() => _MixListScreenState();
}

class _MixListScreenState extends State<MixListScreen> {
  late final List<Mix> _mixes = List.of(widget.mixes);

  Future<void> _delete(Mix mix) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this mix?'),
        content: Text('"${mix.mixName}" will be removed from your saved mixes. '
            'Your Spotify playlists will not change.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final deleted = await DatabaseHelper().deleteMix(mix.mixName);
    if (!mounted) return;
    if (deleted) {
      setState(() => _mixes.remove(mix));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't delete the mix")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: const Text('Saved mixes')),
      body: _mixes.isEmpty
          ? const MessageView(
              icon: Icons.bookmark_border_rounded,
              title: 'No saved mixes yet',
              message: 'Create a mix, then tap the bookmark to keep it here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(screenPadding),
              itemCount: _mixes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final mix = _mixes[index];
                return _MixTile(
                  mix: mix,
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onMixSelected(mix);
                  },
                  onDelete: () => _delete(mix),
                );
              },
            ),
    );
  }
}

class _MixTile extends StatelessWidget {
  final Mix mix;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _MixTile(
      {required this.mix, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final sources = [
      if (mix.includeSavedTracks) 'Liked songs',
      for (final item in mix.items) item.name,
    ].join(', ');
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 64,
                child: CoverArt(
                  mix.items.firstOrNull?.imageUrl,
                  isCircle: mix.items.firstOrNull is Artist,
                  placeholder: Icons.favorite_rounded,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mix.mixName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(sources,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted),
                    Text('Songs ${mix.timeRange.description}', style: muted),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete ${mix.mixName}',
                icon: const Icon(Icons.delete_outline_rounded),
                color: theme.colorScheme.onSurfaceVariant,
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
