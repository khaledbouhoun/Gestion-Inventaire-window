import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/model/product.dart';
import 'package:invontaire_win/model/productimport.dart';

class UploadController extends GetxController {
  // Observable state variables
  final Crud crud = Get.find<Crud>();

  final Rx<String?> selectedFilePath = Rx<String?>(null);
  final RxString selectedFileName = ''.obs;
  final RxBool isLoading = RxBool(false);
  final RxString statusMessage = ''.obs;
  final RxList<Reason> reasons = <Reason>[].obs;
  final RxList<Reason> filteredReasons = <Reason>[].obs;

  /// Select an Excel or CSV file using file picker
  Future<void> selectFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'csv'],
        dialogTitle: 'Select Excel or CSV file',
      );

      if (result != null && result.files.single.path != null) {
        selectedFilePath.value = result.files.single.path;
        selectedFileName.value = result.files.single.name;
        statusMessage.value = 'File selected: ${result.files.single.name}';
        // Clear previous results
        reasons.clear();
      }
    } catch (e) {
      _showError('Error selecting file: $e');
    }
  }

  void filterReasons(String status) {
    if (status == 'all') {
      filteredReasons.value = reasons;
    } else {
      filteredReasons.value = reasons.where((e) => e.status == status).toList();
    }
  }

  /// Handle dropped file from drag and drop
  void handleDroppedFile(String filePath) {
    final fileName = filePath.split(RegExp(r'[/\\]')).last;
    final extension = fileName.split('.').last.toLowerCase();

    if (extension == 'csv') {
      selectedFilePath.value = filePath;
      selectedFileName.value = fileName;
      statusMessage.value = 'File dropped: $fileName';

      reasons.clear();
    } else {
      _showError('Invalid file type. Please select .xlsx or .csv files only.');
    }
  }

  /// Show error message
  void _showError(String message) {
    statusMessage.value = message;
    // Only show snackbar if there's a navigation context available
    if (Get.isDialogOpen == false && Get.context != null) {
      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    }
  }

  /// Clear all data and reset state
  void clearAll() {
    selectedFilePath.value = null;
    selectedFileName.value = '';
    reasons.clear();
    statusMessage.value = '';
  }

  Future<List<Product>> getProducts() async {
    try {
      final response = await crud.get(AppLink.products);

      if (response.statusCode == 200) {
        return (response.body as List<dynamic>)
            .map((json) => Product.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  /// Import a single product to the API
  /// Returns an ImportResult with success status and message
  Future<void> import() async {
    try {
      reasons.clear();
      statusMessage.value = 'Importing product...';
      isLoading.value = true;
      // Ensure we have a selected file before attempting import
      final path = selectedFilePath.value;
      if (path == null) {
        _showError('No file selected for import');
        return;
      }

      var response = await crud.import(AppLink.importProducts, File(path));

      final statusCode = response.statusCode;
      if (statusCode == null) {
        _showError('Import failed: No response status code');
        return;
      }

      // Handle redirects (3xx status codes)
      if (statusCode >= 300 && statusCode < 400) {
        _showError(
          'Import request was redirected (HTTP $statusCode). Check your API endpoint.',
        );
        statusMessage.value = 'Import failed: Server redirected the request';
        return;
      }

      if (statusCode == 201) {
        // Check if response body is actually JSON before parsing
        if (response.body is Map && response.body.containsKey('data')) {
          reasons.value = (response.body['data'] as List<dynamic>)
              .map((json) => Reason.fromJson(json))
              .toList();
          filterReasons('all');
          statusMessage.value = 'Import successful';
        } else {
          _showError('Import returned invalid response format');
        }
        print("Import successful");
      } else if (statusCode >= 400) {
        _showError('Import failed: HTTP $statusCode');
        statusMessage.value = 'Import failed with status $statusCode';
        print("Import failed with status: $statusCode");
      } else {
        _showError('Import returned unexpected status: $statusCode');
      }
    } catch (e) {
      print("Error: $e");
      final errorMessage = 'Import error: $e';
      statusMessage.value = errorMessage;
      _showError(errorMessage);
    } finally {
      isLoading.value = false;
    }
  }
}
