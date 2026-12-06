/// Entidad de negocio: no sabe nada de SQLite, HTTP ni widgets.
class Product {
  const Product({
    this.id,
    this.apiId,
    required this.title,
    required this.description,
    required this.brand,
    required this.category,
    required this.price,
    required this.stock,
    this.rating = 0,
    this.imageUrl = '',
  });

  /// Clave local (SQLite). Es null mientras el producto no se guarde.
  final int? id;

  /// Identificador en la API. Es null si el producto se creó en el móvil.
  final int? apiId;

  final String title;
  final String description;
  final String brand;
  final String category;
  final double price;
  final int stock;
  final double rating;
  final String imageUrl;

  Product copyWith({
    int? id,
    int? apiId,
    String? title,
    String? description,
    String? brand,
    String? category,
    double? price,
    int? stock,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      apiId: apiId ?? this.apiId,
      title: title ?? this.title,
      description: description ?? this.description,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      rating: rating,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
