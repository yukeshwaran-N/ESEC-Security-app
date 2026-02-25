class Student {
  final String id;
  final String studentId;
  final String name;
  final String rollNumber;
  final String department;
  final String departmentCode;
  final String hostelName;
  final String roomNumber;
  final String email;
  final String phone;
  final String? parentPhone;

  Student({
    required this.id,
    required this.studentId,
    required this.name,
    required this.rollNumber,
    required this.department,
    required this.departmentCode,
    required this.hostelName,
    required this.roomNumber,
    required this.email,
    required this.phone,
    this.parentPhone,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      rollNumber: json['roll_number']?.toString() ?? '',
      department: json['department']?.toString() ?? '',
      departmentCode: json['department_code']?.toString() ?? '',
      hostelName: json['hostel_name']?.toString() ?? '',
      roomNumber: json['room_number']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      parentPhone: json['parent_phone']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'name': name,
      'roll_number': rollNumber,
      'department': department,
      'department_code': departmentCode,
      'hostel_name': hostelName,
      'room_number': roomNumber,
      'email': email,
      'phone': phone,
      'parent_phone': parentPhone,
    };
  }
}
