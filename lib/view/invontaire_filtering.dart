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
      body: Column(
        children: [
          _buildModernTopBar(context, controller),
          const SizedBox(height: 50),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColor.primaryColor,
                    ),
                    strokeWidth: 3,
                  ),
                );
              }
              if (controller.filteredListFiltering.isEmpty) {
                return _buildEmptyState();
              }
              return ListView.builder(
                itemCount: controller.filteredListFiltering.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildPremiumCard(
                      controller.filteredListFiltering[index],
                      index,
                    ),
                  );
                },
              );
            }),
          ),
        ],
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
              controller.fetchFilteringInvontaire(reset: false);
            },
            items: items,
          ),
        ),
      );
    });
  }

  Widget _buildPremiumCard(InvontaireFiltering item, int index) {
    return InventoryCard(item: item, index: index);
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

class InventoryCard extends StatefulWidget {
  final InvontaireFiltering item;
  final int index;
  const InventoryCard({super.key, required this.item, required this.index});

  @override
  State<InventoryCard> createState() => _InventoryCardState();
}

class _InventoryCardState extends State<InventoryCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _iconTurns;
  late Animation<double> _heightFactor;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _iconTurns = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _heightFactor = _controller.view;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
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
        child: Column(
          children: [
            InkWell(
              onTap: _handleTap,
              borderRadius: BorderRadius.circular(20), // Match container radius
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    // Leading
                    Container(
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
                    const SizedBox(
                      width: 16,
                    ), // Gap between leading and content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Row(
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
                                item.invFelP1 == null
                                    ? Colors.grey
                                    : Color(0xFF3B82F6),
                              ),
                              _buildMetricBadge(
                                'P2',
                                item.invFelP2?.toStringAsFixed(
                                      item.invFelP2! % 1 == 0 ? 0 : 2,
                                    ) ??
                                    '--',
                                item.invFelP2 == null
                                    ? Colors.grey
                                    : const Color(0xFF8B5CF6),
                              ),
                              _buildMetricBadge(
                                'Diff',
                                item.invFelDiff?.toStringAsFixed(
                                      item.invFelDiff! % 1 == 0 ? 0 : 2,
                                    ) ??
                                    '--',
                                item.invFelDiff == null
                                    ? Colors.grey
                                    : diffColor,
                              ),
                            ],
                          ),
                          // Subtitle
                          Padding(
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
                                  item.invFelLempNom ?? 'Emplacement inconnu',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Trailing
                    RotationTransition(
                      turns: _iconTurns,
                      child: const Icon(Icons.expand_more, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            SizeTransition(
              sizeFactor: _heightFactor,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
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
          ],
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

                          Row(
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    color: AppColor.primaryColor,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    e.invLempNom ?? 'Emplacement inconnu',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 15),

                              Row(
                                children: [
                                  const Icon(
                                    Icons.date_range_rounded,
                                    color: Color.fromARGB(255, 31, 201, 150),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    e.invDate != null
                                        ? DateFormat(
                                            'dd-MMM-yyyy   HH:mm',
                                          ).format(e.invDate!)
                                        : '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color.fromARGB(255, 31, 201, 150),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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
}
