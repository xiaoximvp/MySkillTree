import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../repositories/settings_repository.dart';

/// AI 服务：OpenAI Chat Completions 兼容接口封装
///
/// 支持自定义 baseUrl（国内可填 DeepSeek 等兼容接口）
class AIService {
  AIService._();
  static final AIService instance = AIService._();

  late final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  /// 是否配置了 API Key
  bool get hasApiKey => SettingsRepository.instance.hasApiKey;

  /// 检查网络连通性
  Future<bool> hasNetwork() async {
    try {
      final result = await Connectivity().checkConnectivity();
      // connectivity_plus 6+ 返回 List<ConnectivityResult>
      return result.isNotEmpty && !result.contains(ConnectivityResult.none);
    } catch (_) {
      return true; // 无法检测时放行，由请求超时兜底
    }
  }

  /// 通用 Chat Completions 请求
  /// [messages] 为消息列表 [{role, content}]
  /// 返回解析后的 content 字符串
  Future<String> chat(
    List<Map<String, String>> messages, {
    double temperature = 0.7,
    int maxRetry = 2,
  }) async {
    final settings = SettingsRepository.instance;
    final baseUrl = settings.aiBaseUrl;
    final model = settings.aiModel;
    final apiKey = settings.apiKey;

    if (apiKey.isEmpty) {
      throw AIServiceException('no_key', 'API Key 未配置');
    }

    var lastError = '';
    for (var attempt = 0; attempt <= maxRetry; attempt++) {
      try {
        final response = await _dio.post(
          '$baseUrl/chat/completions',
          data: jsonEncode({
            'model': model,
            'messages': messages,
            'temperature': temperature,
          }),
          options: Options(
            headers: {
              'Authorization': 'Bearer $apiKey',
              'Content-Type': 'application/json',
            },
          ),
        );
        final data = response.data;
        final content = data?['choices']?[0]?['message']?['content'];
        if (content is String && content.isNotEmpty) {
          return content;
        }
        lastError = 'AI 返回内容为空';
      } on DioException catch (e) {
        lastError = _describeDioError(e);
        // 超时/网络错误重试，业务错误（4xx/5xx）不重试
        final type = e.type;
        if (type != DioExceptionType.connectionTimeout &&
            type != DioExceptionType.receiveTimeout &&
            type != DioExceptionType.connectionError) {
          break;
        }
      } catch (e) {
        lastError = e.toString();
      }
      if (attempt < maxRetry) {
        await Future.delayed(Duration(seconds: (attempt + 1) * 2)); // 指数退避
      }
    }
    throw AIServiceException('failed', lastError);
  }

  String _describeDioError(DioException e) {
    if (e.response != null) {
      final status = e.response?.statusCode;
      final msg = e.response?.data;
      if (msg is Map && msg['error'] is Map) {
        return 'HTTP $status: ${msg['error']['message']}';
      }
      return 'HTTP $status: ${e.message}';
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return '连接超时';
      case DioExceptionType.receiveTimeout:
        return '响应超时';
      case DioExceptionType.connectionError:
        return '网络连接失败';
      default:
        return e.message ?? '请求失败';
    }
  }

  /// 从 AI 返回文本中提取 JSON（容忍 markdown 代码块包裹）
  static Map<String, dynamic>? extractJson(String text) {
    final trimmed = text.trim();
    // 去除 ```json ... ``` 包裹
    final codeBlock = RegExp(r'```(?:json)?\s*([\s\S]*?)```').firstMatch(trimmed);
    final candidate = codeBlock != null ? codeBlock.group(1)! : trimmed;
    try {
      final decoded = jsonDecode(candidate);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    // 尝试截取第一个 { 到最后一个 }
    final start = trimmed.indexOf('{');
    final end = trimmed.lastIndexOf('}');
    if (start >= 0 && end > start) {
      try {
        final decoded = jsonDecode(trimmed.substring(start, end + 1));
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return null;
  }

  /// 测试 AI 接口连通性：发送最小请求，返回 (成功, 消息)
  Future<(bool, String)> testConnection() async {
    final settings = SettingsRepository.instance;
    final baseUrl = settings.aiBaseUrl;
    final model = settings.aiModel;
    final apiKey = settings.apiKey;

    if (apiKey.isEmpty) {
      return (false, 'API Key 未配置');
    }
    try {
      final response = await _dio.get(
        '$baseUrl/models',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
      );
      // /models 接口成功即视为连通
      return (true, '✅ 连接成功（${response.statusCode}）\n接口：$baseUrl');
    } on DioException catch (e) {
      // /models 可能不被所有兼容服务支持，回退到最小 chat 请求
      if (e.response?.statusCode == 404 || e.response?.statusCode == 405) {
        try {
          final content = await chat(
            [
              {'role': 'user', 'content': 'ping'},
            ],
            maxRetry: 0,
            temperature: 0,
          );
          if (content.isNotEmpty) {
            return (true, '✅ 连接成功（chat 测试通过）\n接口：$baseUrl\n模型：$model');
          }
          return (false, '响应为空');
        } on AIServiceException catch (ce) {
          return (false, '❌ 连接失败：${ce.message}');
        } catch (err) {
          return (false, '❌ 连接失败：$err');
        }
      }
      return (false, '❌ 连接失败：${_describeDioError(e)}');
    } catch (e) {
      return (false, '❌ 连接失败：$e');
    }
  }
}

class AIServiceException implements Exception {
  final String code;
  final String message;
  AIServiceException(this.code, this.message);
  @override
  String toString() => message;
}
