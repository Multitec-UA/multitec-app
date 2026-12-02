/// Bug reports and ideas go to the association's board, not to one person.
const feedbackEmail = 'direccion@multitecua.com';

/// The `mailto:` link that opens the feedback mail with its template.
Uri feedbackMailUri({required String subject, required String body}) =>
    Uri.parse(
      'mailto:$feedbackEmail'
      '?subject=${Uri.encodeComponent(subject)}'
      '&body=${Uri.encodeComponent(body)}',
    );
