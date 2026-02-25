import 'package:flutter/material.dart';
import 'student_model.dart';
import 'timing_constants.dart';

enum ScanResult {
  success,
  outsideTiming,
  alreadyOutside,
  alreadyInside,
  invalidToken,
  expiredToken,
  studentNotFound,
}

class ScanResponse {
  final ScanResult result;
  final Student? student;
  final String? message;
  final DateTime scanTime;
  final String? action; // 'entry' or 'exit'

  ScanResponse({
    required this.result,
    this.student,
    this.message,
    required this.scanTime,
    this.action,
  });

  bool get isSuccess => result == ScanResult.success;
  
  Color get resultColor {
    switch (result) {
      case ScanResult.success:
        return Colors.green;
      case ScanResult.outsideTiming:
        return Colors.orange;
      case ScanResult.alreadyOutside:
      case ScanResult.alreadyInside:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  
  String get resultMessage {
    if (message != null) return message!;
    
    switch (result) {
      case ScanResult.success:
        return '${action == 'entry' ? 'Entry' : 'Exit'} recorded successfully';
      case ScanResult.outsideTiming:
        return 'Outside college timing!\n${TimingConstants.getTimingMessage()}';
      case ScanResult.alreadyOutside:
        return 'Student is already outside';
      case ScanResult.alreadyInside:
        return 'Student is already inside';
      case ScanResult.invalidToken:
        return 'Invalid QR code';
      case ScanResult.expiredToken:
        return 'QR code expired';
      case ScanResult.studentNotFound:
        return 'Student not found';
      default:
        return 'Unknown error';
    }
  }
}

class OutingRequest {
  final String id;
  final String studentId;
  final String studentName;
  final String parentPhone;
  final bool parentVerified;
  final DateTime outingDate;
  final String outingTime; // Store as string to avoid TimeOfDay issues
  final String expectedReturn; // Store as string
  final String reason;
  final String status;

  OutingRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.parentPhone,
    required this.parentVerified,
    required this.outingDate,
    required this.outingTime,
    required this.expectedReturn,
    required this.reason,
    required this.status,
  });

  factory OutingRequest.fromJson(Map<String, dynamic> json) {
    return OutingRequest(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? '',
      parentPhone: json['parent_phone']?.toString() ?? '',
      parentVerified: json['parent_verified'] ?? false,
      outingDate: DateTime.parse(json['outing_date']),
      outingTime: json['outing_time']?.toString() ?? '00:00',
      expectedReturn: json['expected_return']?.toString() ?? '00:00',
      reason: json['reason']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
    );
  }
}
