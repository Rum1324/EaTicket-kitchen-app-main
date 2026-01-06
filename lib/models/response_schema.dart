class ValidationResponseSchema {
  ValidationResponseSchema(
      {required this.code,
      required this.meal,
      required this.mealDisplay,
      required this.timestamp,
      required this.msg});

  final int code;
  final String meal;
  final String mealDisplay;
  final String timestamp;
  final String msg;
}
