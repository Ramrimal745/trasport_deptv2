import 'package:flutter/material.dart';

/// A reusable confirmation dialog component.
///
/// This dialog displays a title, content message, and two action buttons:
/// a 'Cancel' button and a 'Confirm' button.
///
/// Use `showDialog` to display this component.
class CustomConfirmationDialog extends StatelessWidget {
  /// The title text for the dialog.
  final String title;

  /// The content message for the dialog.
  final String content;

  /// The text for the confirm button. Defaults to 'Confirm'.
  final String confirmText;

  /// The text for the cancel button. Defaults to 'Cancel'.
  final String cancelText;

  /// The callback function to execute when the confirm button is pressed.
  /// If null, the button will be disabled.
  final VoidCallback? onConfirm;

  /// The callback function to execute when the cancel button is pressed.
  /// If null, the button will be disabled.
  final VoidCallback? onCancel;

  final bool onlyOK;

  /// Creates a [CustomConfirmationDialog].
  ///
  /// Requires a [title] and [content] message.
  /// [confirmText] and [cancelText] can be customized.
  /// [onConfirm] and [onCancel] define the actions for the buttons.
  const CustomConfirmationDialog({
    Key? key,
    required this.title,
    required this.content,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.onConfirm,
    this.onCancel,
    this.onlyOK = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      title:
          title.isEmpty? null
              : Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
      content: Text(
        content,
        textAlign: title.isEmpty ? TextAlign.center : TextAlign.start,
      ),
      actions:
          onlyOK
              ? [
                TextButton(
                  onPressed: onCancel ?? () => Navigator.of(context).pop(false),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.indigo.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Text('OK'),
                ),
              ]
              : [
                TextButton(
                  onPressed: onCancel ?? () => Navigator.of(context).pop(false),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: Text(cancelText),
                ),
                ElevatedButton(
                  onPressed: onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  child: Text(confirmText),
                ),
              ],
    );
  }

  /// Helper function to show the confirmation dialog.
  ///
  /// Returns a Future<bool?> that resolves to `true` if confirmed, `false` if cancelled,
  /// or `null` if dismissed by tapping outside.
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String content,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    bool onlyOK = false,
  }) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: true, // Allow dismissing by tapping outside
      builder: (BuildContext context) {
        return CustomConfirmationDialog(
          title: title,
          content: content,
          confirmText: confirmText,
          cancelText: cancelText,
          onlyOK: onlyOK,
          onConfirm: () {
            Navigator.of(context).pop(true); // Pop with true on confirm
          },
          onCancel: () {
            Navigator.of(context).pop(false); // Pop with false on cancel
          },
        );
      },
    );
  }
}
