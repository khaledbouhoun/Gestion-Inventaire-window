import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/controllers/pointage_controller.dart';
import 'package:invontaire_win/model/pointage.dart';

class PointagePage extends StatelessWidget {
  const PointagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PointageController>();

    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: _buildAppBar(),
      floatingActionButton: _buildFAB(controller, context),
      body: Obx(() {
        if (controller.isLoading.value && controller.pointages.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: AppColor.primaryColor),
          );
        }

        if (controller.pointages.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount: controller.filteredPointages.length,
          itemBuilder: (context, index) {
            final pointage = controller.filteredPointages[index];
            return _AnimatedPointageCard(
              pointage: pointage,
              index: index,
              controller: controller,
              onEdit: () =>
                  _showPointageFormDialog(context, controller, pointage),
              onDelete: () => _confirmDelete(controller, pointage),
            );
          },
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
              Icons.checklist_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              "Pointages",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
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
            icon: Icon(Icons.refresh_rounded, color: AppColor.primaryColor),
            onPressed: () => Get.find<PointageController>().fetchPointages(
              forceRefresh: true,
            ),
            tooltip: 'Actualiser la liste',
          ),
        ),
      ],
    );
  }

  Widget _buildFAB(PointageController controller, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: () {
          controller.clearForm();
          _showPointageFormDialog(context, controller, null);
        },
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Ajouter',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.schedule_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Aucun pointage trouvé',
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

  void _showPointageFormDialog(
    BuildContext context,
    PointageController controller,
    Pointage? pointage,
  ) {
    // 1. Initialiser le contrôleur pour l'édition si un objet est passé
    if (pointage != null) {
      // Appelle la méthode pour charger les données du pointage dans le TextField
      controller.editPointage(pointage);
    }

    // 2. Utiliser Get.defaultDialog
    Get.defaultDialog(
      // Paramètres de style du dialogue
      barrierDismissible: true, // Peut être fermé en cliquant à l'extérieur
      radius: 24,
      backgroundColor: Colors.white,

      // Le 'title' est laissé vide pour utiliser un widget personnalisé pour le titre dans 'content'
      // afin de contrôler finement le style et l'espacement.
      title: "",
      titlePadding: EdgeInsets.zero,

      // Le contenu principal du dialogue (Titre + Formulaire)
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment
              .stretch, // Pour étirer le contenu si nécessaire
          children: [
            // Widget Titre (Réactif grâce à Obx)
            Obx(
              () => Padding(
                padding: const EdgeInsets.only(
                  top: 0,
                  bottom: 20.0,
                  left: 24,
                  right: 24,
                ), // Ajout de padding horizontal
                child: Text(
                  controller.selectedPointage.value != null
                      ? "Modifier le pointage"
                      : 'Nouveau pointage',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                  textAlign: TextAlign.start, // Alignement du titre
                ),
              ),
            ),

            // Champ de texte du Formulaire
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
              ), // Padding pour aligner avec les boutons
              child: TextField(
                controller: controller.pointageNameController,
                decoration: InputDecoration(
                  labelText: "Nom du pointage",
                  hintText: "Entrez le nom du pointage (ex. : Équipe A)",
                  prefixIcon: Icon(
                    Icons.checklist_rounded,
                    color: AppColor.primaryColor.withOpacity(0.6),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: AppColor.primaryColor,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Boutons d'action (Actions)
      actions: [
        TextButton(
          onPressed: () {
            if (Get.isDialogOpen ?? false) {
              Get.back();
            }
          },
          child: const Text(
            'Annuler',
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
          ),
        ),
        Obx(
          () => ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              elevation: 0,
            ),
            onPressed: controller.isLoadingModification.value
                ? null // Désactiver le bouton pendant le chargement
                : () async {
                    if (controller.selectedPointage.value != null) {
                      // Modification
                      await controller.updatePointage(
                        controller.selectedPointage.value!.pntgNo!,
                      );
                    } else {
                      // Création
                      await controller.createPointage();
                    }
                    // Close dialog safely with a microtask delay
                    if (Get.isDialogOpen ?? false) {
                      Future.microtask(() => Get.back());
                    }
                  },
            child: controller.isLoadingModification.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    controller.selectedPointage.value != null
                        ? 'Enregistrer les modifications'
                        : 'Créer',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(PointageController controller, Pointage pointage) {
    Get.defaultDialog(
      title: "",
      titlePadding: EdgeInsets.zero,
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      radius: 18,

      content: Column(
        children: [
          // Warning Icon
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.delete_outline,
              size: 32,
              color: Colors.red,
            ),
          ),

          const SizedBox(height: 16),

          // Title Text
          const Text(
            "Supprimer le pointage",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 10),

          // Message
          Text(
            "Êtes-vous sûr de vouloir supprimer\n"
            "le pointage « ${pointage.pntgNom} » ?\n"
            "Cette action est irréversible.",
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black54,
              height: 1.5,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),

      // Buttons placed at bottom
      actions: [
        // Cancel Button
        TextButton(
          onPressed: () {
            if (Get.isDialogOpen ?? false) {
              Get.back();
            }
          },
          style: TextButton.styleFrom(
            foregroundColor: Colors.grey[700],
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
          ),
          child: const Text(
            "Annuler",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),

        // Delete Button
        Obx(() {
          return ElevatedButton(
            onPressed: controller.isLoadingModification.value
                ? null
                : () async {
                    await controller.deletePointage(pointage.pntgNo!);
                    // Close dialog safely with a microtask delay
                    if (Get.isDialogOpen ?? false) {
                      Future.microtask(() => Get.back());
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.redColor,
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: controller.isLoadingModification.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    "Supprimer",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
          );
        }),
      ],
    );
  }
}

class _AnimatedPointageCard extends StatelessWidget {
  final Pointage pointage;
  final int index;
  final PointageController controller;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AnimatedPointageCard({
    required this.pointage,
    required this.index,
    required this.controller,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index * 100)),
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
        child: Icon(Icons.checklist_rounded, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildInfo() {
    return Text(
      pointage.pntgNom,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildMoreMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert_rounded, color: Colors.grey.shade400),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white,
      elevation: 4,
      onSelected: (value) {
        if (value == 'edit') {
          onEdit();
        } else if (value == 'delete') {
          onDelete();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: Colors.blue),
              SizedBox(width: 8),
              Text('Modifier', style: TextStyle(color: Colors.blue)),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red),
              SizedBox(width: 8),
              Text('Supprimer', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }
}
