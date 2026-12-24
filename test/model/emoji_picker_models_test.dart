import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/emoji_picker_models.dart';

void main() {
  test('EmojiData.filterByKeyword matches keywords case-insensitively', () {
    const emojiData = EmojiData(
      categories: [
        Category(id: 'people', name: 'People', emojiIds: ['grin']),
      ],
      emojis: {
        'grin': Emoji(
          id: 'grin',
          name: 'Grinning',
          keywords: {'smile'},
          skins: [Skin(src: 'grin.svg')],
        ),
      },
    );

    final filtered = emojiData.filterByKeyword('SMILE');

    expect(filtered.categories.single.emojiIds, ['grin']);
    expect(filtered.emojis.keys, ['grin']);
  });
}
