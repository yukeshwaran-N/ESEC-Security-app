class SecurityGuard {
  final String id;
  final String guardId;
  final String name;
  final String email;
  final String gateAssigned;
  final String shiftTiming;

  SecurityGuard({
    required this.id,
    required this.guardId,
    required this.name,
    required this.email,
    required this.gateAssigned,
    required this.shiftTiming,
  });

  factory SecurityGuard.fromJson(Map<String, dynamic> json) {
    return SecurityGuard(
      id: json['id']?.toString() ?? '',
      guardId: json['guard_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      gateAssigned: json['gate_assigned']?.toString() ?? 'Main Gate',
      shiftTiming: json['shift_timing']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'guard_id': guardId,
      'name': name,
      'email': email,
      'gate_assigned': gateAssigned,
      'shift_timing': shiftTiming,
    };
  }
}
