import '../../domain/entities/product.dart';

/// Convierte entre una fila de SQLite (Map) y la entidad [Product].
Product productFromRow(Map<String, Object?> row) {
  return Product(
    id: row['id'] as int,
    apiId: row['api_id'] as int?,
    title: row['title'] as String,
    description: row['description'] as String,
    brand: row['brand'] as String,
    category: row['category'] as String,
    price: (row['price'] as num).toDouble(),
    stock: row['stock'] as int,
    rating: (row['rating'] as num).toDouble(),
    imageUrl: row['image_url'] as String,
  );
}

Map<String, Object?> productToRow(Product product) {
  return {
    'api_id': product.apiId,
    'title': product.title,
    'description': product.description,
    'brand': product.brand,
    'category': product.category,
    'price': product.price,
    'stock': product.stock,
    'rating': product.rating,
    'image_url': product.imageUrl,
    'updated_at': DateTime.now().toIso8601String(),
  };
}
