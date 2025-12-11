import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/model/lemplacement.dart';

class LemplacementController extends GetxController {
  // Observable state variables
  final Crud crud = Get.find<Crud>();

  final RxList<Lemplacement> lemplacements = <Lemplacement>[].obs;
  final RxBool isLoading = RxBool(false);
  final RxBool isLoadingModification = RxBool(false);
  final RxString searchQuery = ''.obs;
  final Rx<Lemplacement?> selectedLemplacement = Rx<Lemplacement?>(null);

  // Form controller
  late TextEditingController lemplacementNameController;

  // Pagination
  final RxInt currentPage = 1.obs;
  final RxInt itemsPerPage = 10.obs;

  // Cache management
  DateTime? _lastFetchTime;
  static const Duration _cacheDuration = Duration(minutes: 5);

  @override
  void onInit() {
    super.onInit();
    lemplacementNameController = TextEditingController();
    print("Fetching lemplacements... init ");

    fetchLemplacements();
  }

  @override
  void onClose() {
    lemplacementNameController.dispose();
    super.onClose();
  }

  /// Fetch all lemplacements from API with caching
  Future<void> fetchLemplacements({bool forceRefresh = false}) async {
    // Check if we have cached data and it's still valid
    if (!forceRefresh &&
        lemplacements.isNotEmpty &&
        _lastFetchTime != null &&
        DateTime.now().difference(_lastFetchTime!) < _cacheDuration) {
      print("✅ Using cached lemplacements: ${lemplacements.length} items");
      return;
    }

    print("🔄 Fetching lemplacements...");
    try {
      isLoading.value = true;
      final response = await crud.get(AppLink.lemplacements);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = response.body;
        lemplacements.value = jsonData
            .map((json) => Lemplacement.fromJson(json))
            .toList();
        _lastFetchTime = DateTime.now();
        print(
          "✅ Lemplacements fetched successfully: ${lemplacements.length} items",
        );
      } else {
        _showError('Failed to fetch lemplacements: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error fetching lemplacements: $e');
      print("❌ Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Create a new lemplacement
  Future<void> createLemplacement() async {
    final name = lemplacementNameController.text.trim();

    if (name.isEmpty) {
      _showError('Please enter a location name');
      return;
    }

    try {
      isLoadingModification.value = true;
      final response = await crud.post(AppLink.lemplacements, {
        'lemp_nom': name,
      });

      if (response.statusCode == 201 || response.statusCode == 200) {
        final newLemplacement = Lemplacement.fromJson(
          response.body['data'] ?? response.body,
        );
        lemplacements.add(newLemplacement);
        _lastFetchTime = DateTime.now(); // Update cache time
        lemplacementNameController.clear();
        selectedLemplacement.value = null;

        print("✅ Location created: $name");
      } else {
        _showError('Failed to create location: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error creating location: $e');
      print("❌ Error: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  /// Update an existing lemplacement
  Future<void> updateLemplacement(int id) async {
    final name = lemplacementNameController.text.trim();

    if (name.isEmpty) {
      _showError('Please enter a location name');
      return;
    }

    try {
      isLoadingModification.value = true;
      final response = await crud.post('${AppLink.lemplacements}/$id', {
        'lemp_nom': name,
      });

      if (response.statusCode == 200) {
        final updatedLemplacement = Lemplacement.fromJson(
          response.body['data'] ?? response.body,
        );
        final index = lemplacements.indexWhere((item) => item.lempNo == id);

        if (index != -1) {
          lemplacements[index] = updatedLemplacement;
          lemplacements.refresh();
        }

        _lastFetchTime = DateTime.now(); // Update cache time
        lemplacementNameController.clear();
        selectedLemplacement.value = null;

        print("✅ Location updated: ID $id");

        // Show success notification with a delay to ensure dialog is closed and overlay is ready
      } else {
        _showError('Failed to update location: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error updating location: $e');
      print("❌ Error: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  /// Delete a lemplacement
  Future<void> deleteLemplacement(int id) async {
    try {
      isLoadingModification.value = true;
      final response = await crud.delete('${AppLink.lemplacements}/$id');

      if (response.statusCode == 200) {
        lemplacements.removeWhere((item) => item.lempNo == id);
        _lastFetchTime = DateTime.now(); // Update cache time
        selectedLemplacement.value = null;

        print("✅ Location deleted: ID $id");
      } else {
        _showError('Failed to delete location: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error deleting location: $e');
      print("❌ Error: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  /// Edit a lemplacement
  void editLemplacement(Lemplacement lemplacement) {
    selectedLemplacement.value = lemplacement;
    lemplacementNameController.text = lemplacement.lempNom;
  }

  /// Clear form
  void clearForm() {
    lemplacementNameController.clear();
    selectedLemplacement.value = null;
  }

  /// Filter lemplacements based on search query
  List<Lemplacement> get filteredLemplacements {
    if (searchQuery.isEmpty) {
      return lemplacements;
    }
    return lemplacements
        .where(
          (item) => item.lempNom.toLowerCase().contains(
            searchQuery.value.toLowerCase(),
          ),
        )
        .toList();
  }

  // /// Show success message
  // void _showSuccess(String message) {
  //   try {
  //     // Only show snackbar if we have a navigator/context available
  //     if (Get.isOverlaysClosed == false || Get.context != null) {
  //       Get.snackbar('✅ Success', message, snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 3));
  //     } else {
  //       print('✅ Success: $message');
  //     }
  //   } catch (e) {
  //     print('Could not show snackbar: $e');
  //   }
  // }

  /// Show error message
  void _showError(String message) {
    try {
      // Only show snackbar if we have a navigator/context available
      if (Get.isOverlaysClosed == false || Get.context != null) {
        Get.snackbar(
          '❌ Error',
          message,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 4),
        );
      } else {
        print('❌ Error: $message');
      }
    } catch (e) {
      print('Could not show error snackbar: $e');
    }
  }
}
