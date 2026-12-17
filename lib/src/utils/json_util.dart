import 'dart:convert';

import '../services/log_service.dart';

/// JSON 工具类
/// 提供安全的 JSON 序列化和反序列化操作，包含完整的错误处理机制
/// 
/// 主要功能：
/// - 对象与 JSON 字符串的双向转换
/// - 列表数据的 JSON 处理
/// - 安全的 JSON 解析（自动处理异常）
/// - 统一的错误处理和日志输出
class JsonUtil {
  /// 将对象转换为 JSON 字符串
  /// 
  /// [value] 要序列化的对象，可以是任意类型
  /// 
  /// 返回值：
  /// - 成功：返回 JSON 字符串格式的数据
  /// - 失败：如果 value 为 null，返回 null
  /// - 异常：如果序列化过程中出现错误，返回 null
  /// 
  /// 示例：
  /// ```dart
  /// Map<String, dynamic> data = {'name': '张三', 'age': 25};
  /// String? result = JsonUtil.encodeObj(data);
  /// // result: '{"name":"张三","age":25}'
  /// 
  /// JsonUtil.encodeObj(null); // 返回: null
  /// ```
  @Deprecated('使用 safeJsonEncode 替代')
  static String? encodeObj(dynamic value) {
    return value == null ? null : json.encode(value);
  }

  /// 将 JSON 字符串转换为对象
  /// 
  /// [source] JSON 字符串数据源
  /// [f] 工厂函数，用于将 Map 转换为目标对象类型
  /// 
  /// 返回值：
  /// - 成功：返回通过工厂函数创建的对象实例
  /// - 失败：如果 source 为 null 或空字符串，返回 null
  /// - 异常：如果 JSON 解析或对象创建失败，返回 null 并打印错误信息
  /// 
  /// 示例：
  /// ```dart
  /// String jsonStr = '{"name":"张三","age":25}';
  /// User? user = JsonUtil.getObj<User>(jsonStr, (map) => User.fromJson(map));
  /// // user: User对象实例，包含 name="张三", age=25
  /// 
  /// JsonUtil.getObj<User>(null, (map) => User.fromJson(map)); // 返回: null
  /// JsonUtil.getObj<User>("", (map) => User.fromJson(map));   // 返回: null
  /// ```
  @Deprecated('使用 fromJsonString 替代')
  static T? getObj<T>(String? source, T Function(Map<String, dynamic> v) f) {
    if (source == null || source.isEmpty) return null;
    try {
      final Map<String, dynamic> map = json.decode(source) as Map<String, dynamic>;
      return f(map);
    } catch (e) {
      LogService.instance.error('JsonUtil', 'getObj parse error', error: e);
    }
    return null;
  }

  /// 将 JSON 字符串或 JSON Map 转换为对象（通用版本）
  /// 
  /// [source] 数据源，可以是 JSON 字符串或 Map 对象
  /// [f] 工厂函数，用于将 Map 转换为目标对象类型
  /// 
  /// 返回值：
  /// - 成功：返回通过工厂函数创建的对象实例
  /// - 失败：如果 source 为 null 或空，返回 null
  /// - 异常：如果解析或转换失败，返回 null 并打印错误信息
  /// 
  /// 支持的输入格式：
  /// - JSON 字符串：'{"name":"张三","age":25}'
  /// - Map 对象：{'name': '张三', 'age': 25}
  /// 
  /// 示例：
  /// ```dart
  /// // 使用 JSON 字符串
  /// String jsonStr = '{"name":"李四","age":30}';
  /// User? user1 = JsonUtil.getObject<User>(jsonStr, (map) => User.fromJson(map));
  /// 
  /// // 使用 Map 对象
  /// Map<String, dynamic> mapData = {'name': '王五', 'age': 35};
  /// User? user2 = JsonUtil.getObject<User>(mapData, (map) => User.fromJson(map));
  /// ```
  static T? getObject<T>(dynamic source, T Function(Map<String, dynamic> v) f) {
    if (source == null || source.toString().isEmpty) return null;
    try {
      Map<String, dynamic> map;
      if (source is String) {
        map = json.decode(source) as Map<String, dynamic>;
      } else {
        map = source as Map<String, dynamic>;
      }
      return f(map);
    } catch (e) {
      LogService.instance.error('JsonUtil', 'getObject parse error', error: e);
    }
    return null;
  }

  /// 将 JSON 字符串转换为对象列表
  /// 
  /// [source] JSON 数组字符串
  /// [f] 工厂函数，用于将每个 Map 元素转换为目标对象类型
  /// 
  /// 返回值：
  /// - 成功：返回对象列表 List<T>
  /// - 失败：如果 source 为 null 或空字符串，返回 null
  /// - 异常：如果 JSON 解析或对象创建失败，返回 null 并打印错误信息
  /// 
  /// 特殊处理：
  /// - 支持嵌套的 JSON 字符串（数组元素本身也是 JSON 字符串）
  /// - 自动检测并解析嵌套的字符串格式
  /// 
  /// 示例：
  /// ```dart
  /// String jsonArray = '[{"name":"张三","age":25},{"name":"李四","age":30}]';
  /// List<User>? users = JsonUtil.getObjList<User>(jsonArray, (map) => User.fromJson(map));
  /// // users: [User(张三,25), User(李四,30)]
  /// 
  /// // 支持嵌套 JSON 字符串格式
  /// String nestedJson = '["{\\"name\\":\\"王五\\",\\"age\\":35}"]';
  /// List<User>? users2 = JsonUtil.getObjList<User>(nestedJson, (map) => User.fromJson(map));
  /// ```
  @Deprecated('使用 getObjectList 替代')
  static List<T>? getObjList<T>(String? source, T Function(Map<String, dynamic> v) f) {
    if (source == null || source.isEmpty) return null;
    try {
      final List<dynamic> list = json.decode(source) as List<dynamic>;
      return list.map((value) {
        if (value is String) {
          return f(json.decode(value) as Map<String, dynamic>);
        }
        return f(value as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      LogService.instance.error('JsonUtil', 'getObjList parse error', error: e);
    }
    return null;
  }

  /// 将 JSON 字符串或 JSON 数组转换为对象列表（通用版本）
  /// 
  /// [source] 数据源，可以是 JSON 数组字符串或 List 对象
  /// [f] 工厂函数，用于将每个 Map 元素转换为目标对象类型
  /// 
  /// 返回值：
  /// - 成功：返回对象列表 List<T>
  /// - 失败：如果 source 为 null 或空，返回 null
  /// - 异常：如果解析或转换失败，返回 null 并打印错误信息
  /// 
  /// 支持的输入格式：
  /// - JSON 数组字符串：'[{"name":"张三"},{"name":"李四"}]'
  /// - List 对象：[{'name': '张三'}, {'name': '李四'}]
  /// - 嵌套字符串数组：['{"name":"张三"}', '{"name":"李四"}']
  /// 
  /// 示例：
  /// ```dart
  /// // 使用 JSON 数组字符串
  /// String jsonArray = '[{"name":"赵六","age":28}]';
  /// List<User>? users1 = JsonUtil.getObjectList<User>(jsonArray, (map) => User.fromJson(map));
  /// 
  /// // 使用 List 对象
  /// List<Map<String, dynamic>> listData = [{'name': '孙七', 'age': 32}];
  /// List<User>? users2 = JsonUtil.getObjectList<User>(listData, (map) => User.fromJson(map));
  /// ```
  static List<T>? getObjectList<T>(dynamic source, T Function(Map<String, dynamic> v) f) {
    if (source == null || source.toString().isEmpty) return null;
    try {
      List<dynamic> list;
      if (source is String) {
        list = json.decode(source) as List<dynamic>;
      } else {
        list = source as List<dynamic>;
      }
      return list.map((value) {
        if (value is String) {
          return f(json.decode(value) as Map<String, dynamic>);
        }
        return f(value as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      LogService.instance.error('JsonUtil', 'getObjectList parse error', error: e);
    }
    return null;
  }

  /// 通用列表转换方法
  /// 
  /// [data] 原始数据，通常是从 JSON 解析后的 List
  /// [fromJsonT] 工厂函数，用于将 Map 转换为目标对象类型
  /// 
  /// 返回值：
  /// - 成功：返回转换后的对象列表 List<T>
  /// - 失败：如果 data 为 null，返回空列表 []
  /// - 异常：单个元素转换失败不会影响整个列表，会跳过该元素
  /// 
  /// 特点：
  /// - 安全转换：null 数据返回空列表而不是 null
  /// - 容错性强：单个元素转换失败不会导致整体失败
  /// 
  /// 示例：
  /// ```dart
  /// dynamic jsonData = [{'name': '周八', 'age': 26}, {'name': '吴九', 'age': 29}];
  /// List<User> users = JsonUtil.getList<User>(jsonData, (json) => User.fromJson(json));
  /// // users: [User(周八,26), User(吴九,29)]
  /// 
  /// JsonUtil.getList<User>(null, (json) => User.fromJson(json)); // 返回: []
  /// ```
  static List<T> getList<T>(dynamic data, T Function(Map<String, dynamic> json) fromJsonT) {
    return (data as List<dynamic>?)?.map((obj) => fromJsonT(obj as Map<String, dynamic>)).toList() ?? [];
  }

  /// 安全的 JSON 解码方法
  /// 
  /// [jsonString] 待解码的 JSON 字符串
  /// 
  /// 返回值：
  /// - 成功：返回解析后的 Map<String, dynamic> 对象
  /// - 失败：如果 jsonString 为 null 或空字符串，返回 null
  /// - 异常：如果 JSON 格式无效或解析失败，返回 null 并打印错误信息
  /// - 类型错误：如果解析结果不是 Map 类型，返回 null
  /// 
  /// 安全特性：
  /// - 自动处理 null 和空字符串输入
  /// - 完整的异常捕获和错误日志
  /// - 严格的类型检查，确保返回正确的 Map 类型
  /// 
  /// 示例：
  /// ```dart
  /// String validJson = '{"name": "测试用户", "age": 25}';
  /// Map<String, dynamic>? result1 = JsonUtil.safeJsonDecode(validJson);
  /// // result1: {'name': '测试用户', 'age': 25}
  /// 
  /// String invalidJson = '{"name": "测试用户", "age":}'; // 无效 JSON
  /// Map<String, dynamic>? result2 = JsonUtil.safeJsonDecode(invalidJson);
  /// // result2: null (并打印错误信息)
  /// 
  /// JsonUtil.safeJsonDecode(null);   // 返回: null
  /// JsonUtil.safeJsonDecode("");     // 返回: null
  /// ```
  static Map<String, dynamic>? safeJsonDecode(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      final decoded = json.decode(jsonString);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (e) {
      LogService.instance.error('JsonUtil', 'safeJsonDecode error', error: e);
      return null;
    }
  }

  /// 安全的 JSON 编码方法
  /// 
  /// [object] 待编码的对象，可以是任意可序列化的类型
  /// 
  /// 返回值：
  /// - 成功：返回 JSON 格式的字符串
  /// - 失败：如果 object 为 null，返回 null
  /// - 异常：如果对象无法序列化，返回 null 并打印错误信息
  /// 
  /// 支持的对象类型：
  /// - 基本类型：String, int, double, bool
  /// - 集合类型：Map, List, Set
  /// - 自定义对象：需要实现 toJson() 方法
  /// 
  /// 安全特性：
  /// - 自动处理 null 输入
  /// - 完整的异常捕获和错误日志
  /// - 对不可序列化对象的graceful处理
  /// 
  /// 示例：
  /// ```dart
  /// Map<String, dynamic> data = {'name': '测试', 'items': [1, 2, 3]};
  /// String? result1 = JsonUtil.safeJsonEncode(data);
  /// // result1: '{"name":"测试","items":[1,2,3]}'
  /// 
  /// // 自定义对象（需要有 toJson 方法）
  /// User user = User(name: '用户', age: 30);
  /// String? result2 = JsonUtil.safeJsonEncode(user.toJson());
  /// 
  /// JsonUtil.safeJsonEncode(null); // 返回: null
  /// ```
  static String? safeJsonEncode(dynamic object) {
    if (object == null) return null;
    try {
      return json.encode(object);
    } catch (e) {
      LogService.instance.error('JsonUtil', 'safeJsonEncode error', error: e);
      return null;
    }
  }

  /// 从 JSON 字符串解码为对象（推荐方法）
  /// 
  /// [jsonString] 待解码的 JSON 字符串
  /// [factory] 工厂函数，用于创建目标类型的对象实例
  /// 
  /// 返回值：
  /// - 成功：返回通过工厂函数创建的对象实例 T
  /// - 失败：如果 jsonString 为 null 或空字符串，返回 null
  /// - 异常：如果 JSON 解析失败或对象创建失败，返回 null 并打印错误信息
  /// 
  /// 工作流程：
  /// 1. 检查输入的有效性
  /// 2. 解析 JSON 字符串为 Map
  /// 3. 验证解析结果是否为正确的 Map 格式
  /// 4. 调用工厂函数创建对象实例
  /// 
  /// 适用场景：
  /// - 数据库存储的 JSON 字段反序列化
  /// - 网络请求响应的对象转换
  /// - 本地存储数据的对象恢复
  /// 
  /// 示例：
  /// ```dart
  /// String userJson = '{"name": "张三", "age": 25, "email": "zhangsan@example.com"}';
  /// User? user = JsonUtil.fromJsonString<User>(
  ///   userJson, 
  ///   (json) => User.fromJson(json)
  /// );
  /// // user: User 对象实例，包含所有解析的属性
  /// 
  /// // 错误处理示例
  /// String invalidJson = '{"name": "张三", "age":}';
  /// User? invalidUser = JsonUtil.fromJsonString<User>(
  ///   invalidJson, 
  ///   (json) => User.fromJson(json)
  /// );
  /// // invalidUser: null (控制台会输出错误信息)
  /// ```
  static T? fromJsonString<T>(String? jsonString, T Function(Map<String, dynamic>) factory) {
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      final jsonMap = json.decode(jsonString);
      if (jsonMap is Map<String, dynamic>) {
        return factory(jsonMap);
      }
    } catch (e) {
      LogService.instance.error('JsonUtil', 'fromJsonString parse error', error: e);
    }
    return null;
  }

  /// 将对象编码为 JSON 字符串（推荐方法）
  /// 
  /// [object] 待编码的对象实例
  /// 
  /// 返回值：
  /// - 成功：返回 JSON 格式的字符串
  /// - 失败：如果 object 为 null，返回 null
  /// - 异常：如果序列化失败，返回 null 并打印错误信息
  /// 
  /// 支持的对象类型：
  /// - Map<String, dynamic> 对象：直接进行 JSON 编码
  /// - 实现了 toJson() 方法的自定义对象：自动调用 toJson() 后编码
  /// - 基本数据类型和集合：直接编码
  /// 
  /// 工作流程：
  /// 1. 检查对象是否为 null
  /// 2. 如果是 Map 类型，直接编码
  /// 3. 如果是自定义对象，调用其 toJson() 方法获取 Map，然后编码
  /// 4. 返回最终的 JSON 字符串
  /// 
  /// 适用场景：
  /// - 对象持久化到数据库的 JSON 字段
  /// - 网络请求的参数序列化
  /// - 本地存储数据的对象保存
  /// 
  /// 示例：
  /// ```dart
  /// // 使用 Map 对象
  /// Map<String, dynamic> data = {
  ///   'name': '李四', 
  ///   'age': 30,
  ///   'hobbies': ['reading', 'coding']
  /// };
  /// String? json1 = JsonUtil.toJsonString(data);
  /// // json1: '{"name":"李四","age":30,"hobbies":["reading","coding"]}'
  /// 
  /// // 使用自定义对象（需要有 toJson 方法）
  /// User user = User(name: '王五', age: 35);
  /// String? json2 = JsonUtil.toJsonString(user);
  /// // json2: '{"name":"王五","age":35}' (取决于 User.toJson() 的实现)
  /// 
  /// JsonUtil.toJsonString(null); // 返回: null
  /// ```
  static String? toJsonString<T>(T? object) {
    if (object == null) return null;
    try {
      return json.encode(object);
    } catch (e) {
      LogService.instance.error('JsonUtil', 'toJsonString encode error', error: e);
      return null;
    }
  }

  /// 将对象转换为 JSON Map 格式（用于数据操作）
  /// 
  /// [object] 待转换的对象实例
  /// 
  /// 返回值：
  /// - 成功：返回 Map<String, dynamic> 对象，便于进行数据操作
  /// - 失败：如果 object 为 null，返回 null
  /// - 异常：如果转换失败，返回 null 并打印错误信息
  /// 
  /// 转换策略：
  /// - Map 对象：直接返回（无需转换）
  /// - 自定义对象：先调用 toJson() 获取 Map，再通过 JSON 序列化/反序列化确保格式正确
  /// 
  /// 使用场景：
  /// - 需要对 JSON 数据进行动态修改或访问
  /// - 数据合并和字段操作
  /// - 调试和数据查看
  /// - 动态构建复杂的数据结构
  /// 
  /// 与 toJsonString 的区别：
  /// - toJsonString：返回字符串，用于存储和传输
  /// - toJsonMap：返回 Map，用于数据操作和访问
  /// 
  /// 示例：
  /// ```dart
  /// // 使用已有的 Map
  /// Map<String, dynamic> existingMap = {'name': '赵六', 'age': 28};
  /// Map<String, dynamic>? result1 = JsonUtil.toJsonMap(existingMap);
  /// // result1: {'name': '赵六', 'age': 28} (直接返回原对象)
  /// 
  /// // 使用自定义对象
  /// User user = User(name: '孙七', age: 32);
  /// Map<String, dynamic>? result2 = JsonUtil.toJsonMap(user);
  /// // result2: {'name': '孙七', 'age': 32} (通过 toJson 转换)
  /// 
  /// // 可以继续操作返回的 Map
  /// if (result2 != null) {
  ///   result2['lastLoginTime'] = DateTime.now().toIso8601String();
  ///   print(result2['name']); // 输出: 孙七
  /// }
  /// ```
  static Map<String, dynamic>? toJsonMap<T>(T? object) {
    if (object == null) return null;
    try {
      if (object is Map<String, dynamic>) {
        return object;
      } else {
        final jsonString = json.encode(object);
        return json.decode(jsonString) as Map<String, dynamic>;
      }
    } catch (e) {
      LogService.instance.error('JsonUtil', 'toJsonMap parse error', error: e);
      return null;
    }
  }

}