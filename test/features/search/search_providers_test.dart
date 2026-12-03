import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/features/catalog/domain/entities.dart';
import 'package:kaycast/features/search/presentation/search_providers.dart';

Channel channel(String id, List<String> categories) => Channel(
      id: id,
      name: id,
      countryCode: 'TZ',
      categories: categories,
      streams: const [StreamSource(url: 'https://a/s.m3u8')],
    );

void main() {
  test('cartoon channels are labelled Cartoons', () {
    expect(categoryLabel('animation'), 'Cartoons');
    expect(categoryLabel('news'), 'News');
  });

  test('lists every category, most common first', () {
    final channels = [
      for (var i = 0; i < 9; i++) channel('n$i', ['category$i', 'news']),
      channel('cartoon', ['animation']),
    ];
    final categories = topCategories(channels);
    expect(categories.first, 'news');
    expect(categories, contains('animation'));
    expect(categories, hasLength(11));
  });
}
