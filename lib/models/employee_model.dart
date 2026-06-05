class Employee {
  final int employeeId;
  final String fullName;
  final String email;
  final String phone;
  final String jobTitle;
  final double salary;
  final String hireDate;

  const Employee({
    required this.employeeId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.jobTitle,
    required this.salary,
    required this.hireDate,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      employeeId: json['employee_id'],
      fullName: json['full_name'],
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      jobTitle: json['job_title'] ?? '',
      salary: double.parse(json['salary'].toString()),
      hireDate: json['hire_date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employee_id': employeeId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'job_title': jobTitle,
      'salary': salary,
      'hire_date': hireDate,
    };
  }
}
