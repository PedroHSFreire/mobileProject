class AppConstants {
  AppConstants._();

  // Supabase
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ftbivyddmicnhlwfnuiq.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_K_VqXVsUu8oyLTzNpzXlpw_xdgNTcbM',
  );

  static const String brapiApiToken =
      String.fromEnvironment('BRAPI_TOKEN', defaultValue: '');
  static const String brapiBaseUrl = 'https://brapi.dev/api';

  static const String alphaVantageApiKey = String.fromEnvironment(
    'ALPHA_VANTAGE_KEY', // nome correto
    defaultValue: 'FCMEDA9J1SMZXRX3',
  );
  static const String alphaVantageBaseUrl = 'https://www.alphavantage.co/query';

  static const String appName = 'FinanceApp';
  static const String appVersion = '1.0.0';

  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String biometricKey = 'biometric_enabled';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const int pageSize = 20;

  static const List<String> transactionCategories = [
    'Alimentação',
    'Transporte',
    'Moradia',
    'Saúde',
    'Educação',
    'Lazer',
    'Roupas',
    'Tecnologia',
    'Investimentos',
    'Salário',
    'Freelance',
    'Outros',
  ];
}
