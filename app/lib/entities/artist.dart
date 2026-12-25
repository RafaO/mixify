import 'package:mixafy/entities/selectable_item.dart';

class Artist implements SelectableItem {
  @override
  final String id;
  @override
  final String name;
  @override
  final String? imageUrl;
  @override
  final String? description;
  @override
  final String? spotifyUrl;

  Artist(
    this.id, {
    required this.name,
    required this.imageUrl,
    required this.spotifyUrl,
    this.description,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Artist && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
