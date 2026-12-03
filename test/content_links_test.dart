import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/library/presentation/library_screens.dart';
import 'package:maxx/features/supplements/presentation/supplement_screens.dart';

/// Content rules from the December 2026 brief. The URLs themselves were
/// checked with `tool/verify_links.sh`; these tests keep the seed honest.
void main() {
  final seed = demoSeed();
  final youtubeId = RegExp(r'^[A-Za-z0-9_-]{11}$');

  test('every supplement has an https product link and no price', () {
    final rows = seed['supplement_catalog']!;
    expect(rows, isNotEmpty);
    for (final row in rows) {
      final name = readString(row, 'name');
      expect(
        readString(row, 'buy_link'),
        startsWith('https://'),
        reason: name,
      );
      final keys = row.keys.map((key) => key.toLowerCase());
      expect(keys.where((key) => key.contains('price')), isEmpty, reason: name);
      expect(
        row.values.whereType<String>().where((value) => value.contains(r'$')),
        isEmpty,
        reason: '$name must not show a price',
      );
    }
  });

  test('every book has an https link', () {
    for (final row in seed['library_books']!) {
      expect(readString(row, 'buy_link'), startsWith('https://'));
    }
  });

  test('videos and podcasts have valid YouTube ids', () {
    final rows = seed['library_videos']!;
    for (final row in rows) {
      expect(readString(row, 'youtube_id'), matches(youtubeId));
    }
    expect(libraryItemsFor(LibraryTab.listening, rows), hasLength(4));
    expect(libraryItemsFor(LibraryTab.watching, rows), hasLength(3));
  });

  test('exercises with a video use valid ids; gym lifts have a home swap', () {
    final rows = seed['exercises']!;
    for (final row in rows) {
      final id = readString(row, 'youtube_id');
      if (id.isNotEmpty) expect(id, matches(youtubeId));
      final swap = readString(row, 'home_swap');
      if (swap.isNotEmpty) {
        expect(readString(row, 'home_swap_youtube_id'), matches(youtubeId));
      }
    }
    final swaps = {
      for (final row in rows)
        if (readString(row, 'home_swap').isNotEmpty) readString(row, 'name'),
    };
    expect(
      swaps,
      containsAll(['Squat', 'Deadlift', 'Overhead Press', 'Pull-up']),
    );
  });

  test('supplement filter chips match category or goal tags', () {
    final rows = seed['supplement_catalog']!;
    int count(String filter) =>
        rows.where((row) => supplementMatches(row, filter)).length;
    expect(count('All'), rows.length);
    for (final chip in [
      'Testosterone',
      'Sleep',
      'Focus',
      'Recovery',
      'Skin',
      'Jaw',
      'Energy',
    ]) {
      expect(count(chip), greaterThan(0), reason: chip);
    }
  });
}
