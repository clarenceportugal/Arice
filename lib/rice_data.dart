class RiceData {
  // Local cache that syncs with Firebase
  // Start with empty list - will be populated from Firebase
  static List<RiceType> riceTypes = [];

  // These methods are kept for backward compatibility but now delegate to Firebase
  static void addRiceType(String name, double price) {
    riceTypes.add(RiceType(name: name, price: price));
  }

  static void updateRicePrice(int index, double price) {
    if (index >= 0 && index < riceTypes.length) {
      riceTypes[index].price = price;
    }
  }

  static void removeRiceType(int index) {
    if (index >= 0 && index < riceTypes.length) {
      riceTypes.removeAt(index);
    }
  }
}

class RiceType {
  String name;
  double price;

  RiceType({required this.name, required this.price});
}

