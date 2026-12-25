import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:mixafy/api_service.dart';
import 'package:mixafy/entities/mix.dart';
import 'package:mixafy/entities/selectable_item.dart';
import 'package:mixafy/entities/time_range.dart';
import 'package:mixafy/item_card.dart';
import 'package:mixafy/items_selector.dart';
import 'package:mixafy/l10n/app_localizations.dart';
import 'package:mixafy/mix_list_screen.dart';
import 'package:mixafy/save_mix.dart';
import 'package:mixafy/spotify_helper.dart';
import 'package:mixafy/theme.dart';
import 'package:mixafy/utils.dart';
import 'package:mixafy/widgets/message_view.dart';

class ItemsGrid extends StatefulWidget {
  final APIService apiService;

  const ItemsGrid({super.key, required this.apiService});

  @override
  State<ItemsGrid> createState() => _ItemsGridState();
}

class _ItemsGridState extends State<ItemsGrid> {
  static final _timeRanges = [
    TimeRange.oneMonth(),
    TimeRange.threeMonths(),
    TimeRange.oneYear(),
    TimeRange.forever(),
  ];

  List<SelectableItem> _items = [];
  TimeRange _timeRange = TimeRange.oneMonth();
  bool _includeSavedTracks = false;
  bool _isStarting = false;

  int get _sourceCount => _items.length + (_includeSavedTracks ? 1 : 0);

  bool get _canPlay => _sourceCount > 0 && !_isStarting;

  String _summary(AppLocalizations l10n) =>
      l10n.mixSummary(_sourceCount, _timeRange.description(l10n));

  Future<void> _play() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _isStarting = true);
    try {
      final result =
          await SpotifyHelper(apiService: widget.apiService, l10n: l10n)
              .playMix(_items, _timeRange, _includeSavedTracks);
      if (!mounted) return;
      if (result.isSuccess) {
        _showMessage(l10n.mixPlaying);
      } else {
        _showError(result.error!);
      }
    } catch (e) {
      debugPrint("Error playing mix: $e");
      // The app already went back to login.
      if (!mounted || isSessionExpired(e)) return;
      if (isPremiumRequired(e)) {
        showMixafyDialog(
          context: context,
          title: l10n.premiumRequiredTitle,
          message: l10n.premiumRequiredMessage,
        );
      } else {
        _showError(describePlaybackError(e, l10n));
      }
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = await askMixName(context, summary: _summary(l10n));
    if (name == null) return;
    try {
      await Mix(
        mixName: name,
        userId: "me",
        // TODO
        items: _items,
        includeSavedTracks: _includeSavedTracks,
        timeRange: _timeRange,
      ).save();
      if (mounted) _showMessage(l10n.mixSaved(name));
    } catch (e, s) {
      debugPrint("Error saving mix: $e");
      FirebaseCrashlytics.instance.recordError(e, s);
      if (mounted) _showMessage(l10n.saveMixError);
    }
  }

  Future<void> _openSavedMixes() async {
    final mixes = await Mix.loadAllMixes();
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MixListScreen(
        mixes: mixes,
        onMixSelected: (mix) => setState(() {
          _items = List.of(mix.items);
          _timeRange = mix.timeRange;
          _includeSavedTracks = mix.includeSavedTracks;
        }),
      ),
    ));
  }

  void _openSelector() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ItemsSelector(
        apiService: widget.apiService,
        alreadySelectedItems: _items,
        onSelectionChanged: (items) => setState(() => _items = items),
      ),
    ));
  }

  void _showMessage(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _showError(String message) => showMixafyDialog(
      context: context,
      title: AppLocalizations.of(context).playErrorTitle,
      message: message);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mixafy'),
        actions: [
          IconButton(
            tooltip: l10n.saveMixTitle,
            icon: const Icon(Icons.bookmark_add_outlined),
            onPressed: _canPlay ? _save : null,
          ),
          IconButton(
            tooltip: l10n.savedMixes,
            icon: const Icon(Icons.library_music_outlined),
            onPressed: _isStarting ? null : _openSavedMixes,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IgnorePointer(
        ignoring: _isStarting,
        child: AnimatedOpacity(
          opacity: _isStarting ? 0.4 : 1,
          duration: const Duration(milliseconds: 200),
          child: _buildContent(context),
        ),
      ),
      bottomNavigationBar: _PlayBar(
        summary: _sourceCount == 0 ? null : _summary(l10n),
        isStarting: _isStarting,
        onPlay: _canPlay ? _play : null,
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    screenPadding, 12, screenPadding, 10),
                child: Text(l10n.timeRangeTitle,
                    style: theme.textTheme.titleMedium),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: screenPadding),
                child: Row(
                  spacing: 8,
                  children: [
                    for (final range in _timeRanges)
                      ChoiceChip(
                        label: Text(range.label(l10n)),
                        selected: range == _timeRange,
                        onSelected: (_) => setState(() => _timeRange = range),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    screenPadding, 20, screenPadding, 0),
                child: Card(
                  child: SwitchListTile(
                    secondary: Icon(Icons.favorite_rounded,
                        color: theme.colorScheme.primary),
                    title: Text(l10n.includeLikedSongs,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    value: _includeSavedTracks,
                    onChanged: (value) =>
                        setState(() => _includeSavedTracks = value),
                  ),
                ),
              ),
              if (_items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      screenPadding, 24, screenPadding, 12),
                  child:
                      Text(l10n.inYourMix, style: theme.textTheme.titleMedium),
                ),
            ],
          ),
        ),
        if (_items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: MessageView(
              icon: Icons.queue_music_rounded,
              title: l10n.emptyMixTitle,
              message: l10n.emptyMixMessage,
              actionLabel: l10n.addMusic,
              onAction: _openSelector,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
                screenPadding, 0, screenPadding, screenPadding),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.84,
              ),
              itemCount: _items.length + 1,
              itemBuilder: (_, index) => index == _items.length
                  ? _AddCard(onTap: _openSelector)
                  : ItemCard(
                      item: _items[index],
                      onRemove: (item) => setState(() => _items.remove(item)),
                    ),
            ),
          ),
      ],
    );
  }
}

class _AddCard extends StatelessWidget {
  final VoidCallback onTap;

  const _AddCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant, width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, size: 36, color: colors.primary),
            const SizedBox(height: 4),
            Text(AppLocalizations.of(context).addMusic,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _PlayBar extends StatelessWidget {
  final String? summary;
  final bool isStarting;
  final VoidCallback? onPlay;

  const _PlayBar(
      {required this.summary, required this.isStarting, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding:
              const EdgeInsets.fromLTRB(screenPadding, 12, screenPadding, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (summary != null) ...[
                Text(
                  isStarting ? l10n.preparingMixNote : summary!,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
              ],
              FilledButton.icon(
                onPressed: onPlay,
                icon: isStarting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Image.asset(
                        'assets/Spotify_Icon_CMYK_Black.png',
                        width: 24,
                        excludeFromSemantics: true,
                        opacity:
                            AlwaysStoppedAnimation(onPlay == null ? 0.4 : 1),
                      ),
                label:
                    Text(isStarting ? l10n.preparingMix : l10n.playOnSpotify),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
