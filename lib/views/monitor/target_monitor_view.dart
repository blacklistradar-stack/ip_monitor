import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/translations.dart'; // ✅ استيراد ملف الترجمة

class TargetMonitorView extends StatefulWidget {
  const TargetMonitorView({Key? key}) : super(key: key);

  @override
  State<TargetMonitorView> createState() => _TargetMonitorViewState();
}

class _TargetMonitorViewState extends State<TargetMonitorView> {
  final _supabase = Supabase.instance.client;
  final _ipController = TextEditingController();
  bool _isLoading = false;

  // دالة إضافة IP جديد إلى قاعدة البيانات للمراقبة المستمرة
  Future<void> _addNewTarget(AppTranslations trans) async {
    final ipAddress = _ipController.text.trim();
    if (ipAddress.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw trans.translate(
          'require_login_alert',
        ); // ✅ تنبيه تسجيل الدخول مترجم
      }

      // إدراج السجل الجديد في جدول قاعدة البيانات
      await _supabase.from('monitored_targets').insert({
        'target_address': ipAddress,
        'target_type': 'ip',
        'is_blocked': false,
        'user_id': user.id,
      });
      _ipController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'تم إضافة العنوان لقائمة المراقبة بنجاح! 🎯',
            ), // يمكنك إضافتها لملف الترجمة لاحقاً إن أردت
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${trans.translate('invalid_ip_err', arg: e.toString())}',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUser = _supabase.auth.currentUser;
    final trans = AppTranslations.of(context); // ✅ استدعاء المترجم

    return Scaffold(
      appBar: AppBar(
        title: Text(
          trans.translate('dashboard_title'), // ✅ عنوان الصفحة مترجم
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // حقل النص وزر الإضافة بتصميم متناسق وموحد الارتفاع
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 58, // ✅ توحيد الارتفاع مع الأزرار الأخرى في التطبيق
                    child: TextField(
                      controller: _ipController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: trans.translate(
                          'enter_ip',
                        ), // ✅ تلميح الإدخال مترجم
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        filled: true,
                        fillColor: theme.cardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _isLoading
                    ? const SizedBox(
                        width: 58,
                        height: 58,
                        child: Padding(
                          padding: EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : SizedBox(
                        height: 58,
                        width: 58,
                        child: ElevatedButton(
                          onPressed: () => _addNewTarget(trans),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
              ],
            ),
            const SizedBox(height: 24),

            // عنوان القائمة المترجم
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                trans.translate(
                  'monitored_list',
                ), // ✅ "قائمة العناوين المراقبة حالياً"
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[300],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // قائمة البث المباشر الفوري (Realtime Stream)
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _supabase
                    .from('monitored_targets')
                    .stream(primaryKey: ['id'])
                    .eq('user_id', currentUser?.id ?? '')
                    .order('created_at'),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        '${trans.translate('invalid_ip_err', arg: snapshot.error.toString())}',
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    );
                  }

                  final targets = snapshot.data ?? [];

                  if (targets.isEmpty) {
                    return Center(
                      child: Text(
                        trans.translate(
                          'no_targets',
                        ), // ✅ تعريب نص "لا توجد عناوين"
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[500],
                          height: 1.5,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: targets.length,
                    itemBuilder: (context, index) {
                      final target = targets[index];
                      final bool isBlocked = target['is_blocked'] ?? false;

                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: theme.cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isBlocked
                                ? Colors.red.withOpacity(0.5)
                                : Colors.green.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isBlocked
                                  ? Colors.red.withOpacity(0.1)
                                  : Colors.green.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isBlocked
                                  ? Icons.gpp_bad_rounded
                                  : Icons.gpp_good_rounded,
                              color: isBlocked ? Colors.red : Colors.green,
                              size: 28,
                            ),
                          ),
                          title: Text(
                            target['target_address'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              isBlocked
                                  ? '🚨 ${trans.translate('blocked')}' // ✅ مترجم ومعدل
                                  : '✅ ${trans.translate('clean')}', // ✅ مترجم ومعدل
                              style: TextStyle(
                                color: isBlocked
                                    ? Colors.red[300]
                                    : Colors.green[300],
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }
}
