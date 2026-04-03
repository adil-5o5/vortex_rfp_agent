import 'package:go_router/go_router.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/upload/presentation/screens/upload_screen.dart';
import '../../features/processing/presentation/screens/processing_screen.dart';
import '../../features/result/presentation/screens/result_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/upload',
        builder: (context, state) => const UploadScreen(),
      ),
      GoRoute(
        path: '/processing/:filename/:outputFile',
        builder: (context, state) => ProcessingScreen(
          filename: state.pathParameters['filename']!,
          outputFile: state.pathParameters['outputFile']!,
        ),
      ),
      GoRoute(
        path: '/result/:outputFile',
        builder: (context, state) => ResultScreen(
          outputFile: state.pathParameters['outputFile']!,
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
