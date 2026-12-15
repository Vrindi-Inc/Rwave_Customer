import 'package:customer_app/core/theme/app_palette.dart';
import 'package:customer_app/modules/authentication/models/country_code.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the selected country; tapping opens a list to pick another.
class CountryCodeButton extends StatelessWidget {
  const new({required this.selected, required this.onChanged, super.key});

  final CountryCode selected;
  final ValueChanged<CountryCode> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showModalBottomSheet<CountryCode>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final country in CountryCode.all)
              ListTile(
                leading: Text(
                  country.flag,
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(country.name),
                trailing: Text('+${country.dialCode}'),
                selected: country == selected,
                onTap: () => Navigator.of(context).pop(country),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _pick(context),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: context.colors.divider),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selected.flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 6),
            Text('+${selected.dialCode}'),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}
