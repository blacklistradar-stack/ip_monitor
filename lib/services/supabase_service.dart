import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final _client = Supabase.instance.client;
  static const String _tableName = 'monitored_targets';

  /// دالة فحص الـ IP الفوري من قاعدة البيانات مباشرة بدقة عالية
  Future<Map<String, dynamic>> checkIpAddress(String ip) async {
    try {
      final response = await _client
          .from(_tableName)
          .select()
          .eq('target_address', ip)
          .maybeSingle();

      // طباعة في الـ Console لمراقبة النتيجة أثناء الفحص التجريبي
      print('🔍 نتيجة الفحص من السيرفر للـ IP ($ip): $response');

      if (response != null) {
        // نتحقق من القيمة ونحولها إلى bool صريح لمنع أي لبس في لغة Dart
        final bool blockedStatus = response['is_blocked'] == true;
        return {'is_blocked': blockedStatus};
      }

      // إذا لم يكن الـ IP موجوداً في قاعدة البيانات على الإطلاق
      return {'is_blocked': false};
    } on PostgrestException catch (error) {
      throw Exception('خطأ قاعدة البيانات: ${error.message}');
    } catch (e) {
      throw Exception('حدث خطأ غير متوقع: $e');
    }
  }

  /// جلب الأهداف المراقبة الخاصة بالمستخدم الحالي
  Stream<List<Map<String, dynamic>>> getMonitoredTargets() {
    return _client
        .from(_tableName)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }

  /// إضافة هدف جديد للمراقبة
  Future<void> addMonitoredTarget(String address, String type) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('يجب تسجيل الدخول أولاً');

    await _client.from(_tableName).insert({
      'user_id': user.id,
      'target_address': address,
      'target_type': type,
      'is_blocked': false,
    });
  }

  // دالة حذف عنوان IP من المراقبة المستمرة باستخدام الـ ID الخاص به
  Future<void> deleteMonitoredTarget(String id) async {
    try {
      await _client
          .from('monitored_targets') // تأكد من مطابقة اسم الجدول لديك
          .delete()
          .eq('id', id);
    } on PostgrestException catch (error) {
      throw Exception('فشل حذف العنوان: ${error.message}');
    } catch (e) {
      throw Exception('حدث خطأ غير متوقع أثناء الحذف: $e');
    }
  }
}
