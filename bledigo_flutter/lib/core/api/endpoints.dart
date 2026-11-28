class Endpoints {
  // Auth
  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  // Reclamations
  static const String reclamations = '/reclamations';
  static const String myHistory = '/reclamations/my-history';
  static const String public = '/reclamations/public';
  static const String all = '/reclamations/all';
  static String reclamationDetails(String id) => '/reclamations/$id';
  static String updateStatus(String id) => '/reclamations/$id/status';
  static String assignToAgent(String id) => '/reclamations/$id/assign';
  static String cancelReclamation(String id) => '/reclamations/$id/cancel';
  static String comments(String id) => '/reclamations/$id/comments';
  static String deleteComment(String id, String cid) => '/reclamations/$id/comments/$cid';
  static String vote(String id) => '/reclamations/$id/vote';
  
  // Services
  static const String services = '/services';
  static String serviceDetails(String id) => '/services/$id';
  static String demandService(String id) => '/services/$id/demand';
  static String updateDemand(String id, String demandId) => '/services/$id/demand/$demandId';
  static String rateService(String id) => '/services/$id/rate';

  // Users & Agents
  static const String users = '/users';
  static String toggleActive(String id) => '/users/$id/toggle-active';
  static const String agents = '/agents';
  static const String profile = '/profile/me';

  // Notifications
  static const String notifications = '/notifications';
  static String readNotification(String id) => '/notifications/$id/read';
  static const String readAllNotifications = '/notifications/read-all';
}
