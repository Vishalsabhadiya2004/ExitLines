import 'dart:convert';

import 'shape.dart';

/// A group of shapes, such as Animals or Gujarati letters.
class ShapeCategory {
  const ShapeCategory({required this.id, required this.nameEn, required this.nameGu});

  final String id;
  final String nameEn;
  final String nameGu;
}

/// Every shape the game knows, read from assets/shapes/shapes.json.
class ShapeCatalog {
  ShapeCatalog({required this.shapes, required this.categories}) : _byId = {for (final s in shapes) s.id: s};

  factory ShapeCatalog.fromJson(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final resolution = json['resolution'] as int;
    return ShapeCatalog(
      shapes: [
        for (final s in (json['shapes'] as List).cast<Map<String, dynamic>>())
          Shape(
            id: s['id'] as String,
            nameEn: s['en'] as String,
            nameGu: s['gu'] as String,
            category: s['category'] as String,
            isLetter: s['isLetter'] as bool,
            canFlip: s['canFlip'] as bool,
            canRotate: s['canRotate'] as bool,
            canHaveHole: s['canHaveHole'] as bool,
            minBoard: s['minBoard'] as int,
            resolution: resolution,
            bits: base64Decode(s['mask'] as String),
          ),
      ],
      categories: [
        for (final c in (json['categories'] as List).cast<Map<String, dynamic>>())
          ShapeCategory(id: c['id'] as String, nameEn: c['en'] as String, nameGu: c['gu'] as String),
      ],
    );
  }

  final List<Shape> shapes;
  final List<ShapeCategory> categories;
  final Map<String, Shape> _byId;

  Shape byId(String id) => _byId[id] ?? (throw ArgumentError.value(id, 'id', 'Unknown shape'));

  Shape? tryById(String id) => _byId[id];

  /// Pictures whose English or Gujarati name contains [query], exact names first.
  List<Shape> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final matches = shapes.where(
      (s) => !s.isLetter && (s.nameEn.toLowerCase().contains(q) || s.nameGu.contains(q) || s.id.contains(q)),
    );
    bool exact(Shape s) => s.nameEn.toLowerCase() == q || s.nameGu == q;
    return [...matches.where(exact), ...matches.where((s) => !exact(s))];
  }
}
