class Meal {
  const Meal(
      {required this.mealType,
      required this.title,
      required this.displayTitle,
      required this.price});

  final String mealType;
  final String title;
  final String displayTitle;
  final int price;

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
        mealType: json['meal_type'],
        title: json['title'],
        displayTitle: json['display_title'],
        price: json['price']);
  }
}
