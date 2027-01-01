import 'package:material_ui/material_ui.dart';

/// Supported interface languages for lightweight offline localization & RTL support.
enum AppLanguage {
  en('en', 'English (LTR)', TextDirection.ltr),
  ar('ar', 'العربية (RTL)', TextDirection.rtl),
  fr('fr', 'Français (LTR)', TextDirection.ltr);

  const AppLanguage(this.code, this.label, this.direction);

  final String code;
  final String label;
  final TextDirection direction;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.en,
    );
  }
}

/// Offline string lookup dictionary keeping UI copy decoupled from widgets.
class LocalizationService {
  const LocalizationService._();

  static const Map<AppLanguage, Map<String, String>> _strings = {
    AppLanguage.en: {
      'app_title': 'Offline Quiz App',
      'tab_dashboard': 'Dashboard',
      'tab_progress': 'Progress',
      'tab_profile': 'Profile',
      'profile_settings': 'Student Profile & Settings',
      'accounts': 'Accounts & Security',
      'exam_schedule': 'Exam Schedule & Timers',
      'question_manager': 'Question Manager (CRUD)',
      'sync_queue': 'Cloud Sync Queue & Integrity',
      'accessibility': 'Accessibility & Localization',
      'export_report': 'Export Performance Report (CSV)',
    },
    AppLanguage.ar: {
      'app_title': 'تطبيق الاختبارات الأكاديمية',
      'tab_dashboard': 'الرئيسية',
      'tab_progress': 'التقدم',
      'tab_profile': 'الحساب',
      'profile_settings': 'الملف الشخصي والإعدادات',
      'accounts': 'الحسابات والأمان',
      'exam_schedule': 'جدول الاختبارات والمؤقتات',
      'question_manager': 'إدارة الأسئلة والمناهج',
      'sync_queue': 'قائمة المزامنة وفحص السلامة',
      'accessibility': 'إمكانية الوصول واللغة',
      'export_report': 'تصدير تقرير الأداء (CSV)',
    },
    AppLanguage.fr: {
      'app_title': 'Application de Quiz Académique',
      'tab_dashboard': 'Accueil',
      'tab_progress': 'Progrès',
      'tab_profile': 'Profil',
      'profile_settings': 'Profil étudiant et paramètres',
      'accounts': 'Comptes et sécurité',
      'exam_schedule': 'Calendrier et minuteries',
      'question_manager': 'Gestionnaire de questions',
      'sync_queue': 'File de synchronisation et intégrité',
      'accessibility': 'Accessibilité et langue',
      'export_report': 'Exporter le rapport (CSV)',
    },
  };

  static String tr(AppLanguage lang, String key) {
    return _strings[lang]?[key] ?? _strings[AppLanguage.en]?[key] ?? key;
  }
}
