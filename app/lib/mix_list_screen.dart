import 'package:flutter/material.dart';
import 'package:mixafy/database_helper.dart';
import 'package:mixafy/entities/artist.dart';
import 'package:mixafy/entities/mix.dart';
import 'package:mixafy/l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteMixTitle),
        content: Text(l10n.deleteMixMessage(mix.mixName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.deleteMixError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: Text(l10n.savedMixes)),
      body: _mixes.isEmpty
          ? MessageView(
              icon: Icons.bookmark_border_rounded,
              title: l10n.noSavedMixesTitle,
              message: l10n.noSavedMixesMessage,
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
    final l10n = AppLocalizations.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final sources = [
      if (mix.includeSavedTracks) l10n.likedSongs,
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
                    Text(
                        l10n.savedMixTimeRange(mix.timeRange.description(l10n)),
                        style: muted),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.deleteMixTooltip(mix.mixName),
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
