/// The privacy notice shown to caregivers, and the version it corresponds to.
///
/// The server decides which notice version is in force. A caregiver can only accept the
/// version this app actually displays, so if the server moves on, the app must be updated
/// to show the new text first. Bump [kBundledNoticeVersion] together with the text.
const String kBundledNoticeVersion = '2026-11-draft';

/// Draft wording. Needs legal review (POPIA) before real use.
const List<String> kNoticeBullets = [
  'Stored: nickname, avatar, age band, lesson results, skill progress.',
  'Not stored: full name, photos, voice recordings, location, contacts.',
  'Your child\'s results are saved to your account so you can see progress and use more than one device.',
  'You can delete your child\'s data, or your whole account, at any time from the grown-ups area.',
  'There is no advertising, no chat and no public profile.',
  'Draft text. A real privacy notice needs legal review (POPIA).',
];
