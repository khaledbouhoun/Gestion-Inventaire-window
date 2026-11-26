import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/controllers/product_controller.dart';
import 'package:invontaire_win/model/product.dart';
import 'package:invontaire_win/view/upload.dart';

class ProductPage extends GetView<ProductController> {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.isLoading.value && controller.products.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: AppColor.primaryColor),
          );
        }

        if (controller.products.isEmpty && !controller.hasSearched.value) {
          return _buildEmptyState();
        }

        return CustomScrollView(
          controller: controller.scrollController,
          slivers: [
            // Search Form
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quick search bar
                    TextField(
                      controller: controller.productNameController,
                      // onChanged: (value) => controller.searchProducts(),
                      onChanged: (val) async {
                        controller.searchQuery.value = val;
                        await controller.searchProducts();
                      },
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColor.primaryColor,
                            width: 2,
                          ),
                        ),
                        hintText: "Recherche rapide par nom...",
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: Obx(() {
                          return controller.searchQuery.value.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () {
                                    controller.productNameController.clear();
                                    controller.clearSearch();
                                  },
                                )
                              : const SizedBox.shrink();
                        }),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Advanced search
                    // Container(
                    //   decoration: BoxDecoration(
                    //     color: Colors.white,
                    //     borderRadius: BorderRadius.circular(16),
                    //     boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                    //   ),
                    //   padding: const EdgeInsets.all(16),
                    //   child: Column(
                    //     crossAxisAlignment: CrossAxisAlignment.start,
                    //     children: [
                    //       const Text('Recherche avancée', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    //       const SizedBox(height: 12),
                    //       Row(
                    //         children: [
                    //           Expanded(
                    //             child: TextField(
                    //               controller: productNoController,
                    //               decoration: InputDecoration(
                    //                 hintText: "ID produit",
                    //                 prefixIcon: Icon(Icons.tag_rounded, color: AppColor.primaryColor.withOpacity(0.6)),
                    //                 filled: true,
                    //                 fillColor: Colors.grey.shade50,
                    //                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    //                 contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    //               ),
                    //             ),
                    //           ),
                    //           const SizedBox(width: 12),
                    //           Obx(
                    //             () => ElevatedButton.icon(
                    //               onPressed: controller.isSearching.value
                    //                   ? null
                    //                   : () {
                    //                       controller.searchProducts(productNoController.text, productNameController.text);
                    //                     },
                    //               style: ElevatedButton.styleFrom(
                    //                 backgroundColor: AppColor.primaryColor,
                    //                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    //                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    //               ),
                    //               icon: controller.isSearching.value
                    //                   ? const SizedBox(
                    //                       width: 18,
                    //                       height: 18,
                    //                       child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    //                     )
                    //                   : const Icon(Icons.search_rounded),
                    //               label: const Text('Chercher', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    //             ),
                    //           ),
                    //           const SizedBox(width: 8),
                    //           Obx(
                    //             () => ElevatedButton.icon(
                    //               onPressed: controller.hasSearched.value
                    //                   ? () {
                    //                       productNoController.clear();
                    //                       productNameController.clear();
                    //                       controller.clearSearch();
                    //                     }
                    //                   : null,
                    //               style: ElevatedButton.styleFrom(
                    //                 backgroundColor: Colors.grey.shade200,
                    //                 foregroundColor: Colors.grey.shade700,
                    //                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    //                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    //               ),
                    //               icon: const Icon(Icons.clear_rounded, size: 18),
                    //               label: const Text('Réinitialiser', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    //             ),
                    //           ),
                    //         ],
                    //       ),
                    //     ],
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
            // Products List
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              sliver: Obx(() {
                final items = controller.filteredProducts;

                if (items.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inventory_2_rounded,
                              size: 64,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              controller.products.isEmpty
                                  ? "Aucun produit pour l'instant"
                                  : "Aucun résultat",
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      // Show loading indicator at the end if loading more
                      if (index == items.length) {
                        return Obx(() {
                          final hasMoreProducts =
                              controller.products.length <
                              controller.totalProducts.value;
                          if (!hasMoreProducts ||
                              !controller.isLoadingMore.value) {
                            return const SizedBox(height: 16);
                          }
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColor.primaryColor,
                              ),
                            ),
                          );
                        });
                      }

                      final product = items[index];
                      return _AnimatedProductCard(
                        product: product,
                        index: index,
                        controller: controller,
                        onDelete: () => _confirmDelete(controller, product),
                      );
                    },
                    childCount: items.length + 1, // +1 for loading indicator
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      toolbarHeight: 80,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.inventory_2_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Articles",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Obx(() {
                  return Text(
                    controller.hasSearched.value
                        ? '${controller.filteredProducts.length} / ${controller.totalProducts.value} résultats'
                        : '${controller.products.length} / ${controller.totalProducts.value} articles',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
      centerTitle: true,
      elevation: 0,
      backgroundColor: AppColor.primaryColor,
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(Icons.upload_rounded, color: AppColor.primaryColor),
            onPressed: () => Get.to(() => const Upload()),
            tooltip: 'Importer des produits',
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_rounded,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun produit trouvé',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(ProductController controller, Product product) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Voulez-vous supprimer "${product.prdNom}" ?\n\nCette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade50,
              foregroundColor: Colors.red,
              elevation: 0,
            ),
            onPressed: () {
              controller.deleteProduct(product.prdNo);
              Get.back();
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

class _AnimatedProductCard extends StatelessWidget {
  final Product product;
  final int index;
  final ProductController controller;
  final VoidCallback onDelete;

  const _AnimatedProductCard({
    required this.product,
    required this.index,
    required this.controller,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500),
      curve: Curves.easeOutQuad,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildIcon(),
                const SizedBox(width: 16),
                Expanded(child: _buildInfo()),
                _buildMoreMenu(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColor.primaryColor,
            AppColor.primaryColor.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: Icon(Icons.inventory_2_rounded, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildInfo() {
    String prdNom = product.prdNom;
    String prdQty = '';
    final endRegex = RegExp(
      r'(\/\s*Qte\s*[:=]?\s*\d+)\s*$',
      caseSensitive: false,
    );
    final match = endRegex.firstMatch(prdNom);
    if (match != null) {
      // Legacy names carry "/ Qte X" at the end: strip it from the name.
      prdQty = match.group(1)!.trim();
      prdNom = prdNom.substring(0, match.start);
    }
    // Prefer the dedicated prd_qte column; the legacy suffix is only a fallback.
    if (product.prdQte != null) {
      prdQty = ' / Qte ${formatQte(product.prdQte!)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: prdNom,
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.bold, 
                ),
              ),
              TextSpan(
                text: prdQty,
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '# ${product.prdNo}',
          style: TextStyle(
            color: AppColor.primaryColor,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildMoreMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert_rounded, color: Colors.grey.shade400),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) {
        if (value == 'delete') {
          onDelete();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red),
              SizedBox(width: 8),
              Text('Supprimer'),
            ],
          ),
        ),
      ],
    );
  }
}
