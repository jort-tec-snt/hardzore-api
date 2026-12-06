import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants.dart';
import '../../domain/api_exception.dart';
import '../../domain/entities/product.dart';

/// Consume la API REST de DummyJSON: GET, POST, PUT y DELETE con JSON.
class ProductApiService {
  ProductApiService([Dio? dio])
    : _dio =
          dio ??
          (Dio(
            BaseOptions(
              baseUrl: ApiConstants.baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          )..interceptors.addAll([if (kDebugMode) _logger]));

  final Dio _dio;

  /// Solo en modo debug: deja en la consola cada petición y su respuesta.
  static Interceptor get _logger => InterceptorsWrapper(
    onRequest: (options, handler) {
      debugPrint('[API] -> ${options.method} ${options.uri}');
      handler.next(options);
    },
    onResponse: (response, handler) {
      debugPrint(
        '[API] <- ${response.statusCode} '
        '${response.requestOptions.method} ${response.requestOptions.path}',
      );
      handler.next(response);
    },
    onError: (error, handler) {
      debugPrint(
        '[API] !! ${error.requestOptions.method} '
        '${error.requestOptions.path} ${error.response?.statusCode ?? error.type.name}',
      );
      handler.next(error);
    },
  );

  Future<List<Product>> fetchCatalog() async {
    try {
      // Las categorías se piden en paralelo.
      final lists = await Future.wait(
        ApiConstants.categories.map(_fetchCategory),
      );
      return lists.expand((list) => list).toList();
    } on DioException catch (e) {
      throw _wrap(e);
    }
  }

  /// POST /products/add. Devuelve el id que asignó la API.
  Future<int> create(Product product) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/products/add',
        data: productToJson(product),
      );
      return response.data?['id'] as int;
    } on DioException catch (e) {
      throw _wrap(e);
    }
  }

  /// PUT /products/{id}.
  Future<void> update(int apiId, Product product) async {
    try {
      await _dio.put<void>('/products/$apiId', data: productToJson(product));
    } on DioException catch (e) {
      throw _wrap(e);
    }
  }

  /// DELETE /products/{id}.
  Future<void> delete(int apiId) async {
    try {
      await _dio.delete<void>('/products/$apiId');
    } on DioException catch (e) {
      throw _wrap(e);
    }
  }

  ApiException _wrap(DioException e) =>
      ApiException(_describe(e), statusCode: e.response?.statusCode);

  Future<List<Product>> _fetchCategory(String category) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/products/category/$category',
      queryParameters: {'limit': 0},
    );
    final items = response.data?['products'] as List<dynamic>? ?? [];
    return items
        .map((json) => productFromJson(json as Map<String, dynamic>))
        .toList();
  }

  String _describe(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout => 'La API tardó demasiado en responder.',
      DioExceptionType.connectionError => 'Sin conexión a Internet.',
      DioExceptionType.badResponse =>
        'La API respondió con error ${e.response?.statusCode}.',
      _ => 'No se pudo consultar la API.',
    };
  }
}

/// Convierte el JSON de la API en la entidad del dominio.
Product productFromJson(Map<String, dynamic> json) {
  return Product(
    apiId: json['id'] as int,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    brand: json['brand'] as String? ?? 'Genérico',
    category: json['category'] as String,
    price: (json['price'] as num).toDouble(),
    stock: json['stock'] as int? ?? 0,
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    imageUrl: json['thumbnail'] as String? ?? '',
  );
}

/// Cuerpo JSON que se envía a la API (inverso de [productFromJson]).
Map<String, Object?> productToJson(Product product) {
  return {
    'title': product.title,
    'description': product.description,
    'brand': product.brand,
    'category': product.category,
    'price': product.price,
    'stock': product.stock,
    'thumbnail': product.imageUrl,
  };
}
