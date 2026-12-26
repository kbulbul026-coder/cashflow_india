class Dream {
  const Dream({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.cost,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final int cost;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Dream && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
