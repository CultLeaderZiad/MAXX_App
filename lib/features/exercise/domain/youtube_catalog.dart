/// Keyword → YouTube ids from `frontend/lib/youtubePlayer.ts`.
/// Ids checked with YouTube oEmbed on 2026-12-03. Dead ids were dropped.
const fallbackVideos = <String, List<String>>{
  'mewing': ['3Z_Fp9lGrGY', 'Hmf-pR7EryY', 'i28peikiKIE'],
  'tongue posture': ['3Z_Fp9lGrGY', 'Hmf-pR7EryY'],
  'jawline exercise': ['_zI6LtTwrcs', '5NAunXqROew'],
  'chin tuck': ['gIBoxQ6AlS0', '3ctIwvT823s'],
  'push up': ['IODxDxX7oi4', '_l3ySVKYVJ8', 'jWxvty2KROs'],
  'pull up': ['eGo4IYlbE5g', 'poyr8KenUfc', 'XB_7En-zf_M'],
  'squat': ['ultWZbUMPL8'],
  'deadlift': ['op9kVnSso6Q', 'AweC3UaM14o', 'ytGaGIn3SjE'],
  'bench press': ['vcBig73ojpE', 'rT7DgCr-3pg', '4Y2ZdHCOXok'],
  'bicep curl': ['ykJmrZ5v0Oo', 'in7PaeYlhrM'],
  'plank': ['ASdvN_XEl_c', 'pvIjsG5Svck', 'B296mZDhrP4'],
  'face pull': ['rep-qVOkqgk', 'eIq5CB9JfKE'],
  'overhead press': ['2yjwXTZQDDI', '_RlRDWO2jfg', 'QAQ64hK4Xxs'],
  'lateral raise': ['3VcKaXpzqRo', 'XPPfnSEATJA', 'kDqklk1ZESo'],
  'wall stand': ['RqcOCBb4arc'],
  'cold shower': ['pq6WHJzOkno'],
};

String? youtubeIdForExercise(String name) {
  final lower = name.toLowerCase();
  for (final entry in fallbackVideos.entries) {
    if (lower.contains(entry.key)) return entry.value.first;
  }
  if (lower.contains('jaw') || lower.contains('mew')) {
    return fallbackVideos['mewing']!.first;
  }
  if (lower.contains('push')) return fallbackVideos['push up']!.first;
  if (lower.contains('pull')) return fallbackVideos['pull up']!.first;
  if (lower.contains('leg') || lower.contains('squat')) {
    return fallbackVideos['squat']!.first;
  }
  return null;
}

String youtubeWatchUrl(String videoId) =>
    'https://www.youtube.com/watch?v=$videoId';

String youtubeThumb(String videoId) =>
    'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

/// Client-side preview of the keyword filter in `backend/server.py`.
bool containsBlockedKeyword(String content) {
  const banned = ['scam', 'spam', 'porn', 'hate'];
  final lower = content.toLowerCase();
  return banned.any(lower.contains);
}
