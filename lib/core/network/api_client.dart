import 'package:dio/dio.dart';
import '../storage/token_storage.dart';

/// العنوان الأساسي لسيرفر SmartStep.
/// عدّل القيمة دي قبل البناء النهائي لو عايز تحوّل بين السيرفر الحي والتجريبي.
class ApiConfig {
  // السيرفر الحي
  static const String baseUrl = 'https://smartstep-uae.com/api';

  // لو عايز تجرب على السيرفر الاحتياطي وقت التطوير، استخدم السطر ده بدل اللي فوق:
  // static const String baseUrl = 'https://152.228.142.180/api';
}

/// استثناء موحّد لأخطاء الـ API عشان الشاشات تعرض رسالة واضحة للمستخدم.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, List<String>>? fieldErrors;

  ApiException(this.message, {this.statusCode, this.fieldErrors});

  @override
  String toString() => message;
}

/// عميل الاتصال بالـ API — نسخة واحدة (Singleton) تُستخدم في كل التطبيق.
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // لو قراءة التخزين الآمن فشلت لأي سبب (مشكلة في Keystore الجهاز مثلاً)،
          // لازم الطلب يكمل من غير توكن بدل ما يفشل بالكامل برسالة "تعذر الاتصال"
          // المضللة اللي مالهاش علاقة بالسيرفر أصلاً.
          try {
            final token = await TokenStorage.instance.readToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (_) {
            // تجاهل: الطلب هيكمل من غير توكن (هيتعامل كطلب مستخدم غير مسجل دخول)
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // لو السيرفر رد بـ 401، التوكن بقى غير صالح — امسحه عشان التطبيق يرجّع
          // المستخدم لشاشة الدخول بدل ما يفضل يحاول يطلب بيانات برصيد توكن ميت.
          if (error.response?.statusCode == 401) {
            await TokenStorage.instance.clear();
          }
          return handler.next(error);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;

  Dio get dio => _dio;

  /// يحوّل أي خطأ Dio لرسالة عربية واضحة، ويستخرج أخطاء التحقق (422) لو موجودة.
  ApiException mapError(DioException error) {
    final response = error.response;

    if (response == null) {
      // ملحوظة تشخيصية مؤقتة: بنضيف نوع الخطأ الحقيقي من Dio في آخر الرسالة
      // عشان نقدر نشخّص السبب الدقيق بدل ما كل الأخطاء تبان بنفس الرسالة العامة.
      return ApiException(
        'تعذّر الاتصال بالسيرفر. تأكد من اتصالك بالإنترنت وحاول مرة أخرى.\n'
        '(diag: ${error.type} — ${error.error ?? error.message})',
      );
    }

    final data = response.data;
    String message = 'حدث خطأ غير متوقع (${response.statusCode}).';
    Map<String, List<String>>? fieldErrors;

    if (data is Map) {
      if (data['message'] is String) {
        message = data['message'];
      }
      if (data['errors'] is Map) {
        fieldErrors = {};
        (data['errors'] as Map).forEach((key, value) {
          if (value is List) {
            fieldErrors![key.toString()] = value.map((e) => e.toString()).toList();
          }
        });
        // أول رسالة تحقق هتبقى الرسالة الرئيسية المعروضة للمستخدم لو مفيش message
        if (data['message'] == null && fieldErrors!.isNotEmpty) {
          message = fieldErrors!.values.first.first;
        }
      }
    }

    if (response.statusCode == 401) {
      message = 'انتهت صلاحية الجلسة، برجاء تسجيل الدخول مرة أخرى.';
    } else if (response.statusCode == 403) {
      message = (data is Map && data['message'] is String)
          ? data['message']
          : 'لا تملك صلاحية القيام بهذا الإجراء.';
    } else if (response.statusCode == 500) {
      message = 'حدث خطأ في السيرفر، برجاء المحاولة لاحقًا أو إبلاغ الدعم الفني.';
    }

    return ApiException(message, statusCode: response.statusCode, fieldErrors: fieldErrors);
  }
}
