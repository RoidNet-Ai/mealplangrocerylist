import 'package:material_ui/material_ui.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app.dart';
import '../../core/config/app_config.dart';
import '../../core/strings.dart';
import '../../upgrade/pro_store.dart';

/// One platform lookup for the life of the process: a future made inside
/// build() starts again on every rebuild, so the widget behind it drops back to
/// waiting on a theme change, a rotation or a keyboard opening.
final Future<PackageInfo> _roidnetPackageInfo = PackageInfo.fromPlatform();


class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings_title'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _Section(title: s.t('language')),
            Card(
              child: Column(
                children: [
                  RadioGroup<String>(
                    groupValue: app.lang,
                    onChanged: (value) => app.setLanguage(value!),
                    child: Column(
                      children: [
                        // The names of the languages come from the table like
                        // every other string, and the font comes from the
                        // theme: a widget that picks its own font is a widget
                        // that can disagree with the rest of the app.
                        for (final code in kLocales)
                          RadioListTile<String>(
                            value: code,
                            title: Text(s.t('lang_$code')),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Section(title: s.t('about')),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.star_outline),
                    title: Text(s.t('rate')),
                    onTap: () => InAppReview.instance.openStoreListing(),
                  ),
                  ListTile(
                    leading: const Icon(Icons.share_outlined),
                    title: Text(s.t('share_app')),
                    onTap: () {
                      final box = context.findRenderObject() as RenderBox?;
                      SharePlus.instance.share(
                        ShareParams(
                          text:
                              '${s.t('share_text')} '
                              'https://play.google.com/store/apps/details?id=${AppConfig.packageName}',
                          sharePositionOrigin: box == null
                              ? null
                              : box.localToGlobal(Offset.zero) & box.size,
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.apps),
                    title: Text(s.t('more_apps')),
                    onTap: () => _open(context, AppConfig.ourAppsUrl),
                  ),
                  // The one contact row: a WhatsApp button. No phone
                  // number is ever shown as text (owner rule).
                  ListTile(
                    leading: const Icon(Icons.chat_outlined),
                    title: Text(s.t('contact')),
                    onTap: () => _open(
                      context,
                      AppConfig.getWhatsappUrl(ar: s.rtl),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.workspace_premium_outlined),
                    title: Text(
                      s.rtl ? 'خطط بلس' : 'Plus plans',
                    ),
                    onTap: () =>
                        app.upgrade.openLockedFeature(context, ar: s.rtl),
                  ),
                  ListTile(
                    leading: const Icon(Icons.restore_outlined),
                    title: Text(
                      s.rtl ? 'استعادة المشتريات' : 'Restore purchases',
                    ),
                    onTap: () async {
                      final ok = await ProStore.instance.restore();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? (s.rtl
                                        ? 'تمت الاستعادة'
                                        : 'Purchases restored')
                                  : (s.rtl
                                        ? 'لا مشتريات للاستعادة'
                                        : 'No purchases to restore'),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Section(title: s.t('disclaimer_title')),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  s.t('disclaimer'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(s.t('privacy')),
                    onTap: () => _open(context, AppConfig.privacyPolicyUrl),
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(s.t('terms')),
                    onTap: () => _open(context, AppConfig.termsOfUseUrl),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FutureBuilder<PackageInfo>(
              future: _roidnetPackageInfo,
              builder: (context, snapshot) {
                final version = snapshot.hasData
                    ? '${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                    : '';
                return Column(
                  children: [
                    Text(
                      '${s.t('version')} ${s.digits(version)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.t('developed'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, String url) async {
    final s = AppScope.of(context).s;
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (opened || !context.mounted) return;
    // A phone with no WhatsApp or no browser answers false and nothing
    // happens. Saying so is the difference between a dead row and a row
    // that told you why. The link itself is never shown: it carries the
    // phone number, and no number is displayed as text (owner rule).
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.t('open_failed')),
        duration: const Duration(seconds: 6),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
