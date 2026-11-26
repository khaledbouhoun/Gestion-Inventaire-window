import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/model/lemplacement.dart';
import 'package:invontaire_win/model/user.dart';
import 'package:invontaire_win/model/pointage.dart';
import 'package:invontaire_win/controllers/lemplacement_controller.dart';
import 'package:invontaire_win/controllers/pointage_controller.dart';
import 'package:invontaire_win/functions/app_snackbar.dart';

class UserController extends GetxController {
  final Crud crud = Get.find<Crud>();

  // State
  final users = <User>[].obs;
  final isLoading = false.obs;
  final isLoadingModification = false.obs;
  final selectedLemplacement = Rx<Lemplacement?>(null);
  final selectedPointage = Rx<Pointage?>(null);
  final currentUser = Rx<User?>(null);

  // Form controllers
  final nameController = TextEditingController();
  final passwordController = TextEditingController();

  // Cache management
  DateTime? _lastFetchTime;
  static const Duration _cacheDuration = Duration(minutes: 5);

  // Lazy getters for controllers to avoid duplicate initialization
  LemplacementController get lemplacementController =>
      Get.find<LemplacementController>();
  PointageController get pointageController => Get.find<PointageController>();

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  @override
  void onClose() {
    nameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  // API Calls
  Future<void> fetchUsers({bool forceRefresh = false}) async {
    // Check if we have cached data and it's still valid
    if (!forceRefresh &&
        users.isNotEmpty &&
        _lastFetchTime != null &&
        DateTime.now().difference(_lastFetchTime!) < _cacheDuration) {
      print("✅ Using cached users: ${users.length} items");
      return;
    }

    try {
      isLoading.value = true;
      final response = await crud.get("${AppLink.user}/");

      if (response.statusCode == 200) {
        final List list = response.body;
        users.value = list.map((e) => User.fromJson(e)).toList();
        _lastFetchTime = DateTime.now();
      } else {
        _showError("Échec du chargement");
      }
    } catch (e) {
      _showError("Erreur: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createUser() async {
    if (_validateForm() == false) return;

    try {
      isLoadingModification.value = true;
      print("Creating user with lemp: ${selectedLemplacement.value?.lempNo}");
      final response = await crud.post("${AppLink.user}/register", {
        "usr_nom": nameController.text.trim(),
        "usr_pas": passwordController.text.trim(),
        "usr_pntg": selectedPointage.value?.pntgNo,
        "usr_lemp": selectedLemplacement.value!.lempNo!,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchUsers(forceRefresh: true);
        clearForm();
      } else {
        _showError("Échec: ${response.statusCode}");
      }
    } catch (e) {
      _showError("Erreur: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  Future<void> updateUser(int userId) async {
    if (_validateForm() == false) return;

    try {
      isLoadingModification.value = true;
      print(
        "Updating user $userId with lemp: ${selectedLemplacement.value?.lempNo} usr_pas: ${passwordController.text.isEmpty ? 'not changing' : 'changing'}",
      );
      print(
        "data send : usr_no $userId usr_nom ${nameController.text.trim()} usr_pas ${passwordController.text.trim()} usr_pntg ${selectedPointage.value?.pntgNo} usr_lemp ${selectedLemplacement.value!.lempNo!}",
      );
      final response = await crud.post("${AppLink.user}/update", {
        "usr_no": userId,
        "usr_nom": nameController.text.trim(),
        "usr_pas": passwordController.text.trim(),
        "usr_pntg": selectedPointage.value?.pntgNo,
        "usr_lemp": selectedLemplacement.value!.lempNo!,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchUsers(forceRefresh: true);
        clearForm();
        isLoading.value = false;
      } else {
        _showError("Échec: ${response.statusCode}");
      }
    } catch (e) {
      _showError("Erreur: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  Future<void> deleteUser(int userId) async {
    try {
      isLoadingModification.value = true;

      // Uses DELETE /api/user/{id} — make sure this route exists in the backend
      // For now we do NOT have a delete user route, so just show not implemented
      _showError("Suppression non implémentée côté serveur.");

      // TODO: When backend adds DELETE /api/user/{id}, use:
      // final response = await crud.delete("${AppLink.user}/$userId");
      // if (response.statusCode == 200) {
      //   await fetchUsers(forceRefresh: true);
      // }
    } catch (e) {
      _showError("Erreur: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  Future<void> login() async {
    if (_validateForm() == false) return;

    try {
      isLoadingModification.value = true;
      final response = await crud.post("${AppLink.user}/login", {
        "usr_nom": nameController.text.trim(),
        "usr_pas": passwordController.text.trim(),
      });

      if (response.statusCode == 200) {
        currentUser.value = User.fromJson(response.body);
      } else {
        _showError("Identifiants invalides");
      }
    } catch (e) {
      _showError("Erreur: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoadingModification.value = true;
      await crud.post("${AppLink.user}/logout", {});
      currentUser.value = null;
    } catch (e) {
      _showError("Erreur: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  // Helpers
  void fillForm(User user) {
    nameController.text = user.usrNom;
    passwordController.clear();
    selectedPointage.value = pointageController.pointages.firstWhereOrNull(
      (pntg) => pntg.pntgNo == user.usrPntg,
    );
    selectedLemplacement.value = lemplacementController.lemplacements
        .firstWhereOrNull((loc) => loc.lempNo == user.usrLemp);
  }

  void clearForm() {
    nameController.clear();
    passwordController.clear();
    selectedPointage.value = null;
    selectedLemplacement.value = null;
  }

  String getLemplacementName(int? lempNo) {
    if (lempNo == null) return 'Aucun';
    final lemp = lemplacementController.lemplacements.firstWhereOrNull(
      (item) => item.lempNo == lempNo,
    );
    return lemp?.lempNom ?? 'Aucun';
  }

  String getPointageName(int? pntgNo) {
    if (pntgNo == null) return 'Aucun';
    final pntg = pointageController.pointages.firstWhereOrNull(
      (item) => item.pntgNo == pntgNo,
    );
    return pntg?.pntgNom ?? 'Aucun';
  }

  bool? _validateForm() {
    if (nameController.text.trim().isEmpty) {
      return false;
    }

    if (selectedPointage.value == null) {
      return false;
    }

    if (selectedLemplacement.value == null) {
      return false;
    }

    return true;
  }

  void _showError(String msg) =>
      showAppSnackbar("Erreur", msg, backgroundColor: Colors.red.shade100);
}
