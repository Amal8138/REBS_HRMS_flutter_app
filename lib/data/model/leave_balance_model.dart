
class LeaveBalanceModel {
  final int casual;
  final int sick;

  LeaveBalanceModel({
    required this.casual,
    required this.sick,
  });

  factory LeaveBalanceModel.fromJson(Map<String, dynamic> json) {
    return LeaveBalanceModel(
      casual: (json['CASUAL']['available'] as num).toInt(),
      sick: (json['SICK']['available'] as num).toInt(),
    );
  }
}
