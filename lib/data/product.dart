// การสร้าง Data Model
class Product {
  // properties
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;

  // constructor
  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
  });

  // keyword factory for convert json
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
      price: json['price'],
      description: json['description'],
      category: json['category'],
      image: json['image'],
    );
  }
}
