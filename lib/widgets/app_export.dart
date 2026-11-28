import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/widgets/app_dialog.dart';

/// Shared "Exporter Excel" flow used by every list page:
/// pick a folder → confirm file name → call [export] → success/failure toast
/// with "Ouvrir" / "Dossier" shortcuts.
Future<void> runExcelExport(
  BuildContext context, {
  required String defaultFileName,
  required Future<String?> Function(String savePath) export,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final dir = await FilePicker.platform.getDirectoryPath();
  if (dir == null || !context.mounted) return;

  final filename = await _askFileName(context, defaultFileName);
  if (filename == null || filename.isEmpty) return;

  final finalName = filename.toLowerCase().endsWith('.xlsx') ? filename : '$filename.xlsx';
  final path = await export('$dir${Platform.pathSeparator}$finalName');

  if (path == null) {
    messenger.showSnackBar(
      const SnackBar(
        backgroundColor: AppColor.danger,
        content: Text("Rien à exporter ou erreur lors de l'exportation Excel"),
      ),
    );
    return;
  }

  final fileNameOnly = path.split(RegExp(r'[/\\]')).last;
  messenger.showSnackBar(
    SnackBar(
      backgroundColor: AppColor.slate900,
      duration: const Duration(seconds: 6),
      content: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColor.successSoft, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text('Export Excel terminé : $fileNameOnly')),
          TextButton(
            onPressed: () => openFile(path),
            child: const Text('Ouvrir', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () => showInFolder(path),
            child: const Text('Dossier', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ),
  );
}

Future<String?> _askFileName(BuildContext context, String defaultName) {
  final tf = TextEditingController(text: defaultName);
  return showDialog<String?>(
    context: context,
    builder: (ctx) => AppDialog(
      title: 'Enregistrer sous',
      icon: Icons.save_alt_rounded,
      width: 440,
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(ctx, null), child: const Text('Annuler')),
        ElevatedButton(onPressed: () => Navigator.pop(ctx, tf.text.trim()), child: const Text('Enregistrer')),
      ],
      child: TextField(
        controller: tf,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nom du fichier'),
        onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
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
    debugPrint('Open file error: $e');
  }
}

Future<void> showInFolder(String path) async {
  try {
    if (Platform.isWindows) {
      await Process.run('explorer', ['/select,${path.replaceAll('/', '\\')}']);
    } else if (Platform.isMacOS) {
      await Process.run('open', ['-R', path]);
    } else if (Platform.isLinux) {
      await Process.run('xdg-open', [Directory(path).parent.path]);
    }
  } catch (e) {
    debugPrint('Show in folder error: $e');
  }
}

/// Formats a date as dd/MM/yyyy HH:mm for table cells.
String formatDateTime(DateTime? d) {
  if (d == null) return '—';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}

/// Strips a legacy "/ Qte X" suffix from a designation. Quantity is always
/// shown in its own column, never inside the name.
String cleanDesignation(String? name) {
  final n = name ?? '';
  final re = RegExp(r'\/\s*Qte\s*[:=]?\s*\d+(?:[.,]\d+)?\s*$', caseSensitive: false);
  return n.replaceAll(re, '').trimRight();
}
