import 'package:material_ui/material_ui.dart';

extension Messages on ScaffoldMessengerState {
  void showMessage(String message) {
    clearSnackBars();
    showSnackBar(SnackBar(content: Text(message)));
  }

  void showUndo(String message, VoidCallback undo) {
    clearSnackBars();
    showSnackBar(SnackBar(
      content: Text(message),
      persist: false,
      duration: const Duration(seconds: 6),
      action: SnackBarAction(label: 'Undo', onPressed: undo),
    ));
  }
}
