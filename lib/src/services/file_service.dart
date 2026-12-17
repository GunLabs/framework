
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import '../core/fx_result.dart';
import '../di/fx_service_locator.dart';

import 'log_service.dart';

class FileService {

  static final FileService _default = FileService._internal();
  FileService._internal();
  static FileService get instance =>
      FxServiceLocator.instance.find<FileService>() ?? _default;

  /// 选取 JSON 文件。
  /// - [FxSuccess(file)] 用户选中了文件
  /// - [FxSuccess(null)] 用户取消了选择
  /// - [FxFailure] 发生异常
  Future<FxResult<File?>> pickerJsonFile({String? dialogTitle}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
        dialogTitle: dialogTitle ?? '请选择导入文件',
        lockParentWindow: true,
        withData: true,
        withReadStream: true,
      );
      if (result != null && result.files.isNotEmpty) {
        return FxResult.success(File(result.files.first.path!));
      }
      return const FxResult.success(null); // 用户取消
    } on PlatformException catch (e, st) {
      LogService.instance.error('FileService', 'pickerJsonFile PlatformException', error: e, stackTrace: st);
      return FxResult.failure(e, 'pickerJsonFile PlatformException');
    } catch (e, st) {
      LogService.instance.error('FileService', 'pickerJsonFile failed', error: e, stackTrace: st);
      return FxResult.failure(e, 'pickerJsonFile failed');
    }
  }

  /// 选取 CSV 文件。
  /// - [FxSuccess(file)] 用户选中了文件
  /// - [FxSuccess(null)] 用户取消了选择
  /// - [FxFailure] 发生异常
  Future<FxResult<File?>> pickerCSVFile({String? dialogTitle}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
        dialogTitle: dialogTitle ?? '请选择导入文件',
        lockParentWindow: true,
        withData: true,
        withReadStream: true,
      );
      if (result != null && result.files.isNotEmpty) {
        return FxResult.success(File(result.files.first.path!));
      }
      return const FxResult.success(null); // 用户取消
    } on PlatformException catch (e, st) {
      LogService.instance.error('FileService', 'pickerCSVFile PlatformException', error: e, stackTrace: st);
      return FxResult.failure(e, 'pickerCSVFile PlatformException');
    } catch (e, st) {
      LogService.instance.error('FileService', 'pickerCSVFile failed', error: e, stackTrace: st);
      return FxResult.failure(e, 'pickerCSVFile failed');
    }
  }

  /// 选取 SQLite 文件。
  /// - [FxSuccess(file)] 用户选中了文件
  /// - [FxSuccess(null)] 用户取消了选择
  /// - [FxFailure] 发生异常
  Future<FxResult<File?>> pickerSQLiteFile({String? dialogTitle}) async {
    /// https://github.com/miguelpruivo/flutter_file_picker/issues/1051
    /// https://github.com/miguelpruivo/flutter_file_picker/issues/947
    /// https://github.com/miguelpruivo/flutter_file_picker/issues/24#issuecomment-450750906
    /// 使用 FileType.custom + allowedExtensions 来选择 SQLite 文件 是存在bug的
    /// 因此这里使用 FileType.any 来选择 SQLite 文件
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
        dialogTitle: dialogTitle ?? '请选择导入文件',
        lockParentWindow: true,
        withData: true,
        withReadStream: true,
      );
      if (result != null && result.files.isNotEmpty) {
        return FxResult.success(File(result.files.first.path!));
      }
      return const FxResult.success(null); // 用户取消
    } on PlatformException catch (e, st) {
      LogService.instance.error('FileService', 'pickerSQLiteFile PlatformException', error: e, stackTrace: st);
      return FxResult.failure(e, 'pickerSQLiteFile PlatformException');
    } catch (e, st) {
      LogService.instance.error('FileService', 'pickerSQLiteFile failed', error: e, stackTrace: st);
      return FxResult.failure(e, 'pickerSQLiteFile failed');
    }
  }

  /// 读取文件内容。
  /// - [FxSuccess(content)] 读取成功
  /// - [FxFailure] 文件不存在或读取失败
  Future<FxResult<String>> readFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        return FxResult.success(await file.readAsString());
      }
      LogService.instance.warn('FileService', 'File not found: $path');
      return FxResult.failure(FileSystemException('File not found', path), 'File not found: $path');
    } catch (e, st) {
      LogService.instance.error('FileService', 'readFile failed: $path', error: e, stackTrace: st);
      return FxResult.failure(e, 'readFile failed: $path');
    }
  }

}
