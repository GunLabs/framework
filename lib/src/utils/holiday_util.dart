import 'package:lunar/lunar.dart' as lunar_lib;

import '../services/log_service.dart';

/// 节假日信息实体
class HolidayInfo {
  final String? name;
  final bool isWork; // 是否需调休上班 (True=班, False=假)
  final String date; // YYYY-MM-DD

  HolidayInfo({this.name, this.isWork = false, required this.date});

  @override
  String toString() => 'HolidayInfo(name: $name, isWork: $isWork, date: $date)';
}

/// 节假日工具类 (基于 lunar 库封装)
class HolidayUtil {
  
  /// 获取指定日期的节假日信息 (优先返回法定节假日，其次传统节日)
  /// [date] 日期
  /// [region] 地区代码 (目前主要支持 CN)
  static HolidayInfo? getHoliday(DateTime date, {String region = 'CN'}) {
    // 暂时仅处理中国 (CN) 逻辑，利用 lunar 库的能力
    // lunar 库内置了中国法定节假日数据（可能滞后，需要结合在线更新）
    // 以及农历/公历算法节日
    
    if (region == 'CN') {
      return _getCNHoliday(date);
    }
    
    // TODO: 支持其他地区
    return null;
  }

  static HolidayInfo? _getCNHoliday(DateTime date) {
    // 1. 优先查阅法定节假日 (包含调休信息)
    try {
       // 注意：lunar 库的 HolidayUtil.get(solar) 返回 Holiday 对象
       lunar_lib.Solar solar = lunar_lib.Solar.fromYmd(date.year, date.month, date.day);
       
       // 检查法定节假日 (HolidayUtil in lunar package)
       // lunar 库要求传入 YYYY-MM-DD 格式字符串
       final holiday = lunar_lib.HolidayUtil.getHoliday(solar.toYmd());
       if (holiday != null) {
         return HolidayInfo(
           name: holiday.getName(),
           isWork: holiday.isWork(),
           date: holiday.getDay(),
         );
       }

       // 2. 如果方法定节假日，检查公历节日 (如元旦、妇女节)
       final solarFestivals = solar.getFestivals();
       if (solarFestivals.isNotEmpty) {
         // 过滤
         return HolidayInfo(
           name: solarFestivals.first,
           isWork: false,
           date: solar.toYmd(),
         );
       }

       // 3. 检查农历节日 (如春节、端午)
       final lunar = solar.getLunar();
       final lunarFestivals = lunar.getFestivals();
       if (lunarFestivals.isNotEmpty) {
         return HolidayInfo(
           name: lunarFestivals.first,
           isWork: false,
           date: solar.toYmd(),
         );
       }
       
       // 4. 节气 (可选)
       // final jieQi = lunar.getJieQi();
       // if (jieQi.isNotEmpty) ...
       
    } catch (e) {
      LogService.instance.error('HolidayUtil', 'error', error: e);
    }
    
    return null;
  }
}
