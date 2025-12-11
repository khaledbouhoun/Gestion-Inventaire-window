// // ==================== pubspec.yaml ====================
// // Add these dependencies to your pubspec.yaml:
// /*
// dependencies:
//   flutter:
//     sdk: flutter
//   get: ^4.6.6
//   http: ^1.1.0
//   file_picker: ^6.1.1
//   excel: ^4.0.3
//   csv: ^6.0.0
//   desktop_drop: ^0.4.4

// dev_dependencies:
//   flutter_test:
//     sdk: flutter
//   flutter_lints: ^3.0.0
// */
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'dart:io';
// import 'package:excel/excel.dart';
// import 'package:csv/csv.dart';
// import 'package:get/get.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// // import 'package:get/get.dart';
// import 'package:desktop_drop/desktop_drop.dart';
// // import 'package:flutter/material.dart';
// // import 'package:get/get.dart';

// // ==================== models/product.dart ====================
// /// Product model representing a product item


// // ==================== models/import_result.dart ====================
// /// Result of a single product import operation


// // ==================== services/api_service.dart ====================

// /// Service for handling API communication with Laravel backend
// class ApiService {
//   // Update this with your Laravel API base URL
//   static const String baseUrl = 'http://localhost:8000/api';

//   /// Fetch all products from the API
//   /// Returns a list of Product objects
//   Future<List<Product>> getProducts() async {
//     try {
//       final response = await http.get(Uri.parse('$baseUrl/products'), headers: {'Content-Type': 'application/json'});

//       if (response.statusCode == 200) {
//         final List<dynamic> data = json.decode(response.body);
//         return data.map((json) => Product.fromJson(json)).toList();
//       } else {
//         throw Exception('Failed to load products: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Error fetching products: $e');
//     }
//   }

//   /// Import a single product to the API
//   /// Returns an ImportResult with success status and message
//   Future<ImportResult> importProduct(Product product) async {
//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/products/import'),
//         headers: {'Content-Type': 'application/json'},
//         body: json.encode(product.toJson()),
//       );

//       final responseData = json.decode(response.body);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         return ImportResult(product: product, success: true, message: responseData['message'] ?? 'Product imported successfully');
//       } else {
//         return ImportResult(product: product, success: false, message: responseData['message'] ?? responseData['error'] ?? 'Import failed');
//       }
//     } catch (e) {
//       return ImportResult(product: product, success: false, message: 'Network error: $e');
//     }
//   }
// }

// // ==================== services/excel_service.dart ====================

// /// Service for reading Excel and CSV files
// class ExcelService {
//   /// Read products from Excel (.xlsx) or CSV file
//   /// Returns a list of Product objects parsed from the file
//   Future<List<Product>> readFile(String filePath) async {
//     final file = File(filePath);
//     final extension = filePath.split('.').last.toLowerCase();

//     if (extension == 'xlsx') {
//       return _readExcelFile(file);
//     } else if (extension == 'csv') {
//       return _readCsvFile(file);
//     } else {
//       throw Exception('Unsupported file format: $extension');
//     }
//   }

//   /// Read Excel file and parse products
//   Future<List<Product>> _readExcelFile(File file) async {
//     try {
//       final bytes = await file.readAsBytes();
//       final excel = Excel.decodeBytes(bytes);
//       final List<Product> products = [];

//       for (var table in excel.tables.keys) {
//         final sheet = excel.tables[table];
//         if (sheet == null) continue;

//         // Skip header row (index 0), start from row 1
//         for (var i = 1; i < sheet.maxRows; i++) {
//           final row = sheet.rows[i];

//           // Ensure row has at least 2 columns
//           if (row.length >= 2) {
//             final prdNo = row[0]?.value?.toString() ?? '';
//             final prdNom = row[1]?.value?.toString() ?? '';

//             // Only add if both fields are not empty
//             if (prdNo.isNotEmpty && prdNom.isNotEmpty) {
//               products.add(Product(prdNo: prdNo.trim(), prdNom: prdNom.trim()));
//             }
//           }
//         }
//       }

//       return products;
//     } catch (e) {
//       throw Exception('Error reading Excel file: $e');
//     }
//   }

//   /// Read CSV file and parse products
//   Future<List<Product>> _readCsvFile(File file) async {
//     try {
//       final input = await file.readAsString();
//       final rows = const CsvToListConverter().convert(input);
//       final List<Product> products = [];

//       // Skip header row (index 0), start from row 1
//       for (var i = 1; i < rows.length; i++) {
//         final row = rows[i];

//         // Ensure row has at least 2 columns
//         if (row.length >= 2) {
//           final prdNo = row[0]?.toString() ?? '';
//           final prdNom = row[1]?.toString() ?? '';

//           // Only add if both fields are not empty
//           if (prdNo.isNotEmpty && prdNom.isNotEmpty) {
//             products.add(Product(prdNo: prdNo.trim(), prdNom: prdNom.trim()));
//           }
//         }
//       }

//       return products;
//     } catch (e) {
//       throw Exception('Error reading CSV file: $e');
//     }
//   }
// }

// // ==================== controllers/home_controller.dart ====================

// /// Controller for managing home page state and business logic

// // ==================== views/home_page.dart ====================

// /// Home page view for the Excel import application

// // ==================== main.dart ====================

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       title: 'Product Import Manager',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2196F3)),
//         useMaterial3: true,
//         fontFamily: 'Roboto',
//       ),
//       home: const HomePage(),
//     );
//   }
// }

// // ==================== EXAMPLE EXCEL DATA ====================
// /*
// Excel/CSV file should have this structure:

// Row 1 (Header):
// prd_no | prd_nom

// Row 2+:
// P001 | Product One
// P002 | Product Two
// P003 | Product Three

// The first column (prd_no) is the product number/ID
// The second column (prd_nom) is the product name

// Example CSV content:
// prd_no,prd_nom
// P001,Laptop Dell XPS 15
// P002,Mouse Logitech MX Master
// P003,Keyboard Mechanical RGB

// Example Excel file should have headers in row 1 and data starting from row 2.
// */
