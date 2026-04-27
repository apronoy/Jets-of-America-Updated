class Endpoints {
  static const String baseUrl =
      // 'https://overrigged-botanically-lila.ngrok-free.dev';
      // "https://babylike-unrotary-apollo.ngrok-free.dev";
      // "http://10.10.13.60:8090";
      "https://api.jetofamerica.com";

  // --- Auth Endpoints ---
  static const String login = '/accounts/auth/api/login/';
  static const String register = '/accounts/auth/api/register/';
  static const String activate = '/accounts/auth/api/activate/';
  static const String logout = '/accounts/auth/api/logout/';
  static const String forgotPassword = '/accounts/auth/api/forgot-password/';
  static const String resetPassword = '/accounts/auth/api/reset-password/';
  static const String googleLogin = '/accounts/auth/api/google-login/';

  // --- User Profile Endpoints ---
  static String userProfile(int userId) =>
      '/accounts/auth/api/user-profiles/$userId/';

  // --- Booking & Payment Endpoints ---
  static const String stripePayment = '/booked/api/payment/';
  static const String binancePayment = '/booked/api/binance/payment';
  static const String bookingList = '/booked/api/list/';

  // --- Aviapages Endpoints ---
  static const String aviapagesBaseUrl = 'https://api.aviapages.com/v3';
  static const String availabilities = '/availabilities/?has_price=true';
  static const String emptyLegs = '/empty_legs/?has_price=true';
  static const String aircraftTypes = '/aircraft_types/';
}
