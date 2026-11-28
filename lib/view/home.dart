import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/constant/theme.dart';
import 'package:invontaire_win/controllers/home_controller.dart';

/// Sidebar groups → page indexes in [HomeController.pageScreenViews].
const _navGroups = <(String, List<int>)>[
  ('OPÉRATIONS', [0, 6, 5]), // Inventaire, État Inventaire, Pointages
  ('CATALOGUE & QR', [2, 1]), // Articles, Étiquettes
  ('ADMINISTRATION', [4, 3]), // Emplacements, Utilisateurs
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
          Obx(() => _Sidebar(
                controller: controller,
                collapsed: controller.sidebarCollapsed.value,
              )),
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

class _Sidebar extends StatelessWidget {
  final HomeController controller;
  final bool collapsed;
  const _Sidebar({required this.controller, required this.collapsed});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: collapsed ? 76 : 260,
      color: AppColor.slate900,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          maxWidth: collapsed ? 76 : 260,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _brand(),
              const SizedBox(height: 4),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: collapsed ? 12 : 14),
                  children: [
                    for (final (label, indexes) in _navGroups) ...[
                      _groupLabel(label),
                      for (final i in indexes)
                        Obx(() => _NavItem(
                              icon: controller.pageScreenViews[i].icon,
                              title: controller.pageScreenViews[i].title,
                              selected: controller.selectedIndex.value == i,
                              collapsed: collapsed,
                              onTap: () => controller.switcher(i),
                            )),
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
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 18),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
      ),
      child: Row(
        mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColor.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 18),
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
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Gestion de stock',
                    style: TextStyle(color: AppColor.slate400, fontSize: 11.5),
                  ),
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
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Divider(color: Colors.white.withValues(alpha: 0.08)),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 18, 10, 6),
      child: Text(label, style: AppText.sectionLabel.copyWith(color: AppColor.slate500)),
    );
  }

  Widget _footer() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
      ),
      child: Column(
        children: [
          if (!collapsed)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('By', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColor.slate700)),
                  const SizedBox(width: 10),
                  Image.asset('assets/softel_logo.PNG', height: 22),
                ],
              ),
            ),
          Tooltip(
            message: collapsed ? 'Déplier le menu' : 'Replier le menu',
            child: InkWell(
              onTap: controller.toggleSidebar,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 36,
                alignment: collapsed ? Alignment.center : Alignment.centerLeft,
                padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 10),
                child: Row(
                  mainAxisSize: collapsed ? MainAxisSize.min : MainAxisSize.max,
                  children: [
                    Icon(
                      collapsed ? Icons.keyboard_double_arrow_right_rounded : Icons.keyboard_double_arrow_left_rounded,
                      size: 18,
                      color: AppColor.slate400,
                    ),
                    if (!collapsed) ...[
                      const SizedBox(width: 10),
                      const Text('Réduire', style: TextStyle(color: AppColor.slate400, fontSize: 12.5)),
                    ],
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
    final fg = selected ? Colors.white : AppColor.slate400;
    final item = Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: selected ? AppColor.primary.withValues(alpha: 0.16) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          hoverColor: Colors.white.withValues(alpha: 0.05),
          child: Container(
            height: 40,
            padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border(
                left: BorderSide(color: selected ? AppColor.primary : Colors.transparent, width: 3),
              ),
            ),
            child: Row(
              mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(icon, size: 19, color: selected ? AppColor.primary : fg),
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
    );
    return collapsed ? Tooltip(message: title, preferBelow: false, child: item) : item;
  }
}
