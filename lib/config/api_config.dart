class ApiConfig {
  static const String baseUrl = 'https://car-rental-api-silk.vercel.app';
  
  // Auth endpoints
  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';
  static const String me = '/api/auth/me';
  static const String refresh = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';
  static const String updatePassword = '/api/auth/update-password';
  
  static const String authPrefix = '/api/auth';
  static const String carsPrefix = '/api/cars';
  static const String bookingsPrefix = '/api/bookings';
  static const String paymentsPrefix = '/api/payments';
  static const String reviewsPrefix = '/api/reviews';
  static const String usersPrefix = '/api/users';
}