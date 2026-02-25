import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/supabase_service.dart';
import '../utils/colors.dart';

class LateReturnsScreen extends StatefulWidget {
  const LateReturnsScreen({super.key});

  @override
  State<LateReturnsScreen> createState() => _LateReturnsScreenState();
}

class _LateReturnsScreenState extends State<LateReturnsScreen> {
  List<Map<String, dynamic>> _lateReturns = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLateReturns();
  }

  Future<void> _loadLateReturns() async {
    setState(() => _isLoading = true);
    
    final lateReturns = await SupabaseService().getLateReturns();
    
    setState(() {
      _lateReturns = lateReturns;
      _isLoading = false;
    });
  }

  String _formatDuration(int hours) {
    if (hours < 1) return 'Less than an hour';
    if (hours == 1) return '1 hour';
    return '$hours hours';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Late Returns',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadLateReturns,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadLateReturns,
        color: AppColors.accentCoral,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _lateReturns.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 80,
                          color: AppColors.success.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No late returns',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          'All students have returned',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _lateReturns.length,
                    itemBuilder: (context, index) {
                      final item = _lateReturns[index];
                      final student = item['student'] ?? {};
                      final hoursOutside = item['hours_outside'] ?? 0;
                      final isLate = hoursOutside > 2;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        color: isLate ? AppColors.error.withOpacity(0.1) : AppColors.warning.withOpacity(0.1),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: isLate 
                                        ? AppColors.error
                                        : AppColors.warning,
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
                                          student['roll_number'] ?? '',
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
                                      color: isLate ? AppColors.error : AppColors.warning,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      isLate ? 'LATE' : 'OUT',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.timer,
                                      color: isLate ? AppColors.error : AppColors.warning,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Outside for ${_formatDuration(hoursOutside)}',
                                        style: TextStyle(
                                          color: isLate ? AppColors.error : AppColors.warning,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Exited at: ${_formatTime(item['exited_at'])}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadLateReturns,
        backgroundColor: AppColors.primaryDark,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }
}
