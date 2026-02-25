import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/student_model.dart';
import '../models/scan_model.dart';
import '../models/timing_constants.dart';
import 'supabase_service.dart';

class ScanService {
  static final ScanService _instance = ScanService._internal();
  factory ScanService() => _instance;
  ScanService._internal();

  Future<ScanResponse> processScan(String qrData, String guardId, String gateName) async {
    final scanTime = DateTime.now();
    
    try {
      print('=' * 60);
      print('🔍 SCANNING QR CODE');
      print('Raw QR Data: $qrData');
      print('=' * 60);
      
      // Parse JSON
      Map<String, dynamic> qrJson;
      try {
        qrJson = jsonDecode(qrData);
      } catch (e) {
        return ScanResponse(
          result: ScanResult.invalidToken,
          scanTime: scanTime,
          message: 'Invalid QR format',
        );
      }

      // Extract token
      final token = qrJson['token'];
      if (token == null) {
        return ScanResponse(
          result: ScanResult.invalidToken,
          scanTime: scanTime,
          message: 'Token not found',
        );
      }

      print('🔑 Token: $token');

      // Validate token
      final tokenData = await SupabaseService().validateQRToken(token);
      
      if (tokenData == null) {
        return ScanResponse(
          result: ScanResult.invalidToken,
          scanTime: scanTime,
          message: 'Invalid or expired QR code',
        );
      }

      // Get student data
      final studentJson = tokenData['students'];
      final student = Student.fromJson(studentJson);
      
      // Get current status
      final currentStatus = await SupabaseService().getStudentStatus(student.id);
      print('Current status: $currentStatus');
      
      // Check timing
      if (!TimingConstants.isWithinTiming(scanTime)) {
        return ScanResponse(
          result: ScanResult.outsideTiming,
          student: student,
          scanTime: scanTime,
        );
      }

      // Determine action
      String actionType;
      if (currentStatus == 'inside') {
        actionType = 'exit';
        print('✅ Student inside -> Allowing EXIT');
      } else {
        actionType = 'entry';
        print('✅ Student outside -> Allowing ENTRY');
      }

      // Check for invalid sequence
      if (currentStatus == 'outside' && actionType == 'exit') {
        return ScanResponse(
          result: ScanResult.alreadyOutside,
          student: student,
          scanTime: scanTime,
        );
      }
      
      if (currentStatus == 'inside' && actionType == 'entry') {
        return ScanResponse(
          result: ScanResult.alreadyInside,
          student: student,
          scanTime: scanTime,
        );
      }

      // Mark token as used
      await SupabaseService().markTokenAsUsed(tokenData['id']);
      
      // Update student status
      final newStatus = actionType == 'entry' ? 'inside' : 'outside';
      await SupabaseService().updateStudentStatus(student.id, newStatus);
      
      // Create log
      await SupabaseService().createLog(
        studentId: student.id,
        actionType: actionType,
        tokenId: tokenData['id'],
        guardId: guardId,
        gateName: gateName,
        reason: qrJson['outingDetails']?['reason'],
        customReason: qrJson['outingDetails']?['custom_reason'],
      );

      return ScanResponse(
        result: ScanResult.success,
        student: student,
        scanTime: scanTime,
        action: actionType,
      );

    } catch (e) {
      print('❌ Error: $e');
      return ScanResponse(
        result: ScanResult.invalidToken,
        scanTime: scanTime,
        message: 'Error: $e',
      );
    }
  }
}
