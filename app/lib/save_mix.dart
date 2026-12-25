import 'package:flutter/material.dart';
import 'package:mixafy/l10n/app_localizations.dart';
import 'package:mixafy/theme.dart';

/// Asks for a name. Returns null if the user closes the sheet.
Future<String?> askMixName(BuildContext context, {required String summary}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _SaveMixSheet(summary: summary),
    );

class _SaveMixSheet extends StatefulWidget {
  final String summary;

  const _SaveMixSheet({required this.summary});

  @override
  State<_SaveMixSheet> createState() => _SaveMixSheetState();
}

class _SaveMixSheetState extends State<_SaveMixSheet> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(screenPadding, 0, screenPadding,
          screenPadding + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.saveMixTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(widget.summary,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(hintText: l10n.mixNameHint),
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: _name,
            builder: (_, __) => FilledButton(
              onPressed: _name.text.trim().isEmpty ? null : _save,
              child: Text(l10n.save),
            ),
          ),
        ],
      ),
    );
  }
}
