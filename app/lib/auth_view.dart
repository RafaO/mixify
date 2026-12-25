import 'package:flutter/material.dart';
import 'package:mixafy/l10n/app_localizations.dart';

class AuthView extends StatefulWidget {
  final Future<void> Function() onButtonPressed;

  const AuthView({super.key, required this.onButtonPressed});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  bool _isLoading = false;

  Future<void> _login() async {
    setState(() => _isLoading = true);
    await widget.onButtonPressed();
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.alphaBlend(
                  colors.primary.withValues(alpha: 0.35), colors.surface),
              colors.surface,
            ],
            stops: const [0, 0.6],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Image.asset('assets/logo/launcher-foreground.png',
                              width: 220, excludeFromSemantics: true),
                          Text('Mixafy',
                              style: theme.textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1)),
                          const SizedBox(height: 12),
                          Text(
                            l10n.loginTagline,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w400,
                                color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _isLoading ? null : _login,
                  icon: _isLoading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Image.asset('assets/Spotify_Icon_CMYK_Black.png',
                          width: 24, excludeFromSemantics: true),
                  label: Text(
                      _isLoading ? l10n.loginConnecting : l10n.loginButton),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.loginPremiumNote,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
