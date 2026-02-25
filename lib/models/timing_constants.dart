class TimingConstants {
  // Weekday timing: Monday to Friday 4:30 PM to 8:30 PM
  static const int weekdayStartHour = 16; // 4 PM
  static const int weekdayStartMinute = 30; // 30 minutes
  static const int weekdayEndHour = 20; // 8 PM
  static const int weekdayEndMinute = 30; // 30 minutes
  
  // Weekend timing: Saturday & Sunday 6:00 AM to 6:00 PM
  static const int weekendStartHour = 6; // 6 AM
  static const int weekendStartMinute = 0;
  static const int weekendEndHour = 18; // 6 PM
  static const int weekendEndMinute = 0;
  
  // FOR TESTING: Set this to true to mock 4:30 PM
  static bool mockTiming = true; // Set to true by default for testing
  
  static bool isWithinTiming(DateTime dateTime) {
    // For testing - return true to simulate being within timing
    if (mockTiming) {
      print('⚠️ USING MOCK TIMING - Simulating 4:30 PM');
      return true;
    }
    
    final weekday = dateTime.weekday;
    final hour = dateTime.hour;
    final minute = dateTime.minute;
    
    // Saturday (6) or Sunday (7)
    if (weekday == DateTime.saturday || weekday == DateTime.sunday) {
      return (hour > weekendStartHour || (hour == weekendStartHour && minute >= weekendStartMinute)) &&
             (hour < weekendEndHour || (hour == weekendEndHour && minute <= weekendEndMinute));
    } 
    // Monday to Friday (1-5)
    else if (weekday >= DateTime.monday && weekday <= DateTime.friday) {
      return (hour > weekdayStartHour || (hour == weekdayStartHour && minute >= weekdayStartMinute)) &&
             (hour < weekdayEndHour || (hour == weekdayEndHour && minute <= weekdayEndMinute));
    }
    
    return false;
  }
  
  static String getTimingMessage() {
    final now = DateTime.now();
    final weekday = now.weekday;
    
    if (weekday == DateTime.saturday || weekday == DateTime.sunday) {
      return 'Weekend Timing: 6:00 AM - 6:00 PM';
    } else {
      return 'Weekday Timing: 4:30 PM - 8:30 PM';
    }
  }
  
  static String getCurrentStatus() {
    if (mockTiming) {
      return '🟢 MOCK MODE: Simulating 4:30 PM';
    }
    
    final now = DateTime.now();
    if (isWithinTiming(now)) {
      return '🟢 Within College Timing';
    } else {
      return '🔴 Outside College Timing';
    }
  }
}
