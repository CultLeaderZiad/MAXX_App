/// Keyword → YouTube ids, first match wins. Started from
/// `frontend/lib/youtubePlayer.ts`; every id was re-checked with YouTube
/// oEmbed on 2026-12-03 and the dead ones were dropped (see
/// docs/MIGRATION_PLAN.md, removed features log).
const fallbackVideos = <String, List<String>>{
  'mewing': ['3Z_Fp9lGrGY'],
  'tongue posture': ['3Z_Fp9lGrGY'],
  'chin tuck': ['gIBoxQ6AlS0'],
  'wall angel': ['7DWlRQ6SrRU', 'KonVDNUZkFQ'],
  'pike push': ['rWnpH-RGdmA', '18mNeuH4D1k'],
  'push up': ['IODxDxX7oi4', '_l3ySVKYVJ8', 'jWxvty2KROs'],
  'push-up': ['IODxDxX7oi4', '_l3ySVKYVJ8', 'jWxvty2KROs'],
  'pull up': ['eGo4IYlbE5g', 'poyr8KenUfc', 'XB_7En-zf_M'],
  'pull-up': ['eGo4IYlbE5g', 'poyr8KenUfc', 'XB_7En-zf_M'],
  'row': ['OYUxXMGVuuU', 'aXlxWq1Tz1I'],
  'squat': ['ultWZbUMPL8', 'aclHkVaku9U'],
  'romanian deadlift': ['I6a_9bumsyM'],
  'deadlift': ['op9kVnSso6Q', 'AweC3UaM14o', 'ytGaGIn3SjE'],
  'bench press': ['vcBig73ojpE', 'rT7DgCr-3pg', '4Y2ZdHCOXok'],
  'bicep curl': ['ykJmrZ5v0Oo', 'in7PaeYlhrM'],
  'neck curl': ['sMjiFV0III4'],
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
