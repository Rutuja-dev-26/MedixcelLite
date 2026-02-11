import 'package:flutter/material.dart';
import '../constants/Theme.dart';
import '../constants/utils.dart';

class BottomActionButtons extends StatefulWidget {
  final String? leftText;
  final IconData? leftIcon;
  final VoidCallback? onLeftPressed;
  final Color? leftColor;

  final String? rightText;
  final IconData? rightIcon;
  final VoidCallback? onRightPressed;
  final Color? rightColor;

  const BottomActionButtons({
    super.key,
    this.leftText,
    this.leftIcon,
    this.onLeftPressed,
    this.leftColor,
    this.rightText,
    this.rightIcon,
    this.onRightPressed,
    this.rightColor,
  });

  @override
  State<BottomActionButtons> createState() => _BottomActionButtonsState();
}

class _BottomActionButtonsState extends State<BottomActionButtons> {
  bool _isLoading = false;

  // Helper method to handle button press with loading state
  Future<void> _handleButtonPress(VoidCallback? callback) async {
    if (callback == null) return;
    setState(() {
      _isLoading = true;
    });
    try {
      await Future.microtask(callback); // Execute the callback
    } catch (e) {
      // Handle any errors (optional: show error toast)
      Utils.showToastMessage("Error: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: _isLoading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : Row(
          mainAxisAlignment: (widget.leftText != null && widget.rightText != null)
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.end,
          children: [
            if (widget.leftText != null && widget.onLeftPressed != null) ...[
              Utils.buildButton(
                text: widget.leftText!,
                prefixIcon: widget.leftIcon ?? Icons.close,
                color: widget.leftColor ?? ArgonColors.green,
                onPressed: () => _handleButtonPress(widget.onLeftPressed),
              ),
            ],
            if (widget.leftText != null && widget.rightText != null)
              const SizedBox(width: 12),
            if (widget.rightText != null && widget.onRightPressed != null) ...[
              Utils.buildButton(
                text: widget.rightText!,
                prefixIcon: widget.rightIcon ?? Icons.save,
                color: widget.rightColor ?? ArgonColors.primary,
                onPressed: () => _handleButtonPress(widget.onRightPressed),
              ),
            ],
          ],
        ),
      ),
    );
  }
}