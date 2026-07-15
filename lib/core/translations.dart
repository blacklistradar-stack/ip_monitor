import 'package:flutter/material.dart';

class AppTranslations {
  final Locale locale;

  AppTranslations(this.locale);

  static AppTranslations of(BuildContext context) {
    return Localizations.of<AppTranslations>(context, AppTranslations) ??
        AppTranslations(const Locale('ar'));
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'Global Ban Radar',
      'scan_now': 'Scan Now',
      'checking': 'Checking...',
      'enter_ip': 'Enter IP address (e.g., 1.2.3.4)',
      'clean_ip_desc':
          'Scan any IP or domain and make sure it is safe from blacklists.',
      'safe_status': 'The address is completely safe and clean',
      'blocked_status': 'The address is blocked and blacklisted!',
      'dnsbl_check_success': 'Scanned via global DNSBL servers successfully.',
      'enable_monitoring': 'Enable continuous monitoring & alerts 🚨',
      'require_login_alert':
          'Please login first to enable continuous monitoring! 🔐',
      'dashboard_title': 'Dashboard & Monitoring',
      'monitored_list': 'Monitored IPs List',
      'add_ip_btn': 'Add IP to Monitor',
      'logout': 'Logout',
      'no_targets':
          'No IPs under monitoring currently.\nAdd your first IP to start.',
      'blocked': 'Blocked',
      'clean': 'Clean',
      'last_checked': 'Last Checked',
      'delete_confirm_title': 'Confirm Delete',
      'delete_confirm_desc':
          'Are you sure you want to stop monitoring this address: {}?',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'deleted_success': 'Target removed from monitoring successfully ✅',
      'login_title': 'Sign In to Radar',
      'register_title': 'Create New Account',
      'login_desc': 'Enter your credentials to access the dashboard',
      'register_desc': 'Start monitoring your IPs and get notified instantly',
      'email_label': 'Email Address',
      'email_validation_empty': 'Please enter your email',
      'email_validation_invalid': 'Please enter a valid email address',
      'password_label': 'Password',
      'password_validation_empty': 'Please enter your password',
      'password_validation_min': 'Password must be at least 6 characters',
      'sign_in_btn': 'Sign In 🚀',
      'sign_up_btn': 'Sign Up ✨',
      'have_account': 'Already have an account? Sign in now',
      'dont_have_account': 'Don\'t have an account? Create one now',
      'invalid_ip_err': 'Scan error: {}',
    },
    'ar': {
      'app_title': 'رادار الحظر العالمي',
      'scan_now': 'افحص الآن',
      'checking': 'جاري الفحص...',
      'enter_ip': 'أدخل الـ IP هنا (مثال: 1.2.3.4)',
      'clean_ip_desc':
          'افحص أي عنوان IP أو نطاق فوراً وتأكد من سلامته من القوائم السوداء',
      'safe_status': 'العنوان سليم ونظيف تماماً',
      'blocked_status': 'العنوان محظور ومدرج في القوائم!',
      'dnsbl_check_success': 'تم الفحص عبر خوادم DNSBL العالمية بنجاح.',
      'enable_monitoring': 'تفعيل المراقبة المستمرة والتنبيهات 🚨',
      'require_login_alert':
          'الرجاء تسجيل الدخول أولاً لتفعيل المراقبة المستمرة! 🔐',
      'dashboard_title': 'لوحة التحكم والمراقبة',
      'monitored_list': 'قائمة العناوين المراقبة حالياً',
      'add_ip_btn': 'إضافة IP للمراقبة',
      'logout': 'تسجيل الخروج',
      'no_targets':
          'لا توجد عناوين تحت المراقبة حالياً.\nأضف أول عنوان لبدء المراقبة.',
      'blocked': 'محظور',
      'clean': 'سليم',
      'last_checked': 'آخر فحص',
      'delete_confirm_title': 'تأكيد الحذف',
      'delete_confirm_desc': 'هل أنت متأكد من إلغاء مراقبة العنوان {}؟',
      'cancel': 'إلغاء',
      'delete': 'حذف',
      'deleted_success': 'تم إزالة العنوان من المراقبة بنجاح ✅',
      'login_title': 'تسجيل الدخول للرادار',
      'register_title': 'إنشاء حساب جديد',
      'login_desc': 'أدخل بياناتك للوصول إلى لوحة التحكم والمراقبة',
      'register_desc': 'ابدأ بمراقبة عناوينك فوراً واحصل على التنبيهات',
      'email_label': 'البريد الإلكتروني',
      'email_validation_empty': 'الرجاء إدخال البريد الإلكتروني',
      'email_validation_invalid': 'الرجاء إدخال بريد إلكتروني صحيح',
      'password_label': 'كلمة المرور',
      'password_validation_empty': 'الرجاء إدخال كلمة المرور',
      'password_validation_min': 'يجب أن لا تقل كلمة المرور عن 6 خانات',
      'sign_in_btn': 'تسجيل الدخول 🚀',
      'sign_up_btn': 'إنشاء حساب جديد ✨',
      'have_account': 'لديك حساب بالفعل؟ سجل دخولك الآن',
      'dont_have_account': 'ليس لديك حساب؟ اصنع حساباً جديداً بنقرة واحدة',
      'invalid_ip_err': 'خطأ في الفحص: {}',
    },
  };

  String translate(String key, {String? arg}) {
    String text = _localizedValues[locale.languageCode]?[key] ?? key;
    if (arg != null) {
      text = text.replaceFirst('{}', arg);
    }
    return text;
  }
}

// كلاس مساعدة (Delegate) لتسجيل الترجمة في فلاتر
class AppTranslationsDelegate extends LocalizationsDelegate<AppTranslations> {
  const AppTranslationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppTranslations> load(Locale locale) async => AppTranslations(locale);

  @override
  bool shouldReload(AppTranslationsDelegate old) => false;
}
