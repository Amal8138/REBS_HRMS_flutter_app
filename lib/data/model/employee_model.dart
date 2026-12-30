
class EmployeeModel {
  final String id;
  final String name;
  final String department;
  final String designation;

  EmployeeModel({
    required this.id,
    required this.name,
    required this.department,
    required this.designation,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      department: json['department'] ?? '',
      designation: json['designation'] ?? '',
    );
  }
}