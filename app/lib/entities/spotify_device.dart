class SpotifyDevice {
  final String id;
  final String name;
  final String type;
  final bool isActive;

  SpotifyDevice(
    this.id, {
    required this.name,
    required this.type,
    required this.isActive,
  });

  bool get isSmartphone => type.toLowerCase() == 'smartphone';
}
