import 'package:flutter/material.dart';
import 'package:mixafy/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> openSpotify() async {
  const spotifyUri = "spotify://";

  if (await canLaunchUrl(Uri.parse(spotifyUri))) {
    await launchUrl(Uri.parse(spotifyUri));
    return true;
  }
  return false;
}

void showMixafyDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? assetImage,
  String? primaryButtonText,
  VoidCallback? onPrimaryPressed,
  String? secondaryButtonText,
  VoidCallback? onSecondaryPressed,
}) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        children: [
          if (assetImage != null) ...[
            Image.asset(assetImage, height: 24),
            const SizedBox(width: 10),
          ],
          Flexible(child: Text(title)),
        ],
      ),
      content: Text(message),
      actions: [
        if (secondaryButtonText != null)
          TextButton(
            onPressed: onSecondaryPressed ?? () => Navigator.of(context).pop(),
            child: Text(secondaryButtonText),
          ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(80, 44)),
          onPressed: onPrimaryPressed ?? () => Navigator.of(context).pop(),
          child: Text(primaryButtonText ?? AppLocalizations.of(context).ok),
        ),
      ],
    ),
  );
}
