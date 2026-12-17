import 'package:lunar/calendar/Lunar.dart';
import 'package:lunar/calendar/Solar.dart';

/// 农历日期工具类
/// 提供农历与公历日期互转功能，专门用于生日重复任务
class LunarDateUtil {
  
  /// 将公历日期转换为农历日期信息
  /// 返回：{year: 农历年, month: 农历月, day: 农历日}
  static Map<String, int> solarToLunar(DateTime solarDate) {
    Solar solar = Solar.fromYmd(solarDate.year, solarDate.month, solarDate.day);
    Lunar lunar = Lunar.fromSolar(solar);
    
    return {
      'year': lunar.getYear(),
      'month': lunar.getMonth(),
      'day': lunar.getDay(),
    };
  }
  
  /// 将农历日期转换为指定年份的公历日期
  /// [targetYear] 目标公历年份
  /// [lunarMonth] 农历月份
  /// [lunarDay] 农历日
  /// 
  /// 返回该年农历生日对应的公历日期，如果该年没有对应农历日期则返回 null
  static DateTime? lunarToSolar(int targetYear, int lunarMonth, int lunarDay) {
    try {
      // 创建目标年份的农历日期
      Lunar lunar = Lunar.fromYmd(targetYear, lunarMonth, lunarDay);
      Solar solar = lunar.getSolar();
      
      return DateTime(solar.getYear(), solar.getMonth(), solar.getDay());
    } catch (e) {
      // 某些年份可能没有对应的农历日期（如闰月处理）
      return null;
    }
  }
  
  /// 获取农历生日在指定年份范围内的所有公历日期
  /// [originalSolarDate] 原始公历生日日期
  /// [startYear] 开始年份
  /// [endYear] 结束年份
  /// 
  /// 返回年份到公历日期的映射
  static Map<int, DateTime> getLunarBirthdayDatesInRange(
    DateTime originalSolarDate, 
    int startYear, 
    int endYear
  ) {
    // 先获取原始日期的农历信息
    final lunarInfo = solarToLunar(originalSolarDate);
    final lunarMonth = lunarInfo['month']!;
    final lunarDay = lunarInfo['day']!;
    
    Map<int, DateTime> results = {};
    
    for (int year = startYear; year <= endYear; year++) {
      final solarDate = lunarToSolar(year, lunarMonth, lunarDay);
      if (solarDate != null) {
        results[year] = solarDate;
      }
    }
    
    return results;
  }
  
  /// 获取下一个农历生日的公历日期
  /// [originalSolarDate] 原始公历生日日期
  /// [fromDate] 从哪个日期开始查找（通常是今天）
  /// 
  /// 返回下一个农历生日的公历日期
  static DateTime? getNextLunarBirthday(DateTime originalSolarDate, DateTime fromDate) {
    final lunarInfo = solarToLunar(originalSolarDate);
    final lunarMonth = lunarInfo['month']!;
    final lunarDay = lunarInfo['day']!;
    
    // 先尝试当前年份
    DateTime? thisYear = lunarToSolar(fromDate.year, lunarMonth, lunarDay);
    if (thisYear != null && !thisYear.isBefore(fromDate)) {
      return thisYear;
    }
    
    // 再尝试下一年
    DateTime? nextYear = lunarToSolar(fromDate.year + 1, lunarMonth, lunarDay);
    return nextYear;
  }
}