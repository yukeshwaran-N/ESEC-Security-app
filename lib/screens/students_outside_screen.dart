import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/supabase_service.dart';
import '../utils/colors.dart';

class StudentsOutsideScreen extends StatefulWidget {
  const StudentsOutsideScreen({super.key});

  @override
  State<StudentsOutsideScreen> createState() => _StudentsOutsideScreenState();
}

class _StudentsOutsideScreenState extends State<StudentsOutsideScreen> {
  List<Map<String, dynamic>> _outsideStudents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOutsideStudents();
  }

  Future<void> _loadOutsideStudents() async {
    setState(() => _isLoading = true);
    
    final students = await SupabaseService().getStudentsOutside();
    
    setState(() {
      _outsideStudents = students;
      _isLoading = false;
    });
  }

  String _formatTime(String? timeString) {
    if (timeString == null) return 'Unknown';
    try {
      final time = DateTime.parse(timeString).toLocal();
      return DateFormat('h:mm a').format(time);
    } catch (e) {
      return 'Unknown';
    }
  }

  String _getDuration(String? timeString) {
    if (timeString == null) return 'Unknown';
    try {
      final exitTime = DateTime.parse(timeString);
      final now = DateTime.now();
      final duration = now.difference(exitTime);
      
      if (duration.inHours > 0) {
        return '${duration.inHours}h ${duration.inMinutes % 60}m';
      } else {
        return '${duration.inMinutes}m';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Students Outside',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadOutsideStudents,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _outsideStudents.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 80,
                        color: AppColors.success.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'All students are inside',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No one is outside right now',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadOutsideStudents,
                  color: AppColors.accentCoral,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _outsideStudents.length,
                    itemBuilder: (context, index) {
                      final item = _outsideStudents[index];
                      final student = item['student'] ?? {};
                      final exitedAt = item['exited_at'];
                      final duration = _getDuration(exitedAt);
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.warning.withOpacity(0.1),
                                AppColors.warning.withOpacity(0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.warning,
                                    child: Text(
                                      student['name']?[0] ?? '?',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          student['name'] ?? 'Unknown',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          '${student['roll_number'] ?? ''} • ${student['department_code'] ?? ''}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.error.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.error),
                                    ),
                                    child: Text(
                                      'OUT',
                                      style: TextStyle(
                                        color: AppColors.error,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Exited at: ${_formatTime(exitedAt)}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.timer,
                                    size: 16,
                                    color: AppColors.warning,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Duration: $duration',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.warning,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadOutsideStudents,
        backgroundColor: AppColors.primaryDark,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }
}
