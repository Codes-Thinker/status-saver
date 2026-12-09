class SupportFaq {
  final String question;
  final String answer;

  const SupportFaq({required this.question, required this.answer});
}

class SupportContent {
  static const String emailAddress = 'statussaver.supportemail@gmail.com';
  static const String emailSubject = 'Status Saver support request';
  static const String emailBody =
      'Hello Status Saver Support,\n\n'
      'I need help with:\n\n'
      'Please describe the issue and include the steps to reproduce it.\n';
  static const String emailLaunchFailure =
      'Could not open an email app. Please email us at';
  static const String emailReturnThankYou =
      'Thank you for contacting support! We’ll get back to you soon.';

  static const String screenTitle = 'Help & Support';
  static const String introTitle = 'How can we help?';
  static const String introSubtitle =
      'Find answers to common questions or contact our support team.';
  static const String faqSectionTitle = 'Frequently asked questions';
  static const String contactSectionTitle = 'Still need help?';
  static const String contactSubtitle =
      'Send us an email and tell us what went wrong.';
  static const String contactButtonLabel = 'Contact Support';

  static const List<SupportFaq> faqs = [
    SupportFaq(
      question: 'Why can’t I see any WhatsApp statuses?',
      answer:
          'Open the status in WhatsApp first, then return to Status Saver and '
          'refresh the list. Make sure storage access is allowed. On Android '
          '11 and newer, enable All Files Access for Status Saver in app settings.',
    ),
    SupportFaq(
      question: 'Where are automatically saved statuses stored?',
      answer:
          'Open Settings > Auto Save to choose Gallery or Private Folder and '
          'select Photos, Videos, or Both. Auto Save runs when statuses are '
          'loaded or refreshed in Status Saver.',
    ),
    SupportFaq(
      question: 'How do I move an item out of the Private Vault?',
      answer:
          'Unlock the Private Vault and use the item’s move-out action. The '
          'media is exported to your Gallery and removed from the vault when '
          'the export succeeds.',
    ),
    SupportFaq(
      question: 'What happens when I delete media from the Private Vault?',
      answer:
          'Deleting an item removes its private vault copy from this app. '
          'It does not delete a separate copy that you previously saved to Gallery.',
    ),
    SupportFaq(
      question:
          'What is the difference between WhatsApp and WhatsApp Business?',
      answer:
          'They use separate status folders. Choose WhatsApp Status or '
          'WhatsApp Business on the Home screen to browse statuses from the '
          'matching app. The relevant WhatsApp app must be installed.',
    ),
  ];
}
