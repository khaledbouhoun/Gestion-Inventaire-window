/// Administrator actions on one inventory line (server side:
/// POST /invontaies/{id}, DELETE /invontaies/{id}, POST /invontaies/{id}/restore).
enum InventoryLineAction { correct, delete, restore }

/// Message for a refused correction, deletion or restore. The server changes
/// nothing when it refuses, so every message says so.
String inventoryLineRefusalMessage(InventoryLineAction action, int statusCode, dynamic body) {
  final code = body is Map ? body['code'] : null;
  final verb = switch (action) {
    InventoryLineAction.correct => 'Correction refusée',
    InventoryLineAction.delete => 'Suppression refusée',
    InventoryLineAction.restore => 'Restauration refusée',
  };
  if (statusCode == 409 && code == 'stale_revision') {
    return "$verb : la ligne a été modifiée entre-temps (par l'agent ou un autre administrateur). "
        'La liste a été actualisée, vérifiez la nouvelle valeur puis recommencez.';
  }
  if (statusCode == 409 && code == 'deleted_on_server') {
    return '$verb : cette ligne a été supprimée. Restaurez-la d\'abord (bouton « Lignes supprimées »).';
  }
  if (statusCode == 422) {
    if (code == 'invalid_expression') return "$verb : l'expression n'est pas valide (exemple : 24+24+12).";
    if (code == 'quantity_mismatch') return "$verb : la quantité ne correspond pas à l'expression.";
  }
  if (statusCode == 403) return '$verb : droits administrateur requis.';
  if (statusCode == 404) return '$verb : ligne introuvable. Actualisez la liste.';
  final message = body is Map ? body['message'] : null;
  return '$verb (code $statusCode)${message is String && message.isNotEmpty ? ' : $message' : ''}.';
}
