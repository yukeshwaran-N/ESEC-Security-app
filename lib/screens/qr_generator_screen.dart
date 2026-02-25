import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/student_model.dart';
import '../models/token_model.dart';
import '../services/supabase_service.dart';
import '../services/token_service.dart';
import '../utils/colors.dart';
import '../widgets/qr_display_widget.dart';

class QRGeneratorScreen extends StatefulWidget {
  final Student student;

  const QRGeneratorScreen({super.key, required this.student});

  @override
  State<QRGeneratorScreen> createState() => _QRGeneratorScreenState();
}

class _QRGeneratorScreenState extends State<QRGeneratorScreen> {
  QRData? _currentQRData;
  bool _isLoading = false;
  int _remainingSeconds = 300;
  String? _dbTokenId;

  @override
  void initState() {
    super.initState();
    _generateNewQR();
    _startTimer();
  }

  Future<void> _generateNewQR() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Generate token locally first
      final token = TokenService.generateToken(widget.student.id);
      print('Generated Token: $token');
      print('Token length: ${token.length}');
      
      // Create token in Supabase
      final tokenData = await SupabaseService().createQRToken(widget.student.id, token);
      
      if (tokenData != null) {
        final qrData = QRData(
          student: widget.student,
          token: token, // Use the same token we generated
          timestamp: DateTime.now(),
        );
        
        setState(() {
          _dbTokenId = tokenData['id'];
          _currentQRData = qrData;
          _remainingSeconds = 300;
          _isLoading = false;
        });
        
        print('QR Data: ${qrData.generateQRString()}');
      } else {
        throw Exception('Failed to create token in database');
      }
    } catch (e) {
      print('Error generating QR: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate QR: $e'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
            _startTimer();
          } else {
            _generateNewQR();
          }
        });
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Your QR Code',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.deepPurple,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    
                    // Timer Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _remainingSeconds < 60
                            ? Colors.red.shade50
                            : Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _remainingSeconds < 60
                              ? Colors.red.shade200
                              : AppColors.deepPurple.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.timer,
                            color: _remainingSeconds < 60
                                ? Colors.red.shade700
                                : AppColors.deepPurple,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Valid for: ${_formatTime(_remainingSeconds)}',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: _remainingSeconds < 60
                                  ? Colors.red.shade700
                                  : AppColors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // QR Code Display
                    if (_currentQRData != null)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: QrDisplayWidget(
                          qrData: _currentQRData!,
                          size: 250,
                        ),
                      ),
                    
                    const SizedBox(height: 30),
                    
                    // Student Info Card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Student Details',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deepPurple,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildDetailRow(
                              Icons.person,
                              'Name',
                              widget.student.name,
                            ),
                            _buildDetailRow(
                              Icons.badge,
                              'Roll Number',
                              widget.student.rollNumber,
                            ),
                            _buildDetailRow(
                              Icons.business,
                              'Department',
                              '${widget.student.department} (${widget.student.departmentCode})',
                            ),
                            _buildDetailRow(
                              Icons.home,
                              'Hostel',
                              '${widget.student.hostelName}, Room ${widget.student.roomNumber}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Refresh Button
                    ElevatedButton.icon(
                      onPressed: _generateNewQR,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Generate New QR'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepPurple,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 10),
                    
                    // Debug Info (remove in production)
                    if (_currentQRData != null)
                      Container(
                        padding: const EdgeInsets.all(8),
                        color: Colors.grey.shade200,
                        child: SelectableText(
                          'Token: ${_currentQRData!.token}',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.deepPurple),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Text(
            ':',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.deepPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
