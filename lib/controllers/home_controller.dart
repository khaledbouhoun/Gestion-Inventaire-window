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

class HomeController extends GetxController {
  // Observables
  var selectedIndex = 0.obs;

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
        icon: Icons.dashboard,
        page: InvontairePage(),
      ),

      // Index 1: Articles (QR Management)
      PageScreenView(
        title: 'Étiquettes',
        icon: Icons.qr_code_scanner,
        page: GestqrPage(),
      ),

      // Index 2: Upload
      PageScreenView(
        title: 'Articles',
        icon: Icons.upload_file,
        page: ProductPage(),
      ),

      // Index 3: Users
      PageScreenView(
        title: 'Utilisateurs',
        icon: Icons.person_add,
        page: UserPage(),
      ),

      // Index 4: Locations
      PageScreenView(
        title: 'Emplacements',
        icon: Icons.location_on_rounded,
        page: LemplacementPage(),
      ),

      // Index 5: Pointages
      PageScreenView(
        title: 'Pointages',
        icon: Icons.checklist_rounded,
        page: PointagePage(),
      ),
      PageScreenView(
        title: 'État Inventaire',
        icon: Icons.inventory_rounded,
        page: InvontaireFilteringPage(),
      ),
    ];
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  /// Handles navigation and triggers necessary data fetching when a tab is selected.
  void switcher(int index) {
    // 1. Update the index and animate to the new page
    selectedIndex.value = index;
    pageController.jumpToPage(index);

    // 2. Trigger data fetching for the selected page
    // Note: Controllers now have caching, so they won't refetch if data is fresh
    switch (index) {
      case 0: // Dashboard (InvontairePage)
        // Only fetch if not already loaded (controller handles caching)
        _invontaireController.fetchInvontaire();
        break;
      case 1: // Articles (GestqrPage)
        _gestqrController.fetchGestqr();
        break;
      case 2: // Upload (ProductPage)
        // ProductController has its own pagination logic
        if (_productController.products.isEmpty) {
          _productController.fetchProducts();
        }
        break;
      case 3: // Users (UserPage)
        _userController.fetchUsers();
        break;
      case 4: // Locations (LemplacementPage)
        print("Fetching lemplacements... from case 4");
        _lemplacementController.fetchLemplacements();
        break;
      case 5: // Pointages (PointagePage)
        _pointageController.fetchPointages();
        break;
      case 6: // Inventaire Filtering
        // Controller will be initialized by GetBuilder in the page
        // and will fetch data in onInit()
        _invontaireFilteringController.fetchInvontaire();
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
