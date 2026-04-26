// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  static const String appName = 'Lunar Jewellers';
  static const String packageName = 'com.lunar.jewellers';

  // Firebase Cloud Function URLs
  static const String getGoldPriceUrl =
      'https://us-central1-goldapp-prod-b5cec.cloudfunctions.net/getLatestGoldPrice';
  static const String updateOrderStatusUrl =
      'https://us-central1-goldapp-prod-b5cec.cloudfunctions.net/updateOrderStatus';

  // FCM
  static const String fcmSenderId = '526532793451';

  // Firestore Collections
  static const String usersCollection     = 'users';
  static const String productsCollection  = 'products';
  static const String categoriesCollection = 'categories';
  static const String ordersCollection    = 'orders';
  static const String bannersCollection   = 'banners';
  static const String pricesCollection    = 'dailyPrices';
}