import 'package:flutter/material.dart';
import 'package:mixafy/entities/artist.dart';
import 'package:mixafy/entities/selectable_item.dart';
import 'package:mixafy/l10n/app_localizations.dart';
import 'package:mixafy/widgets/cover_art.dart';

class ItemCard extends StatelessWidget {
  final SelectableItem item;
  final ValueChanged<SelectableItem> onRemove;

  const ItemCard({super.key, required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: CoverArt(item.imageUrl, isCircle: item is Artist),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).removeItem(item.name),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: theme.colorScheme.onSurfaceVariant,
                  onPressed: () => onRemove(item),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
