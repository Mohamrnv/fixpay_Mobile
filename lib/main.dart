import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Core
import 'package:fixpay_app/core/constants/app_theme.dart';
import 'package:fixpay_app/core/services/api_service.dart';
import 'package:fixpay_app/core/services/auth_service.dart';
import 'package:fixpay_app/core/services/storage_service.dart';

// Providers
import 'package:fixpay_app/providers/auth_provider.dart';
import 'package:fixpay_app/providers/task_provider.dart';

// Auth Screens
import 'package:fixpay_app/features/auth/screens/welcome_screen.dart';
import 'package:fixpay_app/features/auth/screens/login_screen.dart';
import 'package:fixpay_app/features/auth/screens/signup_screen.dart';
import 'package:fixpay_app/features/auth/screens/otp_screen.dart';
import 'package:fixpay_app/features/auth/screens/forgot_password_screen.dart';
import 'package:fixpay_app/features/auth/screens/new_password_screen.dart';

// Home Screens
import 'package:fixpay_app/features/home/screens/customer_home_screen.dart';
import 'package:fixpay_app/features/home/screens/worker_home_screen.dart';

// Category Screens
import 'package:fixpay_app/features/categories/screens/category_details_screen.dart';
import 'package:fixpay_app/features/categories/screens/worker_category_select_screen.dart';

// Task Screens
import 'package:fixpay_app/features/tasks/screens/request_form_screen.dart';
import 'package:fixpay_app/features/tasks/screens/customer_requests_screen.dart';
import 'package:fixpay_app/features/tasks/screens/worker_task_details_screen.dart';
import 'package:fixpay_app/features/tasks/screens/task_offers_screen.dart';
import 'package:fixpay_app/features/tasks/screens/worker_assigned_tasks_screen.dart';

// Chat
import 'package:fixpay_app/features/chat/screens/chat_screen.dart';

// Tracking
import 'package:fixpay_app/features/tracking/screens/live_tracking_screen.dart';

// History
import 'package:fixpay_app/features/history/screens/history_screen.dart';

// Profile
import 'package:fixpay_app/features/profile/screens/profile_screen.dart';
import 'package:fixpay_app/features/profile/screens/verification_screen.dart';

// Calendar
import 'package:fixpay_app/features/calendar/screens/worker_calendar_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FixPayApp());
}

class FixPayApp extends StatelessWidget {
  const FixPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Services
    final storageService = StorageService();
    final apiService = ApiService(storageService);
    final authService = AuthService(apiService);

    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService, storageService, apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(apiService),
        ),
      ],
      child: MaterialApp(
        title: 'FixPay',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/welcome',
        onGenerateRoute: (settings) {
          final routes = <String, WidgetBuilder>{
            '/welcome': (_) => const WelcomeScreen(),
            '/login': (_) => const LoginScreen(),
            '/signup': (_) => const SignupScreen(),
            '/otp': (_) => const OtpScreen(),
            '/forgot-password': (_) => const ForgotPasswordScreen(),
            '/new-password': (_) => const NewPasswordScreen(),
            '/reset-success': (_) => const ResetSuccessScreen(),
            '/home': (_) => const CustomerHomeScreen(),
            '/worker-home': (_) => const WorkerHomeScreen(),
            '/category-details': (_) => const CategoryDetailsScreen(),
            '/worker-category-select': (_) => const WorkerCategorySelectScreen(),
            '/request-form': (_) => const RequestFormScreen(),
            '/customer-requests': (_) => const CustomerRequestsScreen(),
            '/worker-task-details': (_) => const WorkerTaskDetailsScreen(),
            '/chat': (_) => const ChatScreen(),
            '/live-tracking': (_) => const LiveTrackingScreen(),
            '/history': (_) => const HistoryScreen(),
            '/profile': (_) => const ProfileScreen(),
            '/verification': (_) => const VerificationScreen(),
            '/worker-calendar': (_) => const WorkerCalendarScreen(),
            '/task-offers': (_) => const TaskOffersScreen(),
            '/worker-assigned': (_) => const WorkerAssignedTasksScreen(),
          };

          final builder = routes[settings.name];
          if (builder != null) {
            return MaterialPageRoute(
              builder: builder,
              settings: settings,
            );
          }
          return MaterialPageRoute(
            builder: (_) => const WelcomeScreen(),
          );
        },
      ),
    );
  }
}
