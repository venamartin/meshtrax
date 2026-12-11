import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/message_facts.dart';
import 'package:meshtrax/helpers/youtube_link.dart';

void main() {
  const id = 'dQw4w9WgXcQ';

  test('the links YouTube\'s Share button and browsers give', () {
    for (final link in [
      'https://youtu.be/$id',
      'https://youtu.be/$id?si=Xb1-2c_3',
      'https://www.youtube.com/watch?v=$id',
      'https://www.youtube.com/watch?v=$id&t=42s',
      'https://www.youtube.com/watch?feature=shared&v=$id',
      'https://m.youtube.com/watch?v=$id',
      'https://music.youtube.com/watch?v=$id&list=RD',
      'https://youtube.com/shorts/$id?si=abc',
      'https://www.youtube.com/live/$id',
      'https://www.youtube.com/embed/$id',
      'http://youtube.com/watch?v=$id',
      'HTTPS://YOUTU.BE/$id',
    ]) {
      final found = YouTubeLink.find(link);
      expect(found?.videoId, id, reason: link);
      expect(found?.url, link, reason: link);
    }
  });

  test('a link in a sentence, and the url that opens', () {
    final found = YouTubeLink.find('Watch this: https://youtu.be/$id!');
    expect(found?.videoId, id);
    expect(found?.url, 'https://youtu.be/$id');

    final inBrackets = YouTubeLink.find(
      '(https://www.youtube.com/watch?v=$id).',
    );
    expect(inBrackets?.url, 'https://www.youtube.com/watch?v=$id');

    final noScheme = YouTubeLink.find('www.youtube.com/watch?v=$id');
    expect(noScheme?.url, 'https://www.youtube.com/watch?v=$id');

    expect(
      YouTubeLink.find('**https://youtu.be/$id**')?.url,
      'https://youtu.be/$id',
    );
    expect(
      YouTubeLink.find('<https://youtu.be/$id>')?.url,
      'https://youtu.be/$id',
    );
  });

  test('the text around the link, which shows above the picture', () {
    String? other(String text) => YouTubeLink.find(text)?.otherText;
    expect(other('https://youtu.be/$id'), '');
    expect(other('  https://youtu.be/$id  '), '');
    expect(other('Watch this: https://youtu.be/$id!'), 'Watch this:');
    expect(other('Look https://youtu.be/$id at 2:10'), 'Look at 2:10');
    expect(other('Look\nhttps://youtu.be/$id\nfunny'), 'Look\nfunny');
    expect(other('https://youtu.be/$id\n\nfunny'), 'funny');
    expect(other('(https://www.youtube.com/watch?v=$id).'), '');
    expect(other('**https://youtu.be/$id**'), '');
    expect(other('See <https://youtu.be/$id>'), 'See');
    expect(
      other('https://youtu.be/$id and https://youtu.be/aaaaaaaaaaa'),
      'and https://youtu.be/aaaaaaaaaaa',
      reason: 'only the first moves under the picture',
    );
  });

  test('the first v= is the video YouTube plays', () {
    expect(
      YouTubeLink.find('https://www.youtube.com/watch?v=$id&v=aaaaaaaaaaa')
          ?.videoId,
      id,
    );
  });

  test('under the picture: the video alone, however it was shared', () {
    for (final link in [
      'https://youtu.be/$id',
      'https://youtu.be/$id?si=Xb1-2c_3',
      'https://www.youtube.com/watch?v=$id&list=PLx8mQ2kTqW9fz&index=3',
      'https://m.youtube.com/watch?feature=shared&v=$id',
      'https://www.youtube.com/live/$id',
    ]) {
      final found = YouTubeLink.find(link)!;
      expect(found.label, 'youtu.be/$id', reason: link);
      expect(found.isShort, isFalse, reason: link);
      expect(found.url, link, reason: 'a tap opens the link as written');
    }
    final short = YouTubeLink.find(
      'https://youtube.com/shorts/R-SBjl6Q-gI?is=yBgM7FZ6xnhoOfOL',
    )!;
    expect(short.isShort, isTrue);
    expect(short.label, 'youtube.com/shorts/R-SBjl6Q-gI');
    const at = 'https://i.ytimg.com/vi/R-SBjl6Q-gI';
    expect(short.pictureUrls, [
      '$at/oardefault.jpg',
      '$at/oar2.jpg',
      '$at/frame0.jpg',
      '$at/hqdefault.jpg',
    ], reason: 'tall stills first, best first; the wide one last');
    expect(YouTubeLink.find('https://youtu.be/$id')!.pictureUrls, [
      'https://i.ytimg.com/vi/$id/hqdefault.jpg',
    ], reason: 'a video that isn\'t a Short is only asked for the wide one');
  });

  test('a start time shows after the video', () {
    String? label(String query) =>
        YouTubeLink.find('https://www.youtube.com/watch?v=$id&$query')?.label;
    expect(label('t=42'), 'youtu.be/$id · 0:42');
    expect(label('t=42s'), 'youtu.be/$id · 0:42');
    expect(label('t=1m30s'), 'youtu.be/$id · 1:30');
    expect(label('t=605'), 'youtu.be/$id · 10:05');
    expect(label('t=1h2m3s'), 'youtu.be/$id · 1:02:03');
    expect(label('start=90'), 'youtu.be/$id · 1:30');
    expect(label('t=0'), 'youtu.be/$id', reason: 'from the top');
    expect(label('t=soon'), 'youtu.be/$id');
    expect(label('t=86400'), 'youtu.be/$id', reason: 'longer than any video');
    expect(label('t=9999999999999'), 'youtu.be/$id', reason: 'no overflow');
    expect(label('t=99999999999999999'), 'youtu.be/$id');
    expect(label('t=23h59m59s'), 'youtu.be/$id · 23:59:59');
    expect(
      YouTubeLink.find('https://youtu.be/$id?t=42')?.start,
      const Duration(seconds: 42),
    );
  });

  test('a query that can\'t be read costs the start time, not the row', () {
    // A `%` code that isn't UTF-8, as when a message is cut mid-letter:
    // Uri.queryParameters throws on these.
    for (final link in [
      'https://youtu.be/$id?x=%FF',
      'https://www.youtube.com/watch?v=$id&ab_channel=Caf%E9',
      'https://www.youtube.com/watch?v=$id&ab_channel=%E3%81%95%E3%81',
      'https://youtu.be/$id?t=42&x=%E3',
    ]) {
      final found = YouTubeLink.find(link);
      expect(found?.videoId, id, reason: link);
      expect(found?.start, isNull, reason: link);
      expect(found?.label, 'youtu.be/$id', reason: link);
      expect(MessageFacts.of('look $link').youTube?.videoId, id);
    }
  });

  test('only the video\'s own still goes to YouTube', () {
    expect(
      YouTubeLink.find('https://youtu.be/$id?si=private')?.thumbnailUrl,
      'https://i.ytimg.com/vi/$id/hqdefault.jpg',
    );
  });

  test('no thumbnail for what isn\'t a video link', () {
    for (final text in [
      'youtube is great',
      'https://www.youtube.com/@SomeChannel',
      'https://www.youtube.com/playlist?list=PL1234567890',
      'https://www.youtube.com/watch?v=short',
      'https://youtu.be/${id}toolong',
      'https://notyoutube.com/watch?v=$id',
      'https://youtu.be.evil.example/$id',
      'mail me at x@youtu.be/$id',
      'youtu.be/$id',
      'https://www.youtube.com/embed/videoseries?list=PL1234567890',
      'https://www.youtube.com/embed/live_stream?channel=UC12345',
      'https://www.google.com/url?q=https://www.youtube.com/watch?v=$id',
    ]) {
      expect(YouTubeLink.find(text), isNull, reason: text);
    }
  });

  test('a GIF wins: one picture per message', () {
    final facts = MessageFacts.of('g:abcdefghijkl0 https://youtu.be/$id');
    expect(facts.gifId, isNotNull);
    expect(facts.youTube, isNull);
    expect(MessageFacts.of('https://youtu.be/$id').youTube?.videoId, id);
  });
}
