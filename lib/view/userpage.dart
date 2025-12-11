import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/controllers/user_controller.dart';
import 'package:invontaire_win/model/lemplacement.dart';
import 'package:invontaire_win/model/pointage.dart';
import 'package:invontaire_win/model/user.dart';

class UserPage extends GetView<UserController> {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: _buildAppBar(),
      floatingActionButton: _buildFAB(context),
      body: Obx(() {
        if (controller.isLoading.value && controller.users.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: AppColor.primaryColor),
          );
        }

        if (controller.users.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount: controller.users.length,
          itemBuilder: (context, index) {
            final user = controller.users[index];
            // Add simple entry animation
            return _AnimatedUserCard(
              user: user,
              index: index,
              controller: controller,
              onEdit: (user) {
                showUpdateUserDialog(user);
              },
              onDelete: (user) {
                showDeleteDialog(user);
              },
            );
          },
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // WIDGET BUILDERS
  // ---------------------------------------------------------------------------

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
              Icons.person_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              "Utilisateurs",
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
            onPressed: () =>
                Get.find<UserController>().fetchUsers(forceRefresh: true),
            tooltip: 'Actualiser la liste',
          ),
        ),
      ],
    );
  }

  Widget _buildFAB(BuildContext context) {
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
          showCreateUserDialog();
        },
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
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
          Icon(Icons.groups_2_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Aucun utilisateur trouvé',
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

  // ---------------------------------------------------------------------------
  // DIALOGS
  // ---------------------------------------------------------------------------

  // ---------------------------
  // PUBLIC: Create User Dialog
  // ---------------------------
  void showCreateUserDialog() {
    controller.clearForm(); // optional: clear fields
    _showLemplacementFormDialog(null);
  }

  // ---------------------------
  // PUBLIC: Update User Dialog
  // ---------------------------
  void showUpdateUserDialog(User user) {
    _showLemplacementFormDialog(user);
  }

  void _showLemplacementFormDialog(User? user) {
    // 1. Initialiser le contrôleur pour l'édition si un objet est passé
    if (user != null) {
      // Appelle la méthode pour charger les données de user dans le TextField

      controller.fillForm(user);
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
          children: [
            _buildTextField(
              label: 'Nom d\'utilisateur',
              icon: Icons.person_rounded,
              ctrl: controller.nameController,
              next: true,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              label: 'Mot de passe',
              icon: Icons.lock_rounded,
              ctrl: controller.passwordController,
              next: true,
              obscure: true,
            ),
            const SizedBox(height: 16),
            _buildPointageDropdown(),
            const SizedBox(height: 16),
            _buildLemplacementDropdown(),
          ],
        ),
      ),

      // Boutons d'action (Actions)
      actions: [
        TextButton(
          onPressed: () => _safeClose(), // Close dialog safely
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
                ? null
                : () {
                    if (user != null) {
                      // Modification avec l'ID de l'utilisateur
                      controller.updateUser(user.usrNo!);
                    } else {
                      // Création
                      controller.createUser();
                    }
                    _safeClose();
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
                    controller.selectedLemplacement.value != null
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

  void showDeleteDialog(User user) {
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
            "Supprimér l'utilisateur",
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
            " Êtes-vous sûr de vouloir supprimer\n  l'utilisateur ${user.usrNom} ?\nCette action est irréversible.",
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
          onPressed: () => _safeClose(),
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
                : () {
                    controller.deleteUser(user.usrNo!);
                    _safeClose();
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

  // Safely close dialogs/popups without triggering Get snackbar internals
  void _safeClose() {
    try {
      if (Get.context != null) {
        Navigator.of(Get.context!).pop();
        return;
      }
    } catch (_) {
      // ignore
    }

    try {
      Get.back();
    } catch (_) {
      // swallow to avoid crash if Get internals aren't ready
    }
  }

  // ---------------------------------------------------------------------------
  // INPUT HELPERS
  // ---------------------------------------------------------------------------

  Widget _buildTextField({
    required String label,
    required IconData icon,
    required TextEditingController ctrl,
    FocusNode? node,
    bool next = false,
    bool obscure = false,
    bool isNumber = false,
  }) {
    return TextField(
      controller: ctrl,
      focusNode: node,
      obscureText: obscure,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      textInputAction: next ? TextInputAction.next : TextInputAction.done,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColor.primaryColor.withOpacity(0.6)),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColor.primaryColor, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildPointageDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Obx(
        () => DropdownButtonFormField<Pointage>(
          dropdownColor: Colors.white,
          initialValue: controller.selectedPointage.value,
          decoration: InputDecoration(
            labelText: 'Pointage',
            prefixIcon: Icon(
              Icons.badge_rounded,
              color: AppColor.primaryColor.withOpacity(0.6),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          items: controller.pointageController.pointages.map((pntg) {
            return DropdownMenuItem(value: pntg, child: Text(pntg.pntgNom));
          }).toList(),
          onChanged: (val) => controller.selectedPointage.value = val,
        ),
      ),
    );
  }

  Widget _buildLemplacementDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Obx(
        () => DropdownButtonFormField<Lemplacement>(
          dropdownColor: Colors.white,
          initialValue: controller.selectedLemplacement.value,
          decoration: InputDecoration(
            labelText: 'Lemplacement',
            prefixIcon: Icon(
              Icons.place_rounded,
              color: AppColor.primaryColor.withOpacity(0.6),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          items: controller.lemplacementController.lemplacements.map((loc) {
            return DropdownMenuItem(value: loc, child: Text(loc.lempNom));
          }).toList(),
          onChanged: (val) => controller.selectedLemplacement.value = val,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ANIMATED LIST ITEM WIDGET
// ---------------------------------------------------------------------------

class _AnimatedUserCard extends StatelessWidget {
  final User user;
  final int index;
  final UserController controller;
  final Function(User) onEdit;
  final Function(User) onDelete;

  const _AnimatedUserCard({
    required this.user,
    required this.index,
    required this.controller,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Simple staggered entry animation using TweenAnimationBuilder
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index * 100)), // Staggered delay
      curve: Curves.easeOutQuad,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)), // Slide up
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
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onEdit(user),
            // Note: I will handle the OnTap in the Main ListView Builder to avoid context issues.
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildAvatar(),
                  const SizedBox(width: 16),
                  Expanded(child: _buildUserInfo()),
                  if (user.usrPntg != null) _buildBadge(user.usrPntg!),
                  _buildMoreMenu(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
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
      child: Center(
        child: Text(
          user.usrNom.isNotEmpty ? user.usrNom[0].toUpperCase() : '?',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          user.usrNom,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.place_rounded, size: 14, color: Colors.grey.shade400),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                controller.getLemplacementName(user.usrLemp),
                style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBadge(int pointage) {
    return Obx(
      () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColor.secendcolor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          controller.getPointageName(pointage),
          style: TextStyle(
            color: AppColor.secendcolor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildMoreMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert_rounded, color: Colors.grey.shade400),
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) {
        if (value == 'edit') {
          onEdit(user);
        }
        if (value == 'delete') {
          onDelete(user);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: Colors.blue),
              SizedBox(width: 8),
              Text('Modifier'),
            ],
          ),
        ),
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
