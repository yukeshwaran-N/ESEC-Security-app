import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/supabase_service.dart';
import '../utils/colors.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  List<Map<String, dynamic>> _logs = [];
  List<Map<String, dynamic>> _filteredLogs = [];
  bool _isLoading = true;
  String _currentFilter = 'all'; // 'all', 'entry', 'exit'

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);
    
    final logs = await SupabaseService().getTodayLogs();
    
    setState(() {
      _logs = logs;
      _filteredLogs = logs;
      _isLoading = false;
    });
  }

  void _filterLogs(String filter) {
    setState(() {
      _currentFilter = filter;
      if (filter == 'all') {
        _filteredLogs = _logs;
      } else {
        _filteredLogs = _logs.where((log) => log['action_type'] == filter).toList();
      }
    });
  }

  String _formatTime(String timeString) {
    try {
      final time = DateTime.parse(timeString).toLocal();
      return DateFormat('h:mm a').format(time);
    } catch (e) {
      return timeString;
    }
  }

  String _formatDate(String timeString) {
    try {
      final time = DateTime.parse(timeString).toLocal();
      return DateFormat('MMM dd, yyyy').format(time);
    } catch (e) {
      return '';
    }
  }

  int get _entryCount => _logs.where((l) => l['action_type'] == 'entry').length;
  int get _exitCount => _logs.where((l) => l['action_type'] == 'exit').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Today\'s Logs',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadLogs,
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Cards - Now tappable
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _filterLogs('all'),
                    child: _buildSummaryCard(
                      'Total',
                      _logs.length.toString(),
                      Icons.sensors,
                      AppColors.primaryLight,
                      isSelected: _currentFilter == 'all',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _filterLogs('entry'),
                    child: _buildSummaryCard(
                      'Entry',
                      _entryCount.toString(),
                      Icons.login,
                      AppColors.success,
                      isSelected: _currentFilter == 'entry',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _filterLogs('exit'),
                    child: _buildSummaryCard(
                      'Exit',
                      _exitCount.toString(),
                      Icons.logout,
                      AppColors.warning,
                      isSelected: _currentFilter == 'exit',
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Filter indicator
          if (_currentFilter != 'all')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Chip(
                    label: Text(
                      _currentFilter == 'entry' ? 'Showing only Entries' : 'Showing only Exits',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => _filterLogs('all'),
                    backgroundColor: _currentFilter == 'entry' 
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.warning.withOpacity(0.1),
                  ),
                ],
              ),
            ),

          // Logs List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadLogs,
              color: AppColors.accentCoral,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredLogs.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.history,
                                size: 80,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _logs.isEmpty
                                    ? 'No logs for today'
                                    : 'No ${_currentFilter} logs found',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                              if (_currentFilter != 'all')
                                TextButton(
                                  onPressed: () => _filterLogs('all'),
                                  child: const Text('Show all logs'),
                                ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredLogs.length,
                          itemBuilder: (context, index) {
                            final log = _filteredLogs[index];
                            final isEntry = log['action_type'] == 'entry';
                            final student = log['students'] ?? {};
                            
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isEntry 
                                      ? AppColors.success.withOpacity(0.1)
                                      : AppColors.warning.withOpacity(0.1),
                                  child: Icon(
                                    isEntry ? Icons.login : Icons.logout,
                                    color: isEntry ? AppColors.success : AppColors.warning,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  student['name'] ?? 'Unknown',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${student['roll_number'] ?? ''} • ${student['department'] ?? ''}',
                                      style: GoogleFonts.poppins(fontSize: 12),
                                    ),
                                    Text(
                                      _formatDate(log['scanned_at']),
                                      style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey),
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      _formatTime(log['scanned_at']),
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      log['gate_name'] ?? 'Main Gate',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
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
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String label, String value, IconData icon, Color color, {required bool isSelected}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [color, color.withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSelected ? null : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? Colors.transparent : color.withOpacity(0.3),
          width: isSelected ? 0 : 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ]
            : null,
      ),
      child: Column(
        children: [
          Icon(
            icon, 
            color: isSelected ? Colors.white : color,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: isSelected ? Colors.white70 : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
