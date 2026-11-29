import 'package:get/get.dart';
import 'package:flutter/material.dart';
// Import all controllers that this one needs to interact with
import 'package:invontaire_win/controllers/gestqr_controller.dart';
import 'package:invontaire_win/controllers/invontaire_controller.dart';
import 'package:invontaire_win/controllers/invontaire_filtering_controller.dart';
import 'package:invontaire_win/controllers/lemplacement_controller.dart';
import 'package:invontaire_win/controllers/pointage_controller.dart';
import 'package:invontaire_win/controllers/product_controller.dart';
import 'package:invontaire_win/controllers/user_controller.dart';
// Import all views
import 'package:invontaire_win/view/gestqr.dart';
import 'package:invontaire_win/view/invontaire_filtering.dart';
import 'package:invontaire_win/view/invontaire_page.dart';
import 'package:invontaire_win/view/pointage.dart';
import 'package:invontaire_win/view/product.dart';
import 'package:invontaire_win/view/userpage.dart';
import 'package:invontaire_win/view/lemplacement.dart';
import 'package:invontaire_win/view/settings.dart';

class HomeController extends GetxController {
  // Observables
  var selectedIndex = 0.obs;
  var sidebarCollapsed = false.obs;

  void toggleSidebar() => sidebarCollapsed.toggle();

  // Navigation Setup
  late PageController pageController;
  late List<PageScreenView> pageScreenViews;

  // Controllers (Access on demand via Get.find)
  InvontaireController get _invontaireController =>
      Get.find<InvontaireController>();
  UserController get _userController => Get.find<UserController>();
  LemplacementController get _lemplacementController =>
      Get.find<LemplacementController>();
  GestqrController get _gestqrController => Get.find<GestqrController>();
  PointageController get _pointageController => Get.find<PointageController>();
  ProductController get _productController => Get.find<ProductController>();
  InvontaireFilteringController get _invontaireFilteringController =>
      Get.find<InvontaireFilteringController>();

  @override
  void onInit() {
    super.onInit();
    pageController = PageController();

    // Define Page Structure
    pageScreenViews = [
      // Index 0: Dashboard (Home)
      PageScreenView(
        title: 'Inventaire',
        icon: Icons.fact_check_outlined,
        page: InvontairePage(),
      ),

      // Index 1: Articles (QR Management)
      PageScreenView(
        title: 'Étiquettes',
        icon: Icons.qr_code_2_rounded,
        page: GestqrPage(),
      ),

      // Index 2: Upload
      PageScreenView(
        title: 'Articles',
        icon: Icons.inventory_2_outlined,
        page: ProductPage(),
      ),

      // Index 3: Users
      PageScreenView(
        title: 'Utilisateurs',
        icon: Icons.group_outlined,
        page: UserPage(),
      ),

      // Index 4: Locations
      PageScreenView(
        title: 'Emplacements',
        icon: Icons.place_outlined,
        page: LemplacementPage(),
      ),

      // Index 5: Pointages
      PageScreenView(
        title: 'Pointages',
        icon: Icons.checklist_rtl_rounded,
        page: PointagePage(),
      ),
      PageScreenView(
        title: 'État Inventaire',
        icon: Icons.analytics_outlined,
        page: InvontaireFilteringPage(),
      ),
      // Index 7: Paramètres
      PageScreenView(
        title: 'Paramètres',
        icon: Icons.settings_outlined,
        page: const SettingsPage(),
      ),
    ];
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  /// Handles navigation and triggers necessary data fetching when a tab is selected.
  void switcher(int index) async {
    // 1. Update the index and animate to the new page
    selectedIndex.value = index;
    pageController.jumpToPage(index);

    // 2. Reset the page's filters and search to their defaults, then load
    //    fresh data. Each resetFilters() clears the search text, dropdowns
    //    and dates of that page only, then refetches.
    switch (index) {
      case 0: // Inventaire
        _invontaireController.resetFilters();
        break;
      case 1: // Étiquettes
        _gestqrController.resetFilters();
        break;
      case 2: // Articles
        if (_productController.products.isEmpty) {
          await _productController.fetchProducts();
        }
        _productController.resetFilters();
        break;
      case 3: // Utilisateurs
        await _userController.fetchUsers();
        break;
      case 4: // Emplacements
        await _lemplacementController.fetchLemplacements();
        break;
      case 5: // Pointages
        await _pointageController.fetchPointages();
        break;
      case 6: // État Inventaire
        _invontaireFilteringController.resetFilters();
        break;
    }
  }
}

class PageScreenView {
  final String title;
  final IconData icon;
  final Widget page;
  PageScreenView({required this.title, required this.icon, required this.page});
}
