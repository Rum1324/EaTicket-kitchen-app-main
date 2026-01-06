class ServiceData {
  ServiceData(
      {required this.mealName,
      required this.ticketType,
      required this.stockNum,
      required this.reservationJr,
      required this.reservationSr,
      required this.predictedSales});

  final String mealName;
  final String ticketType;
  int stockNum;
  int reservationJr;
  int reservationSr;
  int predictedSales;

  factory ServiceData.fromJson(Map<String, dynamic> json) {
    return ServiceData(
      mealName: json['display_name'],
      ticketType: json['ticket_type'],
      stockNum: json['stock_num'],
      reservationJr: json['reservation_jr'],
      reservationSr: json['reservation_sr'],
      predictedSales: json['predicted_sales'],
    );
  }
}
