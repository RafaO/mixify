import 'package:flutter/material.dart';
import 'package:mixafy/api_service.dart';
import 'package:mixafy/entities/artist.dart';
import 'package:mixafy/entities/selectable_item.dart';
import 'package:mixafy/l10n/app_localizations.dart';
import 'package:mixafy/theme.dart';
import 'package:mixafy/widgets/cover_art.dart';
import 'package:mixafy/widgets/message_view.dart';

class ItemsSelector extends StatefulWidget {
  final APIService apiService;
  final ValueChanged<List<SelectableItem>> onSelectionChanged;
  final List<SelectableItem> alreadySelectedItems;

  const ItemsSelector({
    super.key,
    required this.apiService,
    required this.onSelectionChanged,
    required this.alreadySelectedItems,
  });

  @override
  State<ItemsSelector> createState() => _ItemsSelectorState();
}

class _ItemsSelectorState extends State<ItemsSelector> {
  late final List<SelectableItem> _selected =
      List.of(widget.alreadySelectedItems);

  void _toggle(SelectableItem item) {
    setState(() {
      if (!_selected.remove(item)) _selected.add(item);
    });
    widget.onSelectionChanged(List.of(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Text(l10n.selectorTitle),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: screenPadding),
              child: Image.asset('assets/Spotify_Primary_Logo_RGB_Green.png',
                  height: 28, semanticLabel: 'Spotify'),
            ),
          ],
          bottom: TabBar(
            tabs: [Tab(text: l10n.playlists), Tab(text: l10n.artists)],
          ),
        ),
        body: TabBarView(
          children: [
            SelectableList(
              fetchItems: widget.apiService.fetchPlaylists,
              selectedItems: _selected,
              onToggleSelection: _toggle,
              searchHint: l10n.searchPlaylists,
              emptyMessage: l10n.noPlaylists,
            ),
            SelectableList(
              fetchItems: widget.apiService.getUserSavedArtists,
              selectedItems: _selected,
              onToggleSelection: _toggle,
              searchHint: l10n.searchArtists,
              emptyMessage: l10n.noArtists,
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(
              screenPadding, 8, screenPadding, screenPadding),
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.selectorDone(_selected.length)),
          ),
        ),
      ),
    );
  }
}

class SelectableList extends StatefulWidget {
  final Future<List<SelectableItem>> Function() fetchItems;
  final List<SelectableItem> selectedItems;
  final ValueChanged<SelectableItem> onToggleSelection;
  final String searchHint;
  final String emptyMessage;

  const SelectableList({
    super.key,
    required this.fetchItems,
    required this.selectedItems,
    required this.onToggleSelection,
    required this.searchHint,
    required this.emptyMessage,
  });

  @override
  State<SelectableList> createState() => _SelectableListState();
}

class _SelectableListState extends State<SelectableList>
    with AutomaticKeepAliveClientMixin {
  final _search = TextEditingController();

  /// Null while loading.
  List<SelectableItem>? _items;
  bool _failed = false;

  // Keeps the list and the search when the user changes tab.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    try {
      final items = await widget.fetchItems();
      if (mounted) setState(() => _items = items);
    } catch (e) {
      debugPrint('Could not load the list: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() => _failed = false);
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Padding(
          padding:
              const EdgeInsets.fromLTRB(screenPadding, 16, screenPadding, 8),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: widget.searchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: AppLocalizations.of(context).clearSearch,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(_search.clear),
                    ),
            ),
          ),
        ),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildContent() {
    final l10n = AppLocalizations.of(context);
    if (_failed) {
      return MessageView(
        icon: Icons.cloud_off_rounded,
        title: l10n.listErrorTitle,
        message: l10n.listErrorMessage,
        actionLabel: l10n.tryAgain,
        onAction: _retry,
      );
    }
    final items = _items;
    if (items == null) return const Center(child: CircularProgressIndicator());

    final query = _search.text.trim().toLowerCase();
    final visible =
        items.where((i) => i.name.toLowerCase().contains(query)).toList();
    if (visible.isEmpty) {
      return MessageView(
        icon: Icons.search_off_rounded,
        title: l10n.noResultsTitle,
        message: items.isEmpty
            ? widget.emptyMessage
            : l10n.noResults(_search.text.trim()),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: visible.length,
      itemBuilder: (_, index) => _ItemTile(
        item: visible[index],
        isSelected: widget.selectedItems.contains(visible[index]),
        onTap: () => widget.onToggleSelection(visible[index]),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final SelectableItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _ItemTile(
      {required this.item, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: screenPadding, vertical: 4),
      selected: isSelected,
      selectedTileColor: colors.primary.withValues(alpha: 0.10),
      leading: SizedBox.square(
        dimension: 52,
        child: CoverArt(item.imageUrl, radius: 4, isCircle: item is Artist),
      ),
      title: Text(
        item.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontWeight: FontWeight.w600, color: colors.onSurface),
      ),
      trailing: Icon(
        isSelected ? Icons.check_circle_rounded : Icons.add_circle_outline,
        color: isSelected ? colors.primary : colors.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
