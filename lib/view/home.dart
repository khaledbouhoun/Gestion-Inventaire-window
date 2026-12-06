import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/controllers/home_controller.dart';

/// Sidebar groups → page indexes in [HomeController.pageScreenViews].
const _navGroups = <(String, List<int>)>[
  ('Opérations', [0, 6]), // Inventaire, État Inventaire
  ('Catalogue et QR', [2, 1]), // Articles, Étiquettes
  ('Administration', [5, 4, 3, 7]), // Pointages, Emplacements, Utilisateurs, Paramètres
];

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find<HomeController>();

    return Scaffold(
      backgroundColor: AppColor.canvas,
      body: Row(
        children: [
          Obx(() => _Sidebar(controller: controller, collapsed: controller.sidebarCollapsed.value)),
          Expanded(
            child: PageView(
              controller: controller.pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: controller.pageScreenViews.map((v) => v.page).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// Sidebar palette: deep navy with the Softel blue as accent.
const _sbTop = Color(0xFF0B1426);
const _sbBottom = Color(0xFF0F1E3A);
const _sbText = Color(0xFFA9B6CC);
const _sbMuted = Color(0xFF5E6E8A);
const _sbLine = Color(0x14FFFFFF);

class _Sidebar extends StatelessWidget {
  final HomeController controller;
  final bool collapsed;
  const _Sidebar({required this.controller, required this.collapsed});

  @override
  Widget build(BuildContext context) {
    final w = collapsed ? 76.0 : 260.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: w,
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_sbTop, _sbBottom]),
        boxShadow: [BoxShadow(color: Color(0x330B1426), blurRadius: 16, offset: Offset(2, 0))],
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          maxWidth: w,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _brand(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  children: [
                    for (final (label, indexes) in _navGroups) ...[
                      _groupLabel(label),
                      for (final i in indexes)
                        Obx(
                          () => _NavItem(
                            icon: controller.pageScreenViews[i].icon,
                            title: controller.pageScreenViews[i].title,
                            selected: controller.selectedIndex.value == i,
                            collapsed: collapsed,
                            onTap: () => controller.switcher(i),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              _footer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _brand() {
    return Container(
      height: 72,
      padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 18),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _sbLine)),
      ),
      child: Row(
        mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF22B8F0), AppColor.primaryMid],
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(color: AppColor.primary.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4)),
              ],
            ),
            child: const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 19),
          ),
          if (!collapsed) ...[
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Inventaire',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text('Gestion de stock', style: TextStyle(color: _sbMuted, fontSize: 12)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _groupLabel(String label) {
    if (collapsed) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Divider(color: _sbLine, height: 1),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 22, 12, 8),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(color: _sbMuted, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8),
      ),
    );
  }

  Widget _footer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _sbLine)),
      ),
      child: Column(
        children: [
          if (!collapsed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('By', style: TextStyle(fontSize: 12, color: _sbMuted)),
                  const SizedBox(width: 6),
                  // The PNG has wide transparent margins: a tall box keeps the
                  // visible wordmark readable.
                  Image.asset('assets/Softel_logo_white.png', height: 48),
                ],
              ),
            ),
          Tooltip(
            message: collapsed ? 'Déplier le menu' : 'Replier le menu',
            child: Material(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: controller.toggleSidebar,
                borderRadius: BorderRadius.circular(10),
                hoverColor: Colors.white.withValues(alpha: 0.06),
                child: Container(
                  height: 38,
                  alignment: collapsed ? Alignment.center : Alignment.centerLeft,
                  padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
                  child: Row(
                    mainAxisSize: collapsed ? MainAxisSize.min : MainAxisSize.max,
                    children: [
                      Icon(
                        collapsed
                            ? Icons.keyboard_double_arrow_right_rounded
                            : Icons.keyboard_double_arrow_left_rounded,
                        size: 18,
                        color: _sbText,
                      ),
                      if (!collapsed) ...[
                        const SizedBox(width: 12),
                        const Text('Réduire', style: TextStyle(color: _sbText, fontSize: 13)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.title,
    required this.selected,
    required this.collapsed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : _sbText;
    final item = Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: selected ? const LinearGradient(colors: [AppColor.primary, AppColor.primaryMid]) : null,
          boxShadow: selected
              ? [BoxShadow(color: AppColor.primary.withValues(alpha: 0.30), blurRadius: 12, offset: const Offset(0, 4))]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            hoverColor: Colors.white.withValues(alpha: 0.06),
            child: Container(
              height: 40,
              padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
              child: Row(
                mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  Icon(icon, size: 19, color: fg),
                  if (!collapsed) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return collapsed ? Tooltip(message: title, preferBelow: false, child: item) : item;
  }
}
