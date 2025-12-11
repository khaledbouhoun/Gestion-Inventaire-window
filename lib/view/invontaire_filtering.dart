import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:invontaire_win/controllers/invontaire_filtering_controller.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/model/invontaire.dart';
import 'package:invontaire_win/model/invontairefiltering.dart';

class InvontaireFilteringPage extends GetView<InvontaireFilteringController> {
  const InvontaireFilteringPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      floatingActionButton: _buildExportAllToExcelFab(context),
      body: GetBuilder<InvontaireFilteringController>(
        builder: (controller) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _buildModernTopBar(context, controller),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
                sliver: Obx(() {
                  if (controller.isLoading.value) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColor.primaryColor.withOpacity(
                                      0.2,
                                    ),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColor.primaryColor,
                                ),
                                strokeWidth: 3,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Chargement...',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (controller.filteredListFiltering.isEmpty) {
                    return SliverFillRemaining(child: _buildEmptyState());
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildPremiumCard(
                          controller.filteredListFiltering[index],
                          index,
                        ),
                      );
                    }, childCount: controller.filteredListFiltering.length),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- App Bar ---
  Widget _buildModernTopBar(
    BuildContext context,
    InvontaireFilteringController controller,
  ) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        decoration: BoxDecoration(
          color: AppColor.primaryColor,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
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
                    hint: "Statuts",
                    icon: Icons.location_on_outlined,
                    items:
                        controller.statusList
                            .map(
                              (e) => DropdownMenuItem(
                                value: e.id,
                                child: Text(
                                  e.name,
                                  style: TextStyle(color: e.color),
                                ),
                              ),
                            )
                            .toList()
                          ..add(
                            DropdownMenuItem(value: null, child: Text("Tous")),
                          ),
                    selectedValue: controller.selectedStatus,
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
      ),
    );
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
              controller.fetchInvontaire();
            },
            items: items,
          ),
        ),
      );
    });
  }

  // --- Search and Filters Section ---
  Widget _buildSearchAndFilters(
    BuildContext context,
    InvontaireFilteringController controller,
  ) {
    return Obx(
      () => Container(
        margin: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          children: [
            // Glassmorphic Search Bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: controller.searchCtrl,
                onChanged: controller.onSearchChanged,
                style: const TextStyle(fontSize: 15),
                decoration: InputDecoration(
                  hintText: "Rechercher un produit, ID...",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  prefixIcon: Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColor.primaryColor.withOpacity(0.8),
                          AppColor.primaryColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.search_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  suffixIcon: controller.searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear_rounded,
                            color: Colors.grey.shade400,
                            size: 20,
                          ),
                          onPressed: () {
                            controller.searchCtrl.clear();
                            controller.onSearchChanged('');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  _buildModernDropdownChip(
                    hint: "Emplacement",
                    icon: Icons.location_on_rounded,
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
                            const DropdownMenuItem(
                              value: null,
                              child: Text("Tous"),
                            ),
                          ),
                    selectedValue: controller.selectedLempNo,
                  ),
                  const SizedBox(width: 12),
                  // Reset Button
                  Obx(
                    () => controller.hasActiveFilters
                        ? _buildResetButton(controller)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Modern Dropdown Chip ---
  Widget _buildModernDropdownChip({
    required String hint,
    required IconData icon,
    required List<DropdownMenuItem<int?>> items,
    required Rxn<int?> selectedValue,
  }) {
    return Obx(() {
      final isSelected = selectedValue.value != null;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppColor.primaryColor.withOpacity(0.9),
                    AppColor.primaryColor,
                  ],
                )
              : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade200,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColor.primaryColor.withOpacity(0.3)
                  : Colors.black.withOpacity(0.05),
              blurRadius: isSelected ? 12 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int?>(
            value: selectedValue.value,
            icon: Icon(
              Icons.arrow_drop_down_rounded,
              color: isSelected ? Colors.white : AppColor.primaryColor,
              size: 24,
            ),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(16),
            hint: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text(
                  hint,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            selectedItemBuilder: (context) {
              return items.map((item) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      item.child.toString().replaceAll(
                        RegExp(r'Text\("|"\)'),
                        '',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                );
              }).toList();
            },
            style: TextStyle(
              color: AppColor.primaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            onChanged: (val) {
              selectedValue.value = val;
              controller.fetchInvontaire();
            },
            items: items,
          ),
        ),
      );
    });
  }

  // --- Reset Button ---
  Widget _buildResetButton(InvontaireFilteringController controller) {
    return GestureDetector(
      onTap: controller.resetFilters,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFEF4444).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.filter_list_off_rounded, color: Colors.white, size: 18),
            SizedBox(width: 6),
            Text(
              'Réinitialiser',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Premium Card Design ---
  Widget _buildPremiumCard(InvontaireFiltering item, int index) {
    // Calculate difference color
    final diff = item.invFelDiff ?? 0;
    final diffColor = diff == 0 ? Colors.green : Colors.red;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: AppColor.primaryColor.withOpacity(0.05),
        ),
        child: Semantics(
          excludeSemantics: true,
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColor.primaryColor.withOpacity(0.8),
                    AppColor.primaryColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColor.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.inventory_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),

            title: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    '# ${item.invFelPrdNo!} / ${item.invFelPrdNom!}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 14, 15, 17),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                _buildMetricBadge(
                  'P1',
                  item.invFelP1?.toStringAsFixed(
                        item.invFelP1! % 1 == 0 ? 0 : 2,
                      ) ??
                      '--',
                  item.invFelP1 == null ? Colors.grey : Color(0xFF3B82F6),
                ),
                _buildMetricBadge(
                  'P2',
                  item.invFelP2?.toStringAsFixed(
                        item.invFelP2! % 1 == 0 ? 0 : 2,
                      ) ??
                      '--',
                  item.invFelP2 == null ? Colors.grey : const Color(0xFF8B5CF6),
                ),
                _buildMetricBadge(
                  'Diff',
                  item.invFelDiff?.toStringAsFixed(
                        item.invFelDiff! % 1 == 0 ? 0 : 2,
                      ) ??
                      '--',
                  item.invFelDiff == null ? Colors.grey : diffColor,
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppColor.primaryColor,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.invFelLempNom ?? '0',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColor.primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            children: [
              const Divider(height: 24, thickness: 1),
              // Horizontal layout for P1 and P2
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // P1 List
                  if (item.invFelListInvP1!.isNotEmpty)
                    Expanded(
                      child: _buildPointageSection(
                        'Pointage 1',
                        item.invFelListInvP1!,
                        const Color(0xFF3B82F6),
                        Icons.looks_one_rounded,
                      ),
                    ),
                  if (item.invFelListInvP1!.isNotEmpty &&
                      item.invFelListInvP2!.isNotEmpty)
                    const SizedBox(width: 16),
                  // P2 List
                  if (item.invFelListInvP2!.isNotEmpty)
                    Expanded(
                      child: _buildPointageSection(
                        'Pointage 2',
                        item.invFelListInvP2!,
                        const Color(0xFF8B5CF6),
                        Icons.looks_two_rounded,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Metric Badge ---
  Widget _buildMetricBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // --- Pointage Section ---
  Widget _buildPointageSection(
    String title,
    List<Invontaire> items,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.person_rounded, size: 16, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.invUsrNom ?? 'Utilisateur inconnu',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e.invDate != null
                                ? DateFormat(
                                    'dd-MMM-yyyy   HH:mm',
                                  ).format(e.invDate!)
                                : '',
                            style: TextStyle(
                              fontSize: 12,
                              color: const Color.fromARGB(255, 1, 182, 7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${e.invQte}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Empty State ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 80,
              color: Colors.grey.shade300,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Aucun inventaire trouvé",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Essayez de modifier vos filtres",
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  void showErrorSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rien à exporter ou erreur lors de l\'exportation Excel'),
      ),
    );
  }

  void showSuccessSnackBar(BuildContext context, String path) {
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
                onPressed: () => openFile(path),
                child: const Text(
                  'Ouvrir',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              TextButton(
                onPressed: () => showInFolder(path),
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

  Future<void> openFile(String path) async {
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

  Future<void> showInFolder(String path) async {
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

  Widget _buildExportAllToExcelFab(BuildContext context) {
    return Obx(() {
      if (controller.filteredListFiltering.isEmpty)
        return const SizedBox.shrink();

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
          "Exporter (${controller.filteredListFiltering.length})",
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
    String lempPart = '';

    if (controller.selectedLempNo.value != null) {
      final lemp = controller.lemplacementController.lemplacements.firstWhere(
        (x) => x.lempNo == controller.selectedLempNo.value,
      );
      lempPart = '_${lemp.lempNom}';
    }

    return 'etat inventaire${lempPart}_$timestamp.xlsx';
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
}
