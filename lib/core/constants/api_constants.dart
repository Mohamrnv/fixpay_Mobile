class ApiConstants {
  ApiConstants._();

  // Base URL — Android emulator maps 10.0.2.2 to host localhost
  // For physical device, change to your machine's local IP
  static const String baseUrl = 'http://192.168.1.4:2001/api';
  static const String socketUrl = 'http://192.168.1.4:2001';

  // Auth
  static const String register = '/user/register';
  static const String login = '/user/login';
  static const String logout = '/user/logout';
  static const String googleLogin = '/user/google-login';
  static const String confirmEmail = '/user/confirmEmail';
  static const String resendOtp = '/user/resend-confirmation-otp';
  static const String completeProfile = '/user/complete-profile';
  static const String verifyIdentity = '/user/verify-identity';
  static const String uploadAvatar = '/user/upload';
  static const String forgotPassword = '/user/forgotPassword';
  static const String resendResetOtp = '/user/resend-resetpassword-otp';
  static const String resetPassword = '/user/resetPassword';

  // User
  static String userById(String id) => '/user/$id';

  // Categories
  static const String categories = '/categories';
  static String categoryById(String id) => '/categories/$id';
  static String workersInCategory(String id) => '/categories/$id/workers';

  // Tasks
  static const String openTasks = '/tasks/open';
  static const String workerTasks = '/tasks/worker';
  static const String workerAssigned = '/tasks/worker/assigned';
  static const String completedTasks = '/tasks/completed';
  static const String customerTasks = '/tasks/customer';
  static const String createTask = '/tasks';
  static String taskById(String id) => '/tasks/$id';
  static String taskOffers(String id) => '/tasks/$id/offers';
  static String completeTask(String id) => '/tasks/$id/complete';
  static String rateTask(String id) => '/tasks/$id/rate';
  static String recommendWorkers(String id) => '/tasks/$id/recommend-workers';

  // Offers
  static const String createOffer = '/offers';
  static String acceptOffer(String id) => '/offers/$id/accept';
  static String counterOffer(String id) => '/offers/$id/counter';
  static String respondOffer(String id) => '/offers/$id/respond';
  static String myOfferForTask(String taskId) => '/offers/task/$taskId/my-offer';

  // Messages
  static const String sendMessage = '/messages';
  static String chatHistory(String otherUserId) => '/messages/$otherUserId';

  // Reports
  static const String createReport = '/reports';
  static const String myReports = '/reports/my-reports';
}
