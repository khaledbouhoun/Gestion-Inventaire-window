import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/model/pointage.dart';

class PointageController extends GetxController {
  // Observable state variables
  final Crud crud = Get.find<Crud>();

  final RxList<Pointage> pointages = <Pointage>[].obs;
  final RxBool isLoading = RxBool(false);
  final RxBool isLoadingModification = RxBool(false);
  final RxString searchQuery = ''.obs;
  final Rx<Pointage?> selectedPointage = Rx<Pointage?>(null);

  // Form controller
  late TextEditingController pointageNameController;

  // Pagination
  final RxInt currentPage = 1.obs;
  final RxInt itemsPerPage = 10.obs;

  // Cache management
  DateTime? _lastFetchTime;
  static const Duration _cacheDuration = Duration(minutes: 5);

  @override
  void onInit() {
    super.onInit();
    pointageNameController = TextEditingController();
    fetchPointages();
  }

  @override
  void onClose() {
    pointageNameController.dispose();
    super.onClose();
  }

  /// Fetch all pointages from API with caching
  Future<void> fetchPointages({bool forceRefresh = false}) async {
    // Check if we have cached data and it's still valid
    if (!forceRefresh &&
        pointages.isNotEmpty &&
        _lastFetchTime != null &&
        DateTime.now().difference(_lastFetchTime!) < _cacheDuration) {
      print("✅ Using cached pointages: ${pointages.length} items");
      return;
    }

    print("🔄 Fetching pointages...");
    try {
      isLoading.value = true;
      final response = await crud.get(AppLink.pointages);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = response.body;
        pointages.value = jsonData
            .map((json) => Pointage.fromJson(json))
            .toList();
        _lastFetchTime = DateTime.now();
        print("✅ Pointages fetched successfully: ${pointages.length} items");
      } else {
        _showError('Failed to fetch pointages: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error fetching pointages: $e');
      print("❌ Error: $e");
    } finally {
      isLoading.value = false;
      update();
    }
  }

  /// Create a new pointage
  Future<void> createPointage() async {
    final name = pointageNameController.text.trim();

    if (name.isEmpty) {
      _showError('Please enter a pointage name');
      return;
    }

    try {
      isLoadingModification.value = true;
      final response = await crud.post(AppLink.pointages, {'pntg_nom': name});

      if (response.statusCode == 201 || response.statusCode == 200) {
        final newPointage = Pointage.fromJson(
          response.body['data'] ?? response.body,
        );
        pointages.add(newPointage);
        _lastFetchTime = DateTime.now(); // Update cache time
        pointageNameController.clear();
        selectedPointage.value = null;

        print("✅ Pointage created: $name");
      } else {
        _showError('Failed to create pointage: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error creating pointage: $e');
      print("❌ Error: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  /// Update an existing pointage
  Future<void> updatePointage(int id) async {
    final name = pointageNameController.text.trim();

    if (name.isEmpty) {
      _showError('Please enter a pointage name');
      return;
    }

    try {
      isLoadingModification.value = true;
      final response = await crud.post('${AppLink.pointages}/$id', {
        'pntg_nom': name,
      });

      if (response.statusCode == 200) {
        final updatedPointage = Pointage.fromJson(
          response.body['data'] ?? response.body,
        );
        final index = pointages.indexWhere((item) => item.pntgNo == id);

        if (index != -1) {
          pointages[index] = updatedPointage;
          pointages.refresh();
        }

        _lastFetchTime = DateTime.now(); // Update cache time
        pointageNameController.clear();
        selectedPointage.value = null;

        print("✅ Pointage updated: ID $id");

        // Show success notification with a delay to ensure dialog is closed and overlay is ready
      } else {
        _showError('Failed to update pointage: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error updating pointage: $e');
      print("❌ Error: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  /// Delete a pointage
  Future<void> deletePointage(int id) async {
    try {
      isLoadingModification.value = true;
      final response = await crud.delete('${AppLink.pointages}/$id');

      if (response.statusCode == 200) {
        pointages.removeWhere((item) => item.pntgNo == id);
        _lastFetchTime = DateTime.now(); // Update cache time
        selectedPointage.value = null;

        print("✅ Pointage deleted: ID $id");
      } else {
        _showError('Failed to delete pointage: ${response.statusCode}');
      }
    } catch (e) {
      _showError('Error deleting pointage: $e');
      print("❌ Error: $e");
    } finally {
      isLoadingModification.value = false;
    }
  }

  /// Edit a pointage
  void editPointage(Pointage pointage) {
    selectedPointage.value = pointage;
    pointageNameController.text = pointage.pntgNom;
  }

  /// Clear form
  void clearForm() {
    pointageNameController.clear();
    selectedPointage.value = null;
  }

  /// Filter pointages based on search query
  List<Pointage> get filteredPointages {
    if (searchQuery.isEmpty) {
      return pointages;
    }
    return pointages
        .where(
          (item) => item.pntgNom.toLowerCase().contains(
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
