import 'package:equatable/equatable.dart'; // <-- IMPORT EQUATABLE
import '../../domain/entities/product.dart';

// The class now extends Equatable
class ProductModel extends Product with EquatableMixin {
  ProductModel({
    required String id,
    required String name,
    required String description,
    required double price,
    required String imageUrl,
  }) : super(
          id: id,
          name: name,
          description: description,
          price: price,
          imageUrl: imageUrl,
        );

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      // Ensure ID is always a string
      id: json['id'].toString(),
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'],
    );
  }

  factory ProductModel.fromEntity(Product entity) {
    return ProductModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      price: entity.price,
      imageUrl: entity.imageUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
    };
  }

  // This is the magic from Equatable. It tells Dart to compare
  // ProductModel objects based on these properties.
  @override
  List<Object?> get props => [id, name, description, price, imageUrl];
}
