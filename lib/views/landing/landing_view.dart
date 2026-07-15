import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../monitor/target_monitor_view.dart';
import '../auth/auth_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/translations.dart'; // استيراد الترجمات
import '../../main.dart'; // لاستدعاء setLocale

class LandingView extends StatefulWidget {
  const LandingView({super.key});

  @override
  State<LandingView> createState() => _LandingViewState();
}

class _LandingViewState extends State<LandingView> {
  final _ipController = TextEditingController();
  final _supabaseService = SupabaseService();
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  void _handleCheck(AppTranslations trans) async {
    final cleanIp = _ipController.text.trim();
    if (cleanIp.isEmpty) return;

    setState(() {
      _isLoading = true;
      _result = null;
    });

    try {
      final res = await _supabaseService.checkIpAddress(cleanIp);
      setState(() {
        _result = res;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(trans.translate('invalid_ip_err', arg: e.toString())),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToMonitor(AppTranslations trans) {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(trans.translate('require_login_alert')),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AuthView()),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TargetMonitorView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trans = AppTranslations.of(context); // كائن جلب النصوص المترجمة
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // ✅ زيادة عرض منطقة الـ leading لتتسع للنص كاملاً دون انضغاط
        leadingWidth: 100,
        leading: Align(
          alignment: Alignment.center,
          child: TextButton(
            onPressed: () {
              MyApp.setLocale(
                context,
                isArabic ? const Locale('en') : const Locale('ar'),
              );
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              isArabic ? 'English' : 'العربية',
              style: TextStyle(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ),
        actions: [
          if (_supabase.auth.currentUser != null)
            IconButton(
              icon: const Icon(
                Icons.dashboard_customize_outlined,
                color: Colors.white,
              ),
              onPressed: () => _navigateToMonitor(trans),
            ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '🛡️ ${trans.translate('app_title')}',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  trans.translate('clean_ip_desc'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[400],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ipController,
                        decoration: InputDecoration(
                          hintText: trans.translate('enter_ip'),
                          filled: true,
                          fillColor: theme.cardColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isLoading ? null : () => _handleCheck(trans),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 18,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              trans.translate('scan_now'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),
                if (_result != null) _buildResultCard(theme, trans),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(ThemeData theme, AppTranslations trans) {
    final isBlocked = _result != null && _result!['is_blocked'] == true;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBlocked
              ? theme.colorScheme.error
              : theme.colorScheme.secondary,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                isBlocked ? Icons.gpp_bad_rounded : Icons.verified_user_rounded,
                color: isBlocked
                    ? theme.colorScheme.error
                    : theme.colorScheme.secondary,
                size: 48,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBlocked
                          ? trans.translate('blocked_status')
                          : trans.translate('safe_status'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      trans.translate('dnsbl_check_success'),
                      style: TextStyle(color: Colors.grey[400], fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(color: Colors.grey, height: 1),
          ),
          ElevatedButton.icon(
            onPressed: () => _navigateToMonitor(trans),
            icon: const Icon(Icons.notifications_active_outlined, size: 20),
            label: Text(
              trans.translate('enable_monitoring'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey[800],
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
