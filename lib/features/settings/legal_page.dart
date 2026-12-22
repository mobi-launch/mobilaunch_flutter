import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';

/// Shows a legal text. The texts are only examples, so replace them with your
/// own before you release the app.
class LegalPage extends StatelessWidget {
  const LegalPage.privacy({super.key})
    : title = 'Privacy policy',
      sections = _privacy;

  const LegalPage.terms({super.key})
    : title = 'Terms of service',
      sections = _terms;

  final String title;

  /// Each heading with its text.
  final Map<String, String> sections;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(AppConfig.spacingL),
        children: [
          for (final MapEntry(key: heading, value: body) in sections.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppConfig.spacingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppConfig.spacingS,
                children: [
                  Text(heading, style: text.titleLarge),
                  Text(body, style: text.bodyLarge),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

const _contact = {
  'Contact': 'Write to ${AppConfig.supportEmail} if you have questions.',
};

const _privacy = {
  'What we collect':
      'Write here what ${AppConfig.appName} saves about people, such as their '
      'email address, and why.',
  'Who we share it with':
      'List the services you use, such as Firebase and RevenueCat, and what '
      'they get.',
  'How to delete it':
      'You can delete your account and your data in the settings.',
  ..._contact,
};

const _terms = {
  'Using the app':
      'Write here what people may and may not do in ${AppConfig.appName}.',
  'Subscriptions':
      'Write here what it costs, how it renews and how people cancel.',
  'Responsibility':
      'Write here what ${AppConfig.companyName} is responsible for.',
  ..._contact,
};
