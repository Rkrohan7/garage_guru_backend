class ApiConfig {
  // Base URL - Change this to your actual API server URL
  // For Android Emulator: use 'http://10.0.2.2:8080/api'
  // For iOS Simulator: use 'http://127.0.0.1:8080/api'
  // For Physical Device: use your computer's IP (e.g., 'http://192.168.1.100:8080/api')
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  // Auth endpoints
  static const String signup = '/auth/signup';
  static const String login = '/auth/login';

  // User endpoints
  static const String users = '/users';

  // Garage endpoints
  static const String garages = '/garages';

  // Owner endpoints
  static const String owners = '/owners';

  // Team Member endpoints
  static const String teamMembers = '/team-members';

  // Spare Parts endpoints
  static const String spareParts = '/spare-parts';

  // Lubes endpoints
  static const String lubes = '/lubes';

  // Services endpoints
  static const String services = '/services';

  // Job Cards endpoints
  static const String jobCards = '/job-cards';

  // Payments endpoints
  static const String payments = '/payments';

  // Expenses endpoints
  static const String expenses = '/expenses';

  // Invoice endpoints
  static const String invoices = '/invoices';

  // Cashbook endpoints
  static const String cashbook = '/cashbook';

  // Timeout durations
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
