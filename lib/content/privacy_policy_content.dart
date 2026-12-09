class PrivacyPolicySection {
  final String title;
  final String body;

  const PrivacyPolicySection({required this.title, required this.body});
}

class PrivacyPolicyContent {
  static const String screenTitle = 'Privacy Policy';
  static const String screenSubtitle = 'How we handle your data';
  static const String effectiveDate = 'December 8, 2026';
  static const String effectiveDateLabel = 'Effective date';
  static const String summaryTitle = 'Your status media stays on your device';
  static const String summary =
      'Status viewing, Auto Save, and Privacy Vault storage happen locally '
      'on your device. Status Saver does not upload status media to an external '
      'Status Saver server.';
  static const String contactTitle = 'Questions about privacy?';
  static const String contactSubtitle = 'Contact our support team by email:';
  static const String contactButtonLabel = 'Email Support';

  static const List<PrivacyPolicySection> sections = [
    PrivacyPolicySection(
      title: 'Local Processing & Zero Data Collection',
      body:
          'Status files are read and processed on your device. The app stores '
          'your saved-media index and Auto Save preferences locally and does '
          'not send status media or usage analytics to a Status Saver server. '
          'If you choose to share media, export it, or contact support, the '
          'selected content is handled by the app or service you choose.',
    ),
    PrivacyPolicySection(
      title: 'Storage & Media Permissions',
      body:
          'On Android, storage access lets Status Saver read WhatsApp and '
          'WhatsApp Business status folders. Android 11 and newer may require '
          'All Files Access for this folder access. Gallery access is requested '
          'when you export media. You can manage or revoke permissions in your '
          'device settings; some features may then be unavailable.',
    ),
    PrivacyPolicySection(
      title: 'Privacy Vault & Local Settings',
      body:
          'Vault media is kept in the app’s private storage on your device. '
          'Your PIN verification data is stored using the device secure-storage '
          'facility; Auto Save preferences are stored locally. Vault media is '
          'not uploaded to a Status Saver server.',
    ),
    PrivacyPolicySection(
      title: 'Third-Party Disclaimer',
      body:
          'Status Saver is an independent app and is not affiliated with, '
          'endorsed by, or sponsored by WhatsApp or Meta. WhatsApp and related '
          'names are trademarks of their respective owners. Use and share '
          'status media only when you have the right to do so.',
    ),
    PrivacyPolicySection(
      title: 'Your Control & Deletion',
      body:
          'You can remove saved media or vault items from within the app and '
          'clear the app cache from Storage settings. Copies exported to your '
          'Gallery must be deleted there. WhatsApp manages its original status '
          'files separately. Uninstalling the app or clearing its data may '
          'remove locally stored app data.',
    ),
  ];
}
