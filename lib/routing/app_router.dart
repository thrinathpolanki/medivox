import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/adherence/presentation/adherence_reports_screen.dart';
import '../features/adherence/presentation/adherence_screen.dart';
import '../features/adherence/presentation/dose_history_screen.dart';
import '../features/adherence/presentation/medicine_wise_adherence_screen.dart';
import '../features/reminders/presentation/reminder_notification_screen.dart';
import '../features/speech/speech_providers.dart';
import '../features/speech/speech_stop_observer.dart';
import '../features/reminders/presentation/reminder_settings_screen.dart';
import '../features/reminders/presentation/todays_schedule_screen.dart';
import '../features/recognition/presentation/medicine_identification_result_screen.dart';
import '../features/recognition/presentation/medicine_scan_screen.dart';
import '../features/recognition/presentation/medicine_verification_screen.dart';
import '../features/recognition/presentation/multiple_medicine_scan_results_screen.dart';
import '../features/recognition/presentation/packaging_reader_screen.dart';
import '../features/recognition/presentation/scan_guidance_screen.dart';
import '../features/recognition/presentation/similar_medicine_warning_screen.dart';
import '../features/recognition/presentation/unregistered_medicine_screen.dart';
import '../features/voice_assistant/voice_assistant_screen.dart';
import '../features/camera/live_camera_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/medicine/presentation/add_medicine_screen.dart';
import '../features/medicine/presentation/delete_medicine_confirmation_screen.dart';
import '../features/medicine/presentation/edit_medicine_screen.dart';
import '../features/medicine/presentation/medicine_detail_screen.dart';
import '../features/medicine/presentation/medicine_information_screen.dart';
import '../features/medicine/presentation/medicine_photo_capture_screen.dart';
import '../features/medicine/presentation/medicine_review_screen.dart';
import '../features/medicine/presentation/medicine_saved_screen.dart';
import '../features/medicine/presentation/medicine_schedule_setup_screen.dart';
import '../features/medicine/presentation/my_medicines_screen.dart';
import '../features/onboarding/data/settings_controller.dart';
import '../features/onboarding/domain/app_settings.dart';
import '../features/onboarding/domain/storage_mode.dart';
import '../features/onboarding/presentation/accessibility_setup_screen.dart';
import '../features/onboarding/presentation/google_sign_in_screen.dart';
import '../features/onboarding/presentation/language_selection_screen.dart';
import '../features/onboarding/presentation/local_profile_setup_screen.dart';
import '../features/onboarding/presentation/onboarding_complete_screen.dart';
import '../features/onboarding/presentation/privacy_policy_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/storage_selection_screen.dart';
import '../features/onboarding/presentation/terms_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';

const onboardingRoutes = [
  '/welcome',
  '/terms',
  '/privacy',
  '/storage',
  '/google-signin',
  '/local-profile',
  '/language',
  '/accessibility',
  '/complete',
];

/// Pure redirect logic (unit-tested). Rules:
///  * Never depends on connectivity, so losing internet never sends anyone
///    back to onboarding.
///  * Completed users never see storage selection again on launch.
///  * A revised legal document forces re-acknowledgement.
String? onboardingRedirect(AppSettings s, String loc) {
  if (loc == '/splash') return null;
  final isLegal = loc == '/terms' || loc == '/privacy';

  if (s.onboardingCompleted) {
    if (!s.legalCurrent) {
      if (isLegal) return null;
      return s.termsCurrent ? '/privacy' : '/terms';
    }
    if (isLegal) return null;
    if (onboardingRoutes.contains(loc)) return '/home';
    return null;
  }

  if (!onboardingRoutes.contains(loc)) return '/welcome';
  switch (loc) {
    case '/welcome':
    case '/terms':
      return null;
    case '/privacy':
      return s.termsCurrent ? null : '/terms';
    case '/storage':
    case '/google-signin':
    case '/local-profile':
      if (!s.termsCurrent) return '/terms';
      if (!s.privacyCurrent) return '/privacy';
      return null;
    default: // /language, /accessibility, /complete
      if (!s.termsCurrent) return '/terms';
      if (!s.privacyCurrent) return '/privacy';
      if (s.storageMode == StorageMode.none) return '/storage';
      return null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AppSettings>(settingsProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    observers: [SpeechStopObserver(() => ref.read(speechServiceProvider).stop())],
    redirect: (context, state) =>
        onboardingRedirect(ref.read(settingsProvider), state.matchedLocation),
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/terms', builder: (_, __) => const TermsScreen()),
      GoRoute(path: '/privacy', builder: (_, __) => const PrivacyPolicyScreen()),
      GoRoute(path: '/storage', builder: (_, __) => const StorageSelectionScreen()),
      GoRoute(path: '/google-signin', builder: (_, __) => const GoogleSignInScreen()),
      GoRoute(path: '/local-profile', builder: (_, __) => const LocalProfileSetupScreen()),
      GoRoute(path: '/language', builder: (_, __) => const LanguageSelectionScreen()),
      GoRoute(path: '/accessibility', builder: (_, __) => const AccessibilitySetupScreen()),
      GoRoute(path: '/complete', builder: (_, __) => const OnboardingCompleteScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/camera', builder: (_, __) => const LiveCameraScreen()),
      GoRoute(path: '/scan', builder: (_, __) => const MedicineScanScreen()),
      GoRoute(path: '/scan/guidance', builder: (_, __) => const ScanGuidanceScreen()),
      GoRoute(path: '/scan/results', builder: (_, __) => const MultipleMedicineScanResultsScreen()),
      GoRoute(
          path: '/scan/result/:index',
          builder: (_, st) => MedicineIdentificationResultScreen(index: int.tryParse(st.pathParameters['index']!) ?? 0)),
      GoRoute(
          path: '/scan/unregistered/:index',
          builder: (_, st) => UnregisteredMedicineScreen(index: int.tryParse(st.pathParameters['index']!) ?? 0)),
      GoRoute(
          path: '/scan/verify/:index',
          builder: (_, st) => MedicineVerificationScreen(index: int.tryParse(st.pathParameters['index']!) ?? 0)),
      GoRoute(
          path: '/similar',
          builder: (_, st) => SimilarMedicineWarningScreen(focusId: st.uri.queryParameters['focus'])),
      GoRoute(path: '/packaging', builder: (_, __) => const PackagingReaderScreen()),
      GoRoute(path: '/voice', builder: (_, __) => const VoiceAssistantScreen()),
      GoRoute(path: '/schedule', builder: (_, __) => const TodaysScheduleScreen()),
      GoRoute(path: '/reminders', builder: (_, __) => const ReminderSettingsScreen()),
      GoRoute(
          path: '/reminder/:doseId',
          builder: (_, st) => ReminderNotificationScreen(doseId: st.pathParameters['doseId']!)),
      GoRoute(path: '/adherence', builder: (_, __) => const AdherenceScreen()),
      GoRoute(path: '/history', builder: (_, __) => const DoseHistoryScreen()),
      GoRoute(path: '/reports', builder: (_, __) => const AdherenceReportsScreen()),
      GoRoute(path: '/reports/medicines', builder: (_, __) => const MedicineWiseAdherenceScreen()),
      // Static '/medicines/add...' routes must come before '/medicines/:id'.
      GoRoute(path: '/medicines', builder: (_, __) => const MyMedicinesScreen()),
      GoRoute(path: '/medicines/add', builder: (_, __) => const AddMedicineScreen()),
      GoRoute(path: '/medicines/add/photos', builder: (_, __) => const MedicinePhotoCaptureScreen()),
      GoRoute(path: '/medicines/add/info', builder: (_, __) => const MedicineInformationScreen()),
      GoRoute(path: '/medicines/add/schedule', builder: (_, __) => const MedicineScheduleSetupScreen()),
      GoRoute(path: '/medicines/add/review', builder: (_, __) => const MedicineReviewScreen()),
      GoRoute(
          path: '/medicines/saved/:id',
          builder: (_, st) => MedicineSavedScreen(medicineId: st.pathParameters['id']!)),
      GoRoute(
          path: '/medicines/:id',
          builder: (_, st) => MedicineDetailScreen(medicineId: st.pathParameters['id']!)),
      GoRoute(
          path: '/medicines/:id/edit',
          builder: (_, st) => EditMedicineScreen(medicineId: st.pathParameters['id']!)),
      GoRoute(
          path: '/medicines/:id/delete',
          builder: (_, st) =>
              DeleteMedicineConfirmationScreen(medicineId: st.pathParameters['id']!)),
    ],
  );
});
