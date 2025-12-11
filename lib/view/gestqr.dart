import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:invontaire_win/controllers/gestqr_controller.dart';
import 'package:invontaire_win/model/gestqr.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:qr_flutter/qr_flutter.dart';

class GestqrPage extends GetView<GestqrController> {
  const GestqrPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD), // Very light grey-blue
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        title: const Text(
          "Étiquettes",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync, color: Colors.white),
            onPressed: () => controller.fetchGestqr(),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: GetBuilder<GestqrController>(
        builder: (controller) {
          return Column(
            children: [
              _buildModernTopBar(context),
              const SizedBox(height: 30),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.filteredList.isEmpty) {
                    return _buildEmptyState();
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      80,
                    ), // Extra padding for FAB
                    itemCount: controller.filteredList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _buildSmartCard(controller.filteredList[index]),
                  );
                }),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildExportAllToExcelFab(context),
          const SizedBox(width: 12),
          _buildPrintAllFab(),
        ],
      ),
    );
  }

  // --- Modern Top Bar Section ---

  Widget _buildModernTopBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColor.primaryColor,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: controller.searchCtrl,
            onChanged: controller.onSearchChanged,
            decoration: InputDecoration(
              hintText: "Rechercher produit, ID...",
              prefixIcon: Icon(Icons.search, color: AppColor.primaryColor),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                onPressed: () {
                  controller.searchCtrl.clear();
                  controller.onSearchChanged('');
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Filter Chips Horizontal Scroll
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                _buildFilterChip(
                  context: context,
                  label: "Date Début",
                  icon: Icons.calendar_today,
                  obsValue: controller.dateFrom,
                  onTap: () => _pickDate(context, true),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  context: context,
                  label: "Date Fin",
                  icon: Icons.event,
                  obsValue: controller.dateTo,
                  onTap: () => _pickDate(context, false),
                ),
                const SizedBox(width: 8),
                _buildDropdownChip(
                  hint: "Emplacement",
                  icon: Icons.location_on_outlined,
                  items:
                      controller.lemplacementController.lemplacements
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.lempNo,
                              child: Text(e.lempNom),
                            ),
                          )
                          .toList()
                        ..add(
                          DropdownMenuItem(value: null, child: Text("Tous")),
                        ),
                  selectedValue: controller.selectedLempNo,
                ),
                const SizedBox(width: 8),
                _buildDropdownChip(
                  hint: "Utilisateur",
                  icon: Icons.person_outline,
                  items:
                      controller.userController.users
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.usrNo,
                              child: Text(e.usrNom),
                            ),
                          )
                          .toList()
                        ..add(
                          DropdownMenuItem(value: null, child: Text("Tous")),
                        ),
                  selectedValue: controller.selectedUsrNo,
                ),
                const SizedBox(width: 8),
                // ID From small input
                _buildSmallIdField(
                  controller: controller.idFromCtrl,
                  hint: 'Order Début',
                  onSearch: () => controller.fetchGestqr(),
                ),
                const SizedBox(width: 8),
                // ID To small input
                _buildSmallIdField(
                  controller: controller.idToCtrl,
                  hint: 'Order Fin',
                  onSearch: () => controller.fetchGestqr(),
                ),
                const SizedBox(width: 8),
                // Reset Button
                Obx(
                  () => controller.hasActiveFilters
                      ? GestureDetector(
                          onTap: controller.resetFilters,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.filter_list_off,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Filter Component Helpers ---

  Widget _buildFilterChip({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Rxn<DateTime> obsValue,
    required VoidCallback onTap,
  }) {
    return Obx(() {
      final isSelected = obsValue.value != null;
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? AppColor.primaryColor : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                isSelected
                    ? "${obsValue.value!.day}/${obsValue.value!.month}"
                    : label,
                style: TextStyle(
                  color: isSelected ? AppColor.primaryColor : Colors.grey,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildDropdownChip({
    required String hint,
    required IconData icon,
    required List<DropdownMenuItem<int?>> items,
    required Rxn<int?> selectedValue,
  }) {
    return Obx(() {
      final isSelected = selectedValue.value != null;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int?>(
            value: selectedValue.value,
            icon: Icon(
              Icons.arrow_drop_down,
              color: isSelected ? AppColor.primaryColor : Colors.grey,
            ),
            dropdownColor: Colors.white,
            hint: Row(
              children: [
                Icon(icon, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  hint,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            style: TextStyle(
              color: AppColor.primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            onChanged: (val) {
              selectedValue.value = val;
              controller.fetchGestqr();
            },
            items: [
              // const DropdownMenuItem(value: null, child: Text("Tous")),
              ...items,
            ],
          ),
        ),
      );
    });
  }

  // --- Main Content Cards ---

  Widget _buildSmartCard(Gestqr item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // QR Code Visual
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: QrImageView(
                data: item.gqrPrdQr ?? "",
                size: 90,
                gapless: true,
              ),
            ),
            const SizedBox(width: 16),
            // Info
            Expanded(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    margin: EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "${item.gqrNo}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${item.gqrPrdNo} / ${item.gqrPrdNom}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _infoBadge(
                            item.gqrLempNom ?? "-",
                            Icons.location_on,
                            Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          _infoBadge(
                            item.gqrUsrNom ?? "-",
                            Icons.person,
                            Colors.blue,
                          ),
                          const SizedBox(width: 8),
                          _infoBadge(
                            DateFormat(
                              'yyyy-MM-dd  HH:mm',
                            ).format(item.gqrDate ?? DateTime.now()),
                            Icons.calendar_today,
                            Colors.green,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Print Action
            IconButton(
              icon: const Icon(Icons.print_rounded, color: Colors.blueGrey),
              onPressed: () => controller.printSingle(item),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoBadge(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "Aucune étiquette trouvée",
            style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  // --- Floating Action Button (Print All) ---

  Widget _buildPrintAllFab() {
    return Obx(() {
      if (controller.filteredList.isEmpty) return const SizedBox.shrink();
      return FloatingActionButton.extended(
        onPressed: controller.printAllFiltered,
        backgroundColor: AppColor.primaryColor,
        icon: const Icon(Icons.print, color: Colors.white),
        label: Text(
          "Imprimer ( ${controller.filteredList.length} ) ",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    });
  }

  Widget _buildExportAllToExcelFab(BuildContext context) {
    return Obx(() {
      if (controller.filteredList.isEmpty) return const SizedBox.shrink();

      return FloatingActionButton.extended(
        onPressed: () => _handleExportToExcel(context),
        backgroundColor: const Color(0xFF0F7A40), // Soft green
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Image.asset('assets/excel.png', width: 30, height: 30),
        ),
        label: Text(
          "Exporter (${controller.filteredList.length})",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      );
    });
  }

  Future<void> _handleExportToExcel(BuildContext context) async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir == null) return;

    final filename = await _showSaveFileDialog(context);
    if (filename == null || filename.isEmpty) return;

    final finalName = filename.toLowerCase().endsWith('.xlsx')
        ? filename
        : '$filename.xlsx';
    final fullPath = '$dir${Platform.pathSeparator}$finalName';

    final path = await controller.exportFilteredToExcel(savePath: fullPath);

    if (path == null) {
      _showErrorSnackBar(context);
      return;
    }

    _showSuccessSnackBar(context, path);
  }

  String _generateDefaultFileName() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    String userPart = '';
    String lempPart = '';

    if (controller.selectedUsrNo.value != null) {
      final user = controller.userController.users.firstWhere(
        (x) => x.usrNo == controller.selectedUsrNo.value,
      );
      userPart = '_${user.usrNom}';
    }

    if (controller.selectedLempNo.value != null) {
      final lemp = controller.lemplacementController.lemplacements.firstWhere(
        (x) => x.lempNo == controller.selectedLempNo.value,
      );
      lempPart = '_${lemp.lempNom}';
    }

    return 'étiquette$userPart${lempPart}_$timestamp.xlsx';
  }

  Future<String?> _showSaveFileDialog(BuildContext context) {
    final defaultName = _generateDefaultFileName();
    final tf = TextEditingController(text: defaultName);

    return showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enregistrer sous'),
        content: TextField(
          controller: tf,
          decoration: const InputDecoration(labelText: 'Nom du fichier'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, tf.text.trim()),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rien à exporter ou erreur lors de l\'exportation Excel'),
      ),
    );
  }

  void _showSuccessSnackBar(BuildContext context, String path) {
    final fileNameOnly = path.split(Platform.pathSeparator).last;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: const Duration(seconds: 6),
        content: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade800,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Export Excel terminé : $fileNameOnly',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              TextButton(
                onPressed: () => _openFile(path),
                child: const Text(
                  'Ouvrir',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              TextButton(
                onPressed: () => _showInFolder(path),
                child: const Text(
                  'Dossier',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openFile(String path) async {
    try {
      if (Platform.isWindows) {
        await Process.run('cmd', ['/c', 'start', '', path]);
      } else if (Platform.isMacOS) {
        await Process.run('open', [path]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [path]);
      }
    } catch (e) {
      print('Open file error: $e');
    }
  }

  Future<void> _showInFolder(String path) async {
    try {
      if (Platform.isWindows) {
        final windowsPath = path.replaceAll('/', '\\');
        await Process.run('explorer', ['/select,$windowsPath']);
      } else if (Platform.isMacOS) {
        await Process.run('open', ['-R', path]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [Directory(path).parent.path]);
      }
    } catch (e) {
      print('Show in folder error: $e');
    }
  }

  Widget _buildSmallIdField({
    required TextEditingController controller,
    required String hint,
    required VoidCallback onSearch,
  }) {
    return Container(
      width: 120,
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(12),
        ],
        style: TextStyle(color: AppColor.primaryColor),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 12),
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        onChanged: (_) => onSearch(),
      ),
    );
  }

  // --- Helper Logic ---

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final initial = isStart
        ? controller.dateFrom.value
        : controller.dateTo.value;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: isStart
          ? DateTime(2020)
          : controller.dateFrom.value ?? DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      if (isStart) {
        controller.dateFrom.value = picked;
      } else {
        controller.dateTo.value = picked;
      }
      controller.fetchGestqr();
    }
  }
}
