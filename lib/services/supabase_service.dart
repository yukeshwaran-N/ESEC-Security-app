import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/student_model.dart';
import '../models/guard_model.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  late final SupabaseClient client;
  bool _initialized = false;

  static const String supabaseUrl = 'https://pdjkilaxqubtlcnxdbue.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_7VSH4rfRHQ_Y0o-6MilNnw_Nl2ajuup';

  Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      client = Supabase.instance.client;
      _initialized = true;
      print('✅ Supabase initialized successfully');
    } catch (e) {
      print('❌ Error initializing Supabase: $e');
    }
  }

  // Guard Login
  Future<SecurityGuard?> guardLogin(String guardId, String password) async {
    try {
      if (!_initialized) await initialize();
      
      final response = await client
          .from('security_guards')
          .select()
          .eq('guard_id', guardId)
          .maybeSingle();

      if (response == null) return null;
      if (response['password_hash'] != password) return null;

      return SecurityGuard.fromJson(response);
    } catch (e) {
      print('❌ Guard login error: $e');
      return null;
    }
  }

  // Validate QR Token
  Future<Map<String, dynamic>?> validateQRToken(String token) async {
    try {
      if (!_initialized) await initialize();
      
      print('=' * 40);
      print('🔍 Validating token: $token');
      print('=' * 40);
      
      // First check if token exists and is unused
      final tokenData = await client
          .from('qr_tokens')
          .select('*, students(*)')
          .eq('token', token)
          .eq('is_used', false)
          .maybeSingle();

      if (tokenData == null) {
        // Check if token exists but is used
        final usedToken = await client
            .from('qr_tokens')
            .select()
            .eq('token', token)
            .eq('is_used', true)
            .maybeSingle();
            
        if (usedToken != null) {
          print('❌ Token already used');
        } else {
          print('❌ Token not found');
        }
        return null;
      }

      print('✅ Valid token found');
      return tokenData;
    } catch (e) {
      print('❌ Validate error: $e');
      return null;
    }
  }

  // Mark Token as Used
  Future<void> markTokenAsUsed(String tokenId) async {
    try {
      if (!_initialized) await initialize();
      
      await client
          .from('qr_tokens')
          .update({'is_used': true, 'used_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', tokenId);
          
      print('✅ Token $tokenId marked as used');
    } catch (e) {
      print('❌ Error marking token: $e');
    }
  }

  // Update Student Status
  Future<void> updateStudentStatus(String studentId, String status) async {
    try {
      if (!_initialized) await initialize();
      
      await client
          .from('students')
          .update({'current_status': status})
          .eq('id', studentId);
          
      print('✅ Student $studentId status updated to $status');
    } catch (e) {
      print('❌ Error updating student: $e');
    }
  }

  // Create Entry/Exit Log
  Future<void> createLog({
    required String studentId,
    required String actionType,
    String? tokenId,
    String? guardId,
    String? gateName,
    String? reason,
    String? customReason,
  }) async {
    try {
      if (!_initialized) await initialize();
      
      final logData = {
        'student_id': studentId,
        'action_type': actionType,
        'scanned_at': DateTime.now().toUtc().toIso8601String(),
        'gate_name': gateName ?? 'Main Gate',
        'status': 'success',
      };

      if (tokenId != null) logData['token_id'] = tokenId;
      if (guardId != null) logData['guard_id'] = guardId;
      if (reason != null) logData['reason'] = reason;
      if (customReason != null) logData['custom_reason'] = customReason;

      print('📝 Creating log: $logData');
      
      final response = await client
          .from('entry_exit_logs')
          .insert(logData);
      
      print('✅ Log created successfully');
    } catch (e) {
      print('❌ Error creating log: $e');
      if (e is PostgrestException) {
        print('   Code: ${e.code}');
        print('   Message: ${e.message}');
      }
    }
  }

  // Get Student's Current Status
  Future<String?> getStudentStatus(String studentId) async {
    try {
      if (!_initialized) await initialize();
      
      final response = await client
          .from('students')
          .select('current_status')
          .eq('id', studentId)
          .maybeSingle();
          
      return response?['current_status'] ?? 'inside';
    } catch (e) {
      print('❌ Error getting status: $e');
      return 'inside';
    }
  }

  // Get Students Outside
  Future<List<Map<String, dynamic>>> getStudentsOutside() async {
    try {
      if (!_initialized) await initialize();
      
      final students = await client
          .from('students')
          .select()
          .eq('current_status', 'outside');
      
      // Get their last exit logs
      List<Map<String, dynamic>> result = [];
      for (var student in students) {
        final lastExit = await client
            .from('entry_exit_logs')
            .select()
            .eq('student_id', student['id'])
            .eq('action_type', 'exit')
            .order('scanned_at', ascending: false)
            .limit(1)
            .maybeSingle();
            
        result.add({
          'student': student,
          'exited_at': lastExit?['scanned_at'],
          'gate': lastExit?['gate_name'],
        });
      }
      
      return result;
    } catch (e) {
      print('❌ Error getting outside students: $e');
      return [];
    }
  }

  // Get Today's Logs
  Future<List<Map<String, dynamic>>> getTodayLogs() async {
    try {
      if (!_initialized) await initialize();
      
      final today = DateTime.now().toUtc();
      final startOfDay = DateTime.utc(today.year, today.month, today.day).toIso8601String();
      final endOfDay = DateTime.utc(today.year, today.month, today.day, 23, 59, 59).toIso8601String();
      
      final logs = await client
          .from('entry_exit_logs')
          .select('*, students(name, roll_number, department)')
          .gte('scanned_at', startOfDay)
          .lte('scanned_at', endOfDay)
          .order('scanned_at', ascending: false);

      return List<Map<String, dynamic>>.from(logs);
    } catch (e) {
      print('❌ Error getting today logs: $e');
      return [];
    }
  }

  // Get Late Returns
  Future<List<Map<String, dynamic>>> getLateReturns() async {
    try {
      if (!_initialized) await initialize();
      
      final now = DateTime.now().toUtc();
      
      // Get all students outside
      final outsideStudents = await client
          .from('students')
          .select()
          .eq('current_status', 'outside');
      
      List<Map<String, dynamic>> lateReturns = [];
      
      for (var student in outsideStudents) {
        // Get their last exit log
        final lastExit = await client
            .from('entry_exit_logs')
            .select()
            .eq('student_id', student['id'])
            .eq('action_type', 'exit')
            .order('scanned_at', ascending: false)
            .limit(1)
            .maybeSingle();
            
        if (lastExit != null) {
          final exitTime = DateTime.parse(lastExit['scanned_at']);
          final hoursOutside = now.difference(exitTime).inHours;
          
          // Consider late if more than 2 hours
          if (hoursOutside >= 2) {
            lateReturns.add({
              'student': student,
              'exited_at': lastExit['scanned_at'],
              'hours_outside': hoursOutside,
            });
          }
        }
      }
      
      return lateReturns;
    } catch (e) {
      print('❌ Error getting late returns: $e');
      return [];
    }
  }
}
