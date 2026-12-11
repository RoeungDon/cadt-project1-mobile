import '../providers/lang_provider.dart';

/// Laravel answers in English. Show the tenant's own language for the messages they see most.
const Map<String, String> _km = {
  'This QR code is no longer valid. Ask the owner for a new login card.':
      'QR នេះលែងប្រើបានហើយ។ សូមសុំកាតចូលប្រើថ្មីពីម្ចាស់ផ្ទះ។',
  'This login card is locked after too many wrong tries. Ask the owner for a new card.':
      'កាតនេះជាប់សោ ព្រោះវាយខុសច្រើនដង។ សូមសុំកាតថ្មីពីម្ចាស់ផ្ទះ។',
  'Your notice is sent to the owner.': 'បានផ្ញើការជូនដំណឹងទៅម្ចាស់ផ្ទះ',
  'Your notice is cancelled.': 'បានបោះបង់ការជូនដំណឹង',
  'You have already given notice. Cancel it first to change the date.':
      'អ្នកបានជូនដំណឹងរួចហើយ។ សូមបោះបង់ជាមុន ដើម្បីប្តូរថ្ងៃ។',
  'Your request is sent.': 'បានផ្ញើសំណើទៅម្ចាស់ផ្ទះ',
  'Request cancelled.': 'បានបោះបង់សំណើ',
  'This repair has started and cannot be cancelled.':
      'ការជួសជុលបានចាប់ផ្តើមហើយ មិនអាចបោះបង់បានទេ។',
  'Too many requests today. Please call the owner.':
      'សំណើច្រើនពេកថ្ងៃនេះ។ សូមទូរស័ព្ទទៅម្ចាស់ផ្ទះ។',
  'Thank you. You agreed to the cost.': 'សូមអរគុណ។ អ្នកបានយល់ព្រមលើតម្លៃ។',
  'The owner will see that you did not agree.':
      'ម្ចាស់ផ្ទះនឹងឃើញថាអ្នកមិនយល់ព្រម។',
  'Your receipt is sent. The owner will check it.':
      'បានផ្ញើបង្កាន់ដៃ។ ម្ចាស់ផ្ទះនឹងពិនិត្យ',
  'Please log in.': 'សូមចូលម្តងទៀត។',
  'Unauthenticated.': 'សូមចូលម្តងទៀត។',
  'Too Many Attempts.': 'ព្យាយាមច្រើនពេក។ សូមរង់ចាំ ១ នាទី។',
};

String serverText(Translator t, Object error) {
  final message = '$error';
  if (message == 'network') return t('app.network');
  if (t.lang != 'km') return message;
  final tries = RegExp(r'^The phone number is wrong\. (\d+) tries left\.$')
      .firstMatch(message);
  if (tries != null) {
    return 'លេខទូរស័ព្ទមិនត្រូវទេ។ នៅសល់ ${tries.group(1)} ដង។';
  }
  return _km[message] ?? message;
}
