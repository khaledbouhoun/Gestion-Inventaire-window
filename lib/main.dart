import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/controllers/invontaire_controller.dart';
import 'package:invontaire_win/controllers/invontaire_filtering_controller.dart';
import 'package:invontaire_win/controllers/lemplacement_controller.dart';
import 'package:invontaire_win/controllers/pointage_controller.dart';
import 'package:invontaire_win/controllers/product_controller.dart';
import 'package:invontaire_win/controllers/upload_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:invontaire_win/constant/theme.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/controllers/user_controller.dart';
import 'package:invontaire_win/controllers/gestqr_controller.dart';
import 'package:invontaire_win/controllers/home_controller.dart';
import 'package:invontaire_win/controllers/settings_controller.dart';
import 'package:invontaire_win/view/home.dart';
import 'package:invontaire_win/view/admin_login.dart';
import 'package:invontaire_win/class/admin_session.dart';
import 'package:invontaire_win/functions/app_snackbar.dart';

// --- 1. MyServices (Async Dependency) ---
class MyServices extends GetxService {
  late SharedPreferences sharedPreferences;

  // Initialize SharedPreferences asynchronously
  Future<MyServices> init() async {
    sharedPreferences = await SharedPreferences.getInstance();
    return this;
  }
}

// --- 2. Initial Bindings (Dependency Injection) ---
// Only the core services: the controllers load server data in onInit, which
// needs the administrator's token, so they are created after sign-in.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core Services/Dependencies
    Get.lazyPut(() => Get.find<MyServices>());
    Get.lazyPut(() => AppLink());
    Get.lazyPut(() => Crud(), fenix: true);
  }
}

/// Controllers of the back-office, created once an administrator signed in.
class AdminBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<HomeController>()) return; // signed in again after expiry
    Get.put(SettingsController(), permanent: true);
    Get.put(LemplacementController(), permanent: true);
    Get.put(PointageController(), permanent: true);
    Get.put(UserController(), permanent: true);
    Get.put(GestqrController(), permanent: true);
    Get.put(ProductController(), permanent: true);
    Get.put(InvontaireController(), permanent: true);
    Get.put(UploadController(), permanent: true);
    Get.put(InvontaireFilteringController(), permanent: true);
    Get.put(HomeController(), permanent: true);
  }
}

/// Sign-in screen, shown at start and when the session expires.
void showAdminLogin({String? message}) {
  Get.offAll(() => AdminLoginPage(message: message, onLoggedIn: openBackOffice));
}

void openBackOffice() {
  AdminBinding().dependencies();
  Get.offAll(() => HomePage());
}

// --- 3. Main Function ---
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize MyServices first since it's async
  await Get.putAsync(() => MyServices().init());

  AdminSession.onExpired = () {
    if (!AdminSession.isLoggedIn) return;
    AdminSession.clear();
    showAdminLogin(message: 'Session expirée : reconnectez-vous.');
  };

  // Run the application
  runApp(const MyApp());
}

// --- 4. Root Application Widget ---
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Inventaire App',
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      home: const AdminLoginPage(onLoggedIn: openBackOffice),
      theme:  AppTheme.lightTheme,
    );
  }
}
