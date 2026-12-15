import 'package:customer_app/core/theme/app_palette.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Six boxes backed by one hidden text field, so SMS autofill,
/// paste and backspace all work like a normal field.
class OtpBoxes extends StatelessWidget {
  const new({
    required this.controller,
    required this.onCompleted,
    this.length = 6,
    this.hasError = false,
    this.enabled = true,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onCompleted;
  final int length;
  final bool hasError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Row(
            children: [
              for (var i = 0; i < length; i++)
                Expanded(child: _box(context, i)),
            ],
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: controller,
              enabled: enabled,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(length),
              ],
              showCursor: false,
              enableInteractiveSelection: false,
              onChanged: (value) {
                if (value.length == length) onCompleted(value);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _box(BuildContext context, int index) {
    final text = controller.text;
    final digit = index < text.length ? text[index] : '';
    final isCurrent = index == text.length && enabled;
    final borderColor = hasError
        ? context.colors.error
        : isCurrent
        ? context.colors.primary
        : context.colors.divider;

    return Container(
      height: 56,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: isCurrent ? 2 : 1),
      ),
      child: Text(digit, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}
