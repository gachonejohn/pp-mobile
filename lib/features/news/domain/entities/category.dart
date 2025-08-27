class Category {
  final int id;
  final String name;
  final String slug;
  final String description;
  final int articlesCount;

  const Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.articlesCount,
  });
}