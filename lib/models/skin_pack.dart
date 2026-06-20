import 'dart:convert';
import 'package:flutter/services.dart';

class SkinPack {
  final String name;
  final String author;
  final int tileSize;
  final Map<String, String> tiles;
  final String packId;

  SkinPack({
    required this.name,
    required this.author,
    required this.tileSize,
    required this.tiles,
    required this.packId,
  });

  static Future<SkinPack> load(String packId) async {
    final jsonStr = await rootBundle.loadString('assets/packs/$packId/pack.json');
    final json = jsonDecode(jsonStr);
    return SkinPack(
      name: json['name'],
      author: json['author'],
      tileSize: json['tileSize'],
      tiles: Map<String, String>.from(json['tiles']),
      packId: packId,
    );
  }

  // Résout le chemin d'une texture avec fallback vers classic
  String resolve(String key, {String fallbackPack = 'classic'}) {
    if (tiles.containsKey(key)) {
      return 'assets/packs/$packId/${tiles[key]}';
    }
    // fallback vers classic
    return 'assets/packs/$fallbackPack/$key.png';
  }
}