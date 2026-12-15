import 'package:customer_app/core/config/environment.dart';
import 'package:customer_app/core/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// "By continuing you agree to our Terms and Privacy Policy."
class LegalLinks extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.colors.textSecondary);
    final linkStyle = style?.copyWith(
      color: context.colors.primary,
      decoration: TextDecoration.underline,
    );

    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text('By continuing you agree to our ', style: style),
        _Link(label: 'Terms', url: Environment.termsUrl, style: linkStyle),
        Text(' and ', style: style),
        _Link(
          label: 'Privacy Policy',
          url: Environment.privacyUrl,
          style: linkStyle,
        ),
        Text('.', style: style),
      ],
    );
  }
}

class _Link extends StatelessWidget {
  const new({required this.label, required this.url, this.style});

  final String label;
  final String url;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchUrl(Uri.parse(url)),
      child: Text(label, style: style),
    );
  }
}
