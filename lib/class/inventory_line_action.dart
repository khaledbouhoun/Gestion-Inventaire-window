/// Administrator actions on one inventory line (server side:
/// DELETE /invontaies/{id}, POST /invontaies/{id}/restore).
enum InventoryLineAction { delete, restore }

/// Message for a refused deletion or restore. The server changes
/// nothing when it refuses, so every message says so.
String inventoryLineRefusalMessage(InventoryLineAction action, int statusCode, dynamic body) {
  final code = body is Map ? body['code'] : null;
  final verb = switch (action) {
    InventoryLineAction.delete => 'Suppression refusée',
    InventoryLineAction.restore => 'Restauration refusée',
  };
  if (statusCode == 409 && code == 'stale_revision') {
    return "$verb : la ligne a été modifiée entre-temps (par l'agent ou un autre administrateur). "
        'La liste a été actualisée, vérifiez la nouvelle valeur puis recommencez.';
  }
  if (statusCode == 403) return '$verb : droits administrateur requis.';
  if (statusCode == 404) return '$verb : ligne introuvable. Actualisez la liste.';
  final message = body is Map ? body['message'] : null;
  return '$verb (code $statusCode)${message is String && message.isNotEmpty ? ' : $message' : ''}.';
}
