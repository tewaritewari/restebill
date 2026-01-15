class MenuItemModel {
  int? id;
  String name;
  double price;
  double gst; // GST rate, e.g., 0.05 for 5%
  String image;
  int quantity; // Add quantity field

  MenuItemModel({
    this.id,
    required this.name,
    required this.price,
    required this.gst,
    this.image = '',
    this.quantity = 1, // Default quantity to 1
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'gst': gst,
      'image': image,
      // quantity is not stored in the menu items table
    };
  }

  factory MenuItemModel.fromMap(Map<String, dynamic> map) {
    return MenuItemModel(
      id: map['id'],
      name: map['name'],
      price: map['price'],
      gst: map['gst'],
      image: map['image'],
      quantity: map['quantity'] ?? 1, // Default quantity if not present
    );
  }
}
