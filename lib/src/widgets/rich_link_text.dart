import 'package:flutter/gestures.dart';
import 'package:lichess_mobile/src/widgets/network_image.dart';
import 'package:material_ui/material_ui.dart';

typedef LinkCallback = void Function(LinkableElement link);

/// A widget that renders [text] with URLs, email addresses and user tags
/// turned into tappable links.
class const RichLinkText({
  super.key,
  required final String text,
  final List<Linkifier> linkifiers = defaultLinkifiers,
  final LinkCallback? onOpen,
  final TextStyle? style,
  final TextStyle? linkStyle,
  final TextAlign textAlign = TextAlign.start,
  final TextDirection? textDirection,
  final int? maxLines,
  final TextOverflow overflow = TextOverflow.clip,
  final TextScaler? textScaler,

  /// Whether links to images hosted on lichess.org, imgur, giphy, postimg or ibb are shown as the
  /// image they point to instead of as a link, as lichess.org does (see [embeddedImageUrl]).
  final bool embedImages = false,

  /// Appended after the text, inside the same paragraph. For a caller that overlays something on
  /// the last line, such as a timestamp, and needs to reserve room for it.
  final InlineSpan? trailing,
}) extends StatefulWidget {
  @override
  State<RichLinkText> createState() => _RichLinkTextState();
}

class _RichLinkTextState() extends State<RichLinkText> {
  late List<LinkifyElement> _elements;
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _elements = linkify(widget.text, linkifiers: widget.linkifiers);
    _createRecognizers();
  }

  @override
  void didUpdateWidget(RichLinkText oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Not on onOpen: a recognizer's onTap reads widget.onOpen when tapped, so a new callback does
    // not need a new recognizer. Every caller passes an inline closure, so including it here would
    // relink the text on every parent rebuild.
    if (oldWidget.text != widget.text ||
        oldWidget.linkifiers != widget.linkifiers ||
        (oldWidget.onOpen == null) != (widget.onOpen == null)) {
      _disposeRecognizers();
      _elements = linkify(widget.text, linkifiers: widget.linkifiers);
      _createRecognizers();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _createRecognizers() {
    if (widget.onOpen == null) return;
    for (final element in _elements) {
      if (element is LinkableElement) {
        _recognizers.add(TapGestureRecognizer()..onTap = () => widget.onOpen!(element));
      }
    }
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    final defaultStyle = widget.style ?? DefaultTextStyle.of(context).style;
    final linkStyle =
        widget.linkStyle ??
        defaultStyle.copyWith(
          color: ColorScheme.of(context).primary,
          decoration: TextDecoration.none,
        );

    final children = <InlineSpan>[];
    var recognizerIndex = 0;
    for (final element in _elements) {
      final imageUrl = widget.embedImages && element is UrlElement
          ? embeddedImageUrl(element.url)
          : null;
      if (element is LinkableElement && imageUrl != null) {
        final onTap = widget.onOpen != null ? _recognizers[recognizerIndex++].onTap : null;
        children.add(
          WidgetSpan(
            child: GestureDetector(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: _kEmbeddedImageMaxHeight),
                child: HttpNetworkImageWidget(
                  imageUrl,
                  fit: .contain,
                  semanticLabel: element.url,
                  errorBuilder: (_, _, _) => Text(element.text, style: linkStyle),
                ),
              ),
            ),
          ),
        );
      } else if (element is LinkableElement) {
        children.add(
          TextSpan(
            text: element.text,
            style: linkStyle,
            recognizer: widget.onOpen != null ? _recognizers[recognizerIndex++] : null,
          ),
        );
      } else {
        children.add(TextSpan(text: element.text, style: defaultStyle));
      }
    }

    final trailing = widget.trailing;
    return Text.rich(
      TextSpan(children: trailing == null ? children : [...children, trailing]),
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      textScaler: widget.textScaler,
    );
  }
}

const double _kEmbeddedImageMaxHeight = 300;

// Same rules as lila's RawHtml.imgUrl.
final _lichessRegex = RegExp(
  r'^https?://(lichess\.org/(?:assets|files)/[\w/-]+\.(?:webp|jpe?g|png|gif))$',
);
final _imgurRegex = RegExp(r'^https?://(?:i\.)?imgur\.com/(\w+)(?:\.jpe?g|\.png|\.gif)?$');
final _giphyRegex = RegExp(
  r'^https://(?:media\.giphy\.com/media/|giphy\.com/gifs/(?:\w+-)*)(\w+)(?:/giphy\.gif)?$',
);
final _postimgRegex = RegExp(r'^https://(?:i\.)?postimg\.cc/([\w/-]+)(?:\.jpe?g|\.png|\.gif)?$');
final _ibbRegex = RegExp(r'^https?://i\.ibb\.co/\w+/\w+\.(?:jpe?g|png|gif|webp)$');

/// The URL of the image to show in place of a link to [url], or `null` if [url] is not a link to an
/// image on a host that lichess.org embeds (lichess.org itself, imgur, giphy, postimg and ibb).
String? embeddedImageUrl(String url) {
  if (_lichessRegex.firstMatch(url) case final match?) {
    return 'https://${match.group(1)}';
  }
  if (_imgurRegex.firstMatch(url) case final match?) {
    return 'https://i.imgur.com/${match.group(1)}.jpg';
  }
  if (_giphyRegex.firstMatch(url) case final match?) {
    return 'https://media.giphy.com/media/${match.group(1)}/giphy.gif';
  }
  if (_postimgRegex.firstMatch(url) case final match?) {
    return 'https://i.postimg.cc/${match.group(1)}.jpg';
  }
  if (_ibbRegex.hasMatch(url)) return url;
  return null;
}

abstract class LinkifyElement(final String text, [String? originText]) {
  final String originText = originText ?? text;

  @override
  String toString() {
    return '$runtimeType: "$text"';
  }
}

class TextElement(super.text) extends LinkifyElement;

class LinkableElement(String? text, final String url, [String? originText]) extends LinkifyElement {
  this : super(text ?? url, originText);
}

class UrlElement(String url, [String? text, String? originText]) extends LinkableElement {
  this : super(text, url, originText);
}

class EmailElement(final String emailAddress) extends LinkableElement {
  this : super(emailAddress, 'mailto:$emailAddress');
}

class UserTagElement(final String userTag) extends LinkableElement {
  this : super(userTag, userTag);
}

abstract class const Linkifier() {
  List<LinkifyElement> parse(List<LinkifyElement> elements);
}

// The last alternative links bare domains such as "lichess.org/team". A dot followed by another
// label continues the address, whereas a sentence-ending period stays outside the link.
final _urlRegex = RegExp(
  r'^(.*?)(https?:\/\/\S+|www\.\S+|'
  r'(?<![\w/@.-])[a-z]\w{1,15}\.(?:\w{1,15}\.){0,2}(?:com|org|edu)(?!\.\w|-)'
  r'(?::\d+)?(?:[/?#]\S*)?(?![\w/~$&*+=#@%]|:\d))',
  caseSensitive: false,
  dotAll: true,
);

final _protocolRegex = RegExp(r'^https?:\/\/', caseSensitive: false);

final _trailingPunctRegex = RegExp(r'[.,;:!?)]$');

final _mailtoRegex = RegExp('^mailto:', caseSensitive: false);

final _wordBoundaryRegex = RegExp(r'[\w@]$');

class const UrlLinkifier() extends Linkifier {
  @override
  List<LinkifyElement> parse(List<LinkifyElement> elements) {
    final result = <LinkifyElement>[];

    for (final element in elements) {
      if (element is! TextElement) {
        result.add(element);
        continue;
      }

      final match = _urlRegex.firstMatch(element.text);
      if (match == null) {
        result.add(element);
        continue;
      }

      final remaining = element.text.replaceFirst(match.group(0)!, '');

      if (match.group(1)?.isNotEmpty ?? false) {
        result.add(TextElement(match.group(1)!));
      }

      if (match.group(2)?.isNotEmpty ?? false) {
        var matchedUrl = match.group(2)!;
        final originText = matchedUrl;
        var trailing = '';

        while (true) {
          final punct = _trailingPunctRegex.firstMatch(matchedUrl);
          if (punct == null) break;
          if (punct.group(0)! == ')' && !_hasUnbalancedTrailingParens(matchedUrl)) break;
          trailing = punct.group(0)! + trailing;
          matchedUrl = matchedUrl.substring(0, matchedUrl.length - 1);
        }

        final fullUrl = matchedUrl.startsWith(_protocolRegex) ? matchedUrl : 'http://$matchedUrl';
        final displayText = fullUrl.replaceFirst(_protocolRegex, '');

        result.add(UrlElement(fullUrl, displayText, originText));

        if (trailing.isNotEmpty) {
          result.add(TextElement(trailing));
        }
      }

      if (remaining.isNotEmpty) {
        result.addAll(parse([TextElement(remaining)]));
      }
    }

    return result;
  }
}

bool _hasUnbalancedTrailingParens(String url) {
  var balance = 0;
  for (final char in url.split('')) {
    if (char == '(') {
      balance++;
    } else if (char == ')') {
      balance--;
    }
  }
  return balance < 0;
}

final _emailRegex = RegExp(
  r'^(.*?)((?:mailto:)?[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,})',
  caseSensitive: false,
  dotAll: true,
);

class const EmailLinkifier() extends Linkifier {
  @override
  List<LinkifyElement> parse(List<LinkifyElement> elements) {
    final result = <LinkifyElement>[];

    for (final element in elements) {
      if (element is! TextElement) {
        result.add(element);
        continue;
      }

      final match = _emailRegex.firstMatch(element.text);
      if (match == null) {
        result.add(element);
        continue;
      }

      final remaining = element.text.replaceFirst(match.group(0)!, '');

      if (match.group(1)?.isNotEmpty ?? false) {
        result.add(TextElement(match.group(1)!));
      }

      if (match.group(2)?.isNotEmpty ?? false) {
        final email = match.group(2)!.replaceFirst(_mailtoRegex, '');
        result.add(EmailElement(email));
      }

      if (remaining.isNotEmpty) {
        result.addAll(parse([TextElement(remaining)]));
      }
    }

    return result;
  }
}

// Same rule as lila's UserName.atRegex.
final _userTagRegex = RegExp(
  r'^(.*?)(@[\w-]{2,30}(?![@\w-]|\.\w))',
  caseSensitive: false,
  dotAll: true,
);

class const UserTagLinkifier() extends Linkifier {
  @override
  List<LinkifyElement> parse(List<LinkifyElement> elements) {
    final result = <LinkifyElement>[];

    for (final element in elements) {
      if (element is! TextElement) {
        result.add(element);
        continue;
      }

      var match = _userTagRegex.firstMatch(element.text);
      if (match == null) {
        result.add(element);
        continue;
      }

      var textRemaining = element.text.replaceFirst(match.group(0)!, '');
      final preText = StringBuffer();

      while (match?.group(1)?.contains(_wordBoundaryRegex) ?? false) {
        preText.write(match!.group(0));
        match = _userTagRegex.firstMatch(textRemaining);
        if (match == null) {
          preText.write(textRemaining);
          textRemaining = '';
        } else {
          textRemaining = textRemaining.replaceFirst(match.group(0)!, '');
        }
      }

      if (preText.isNotEmpty || (match?.group(1)?.isNotEmpty ?? false)) {
        result.add(TextElement(preText.toString() + (match?.group(1) ?? '')));
      }

      if (match?.group(2)?.isNotEmpty ?? false) {
        result.add(UserTagElement(match!.group(2)!));
      }

      if (textRemaining.isNotEmpty) {
        result.addAll(parse([TextElement(textRemaining)]));
      }
    }

    return result;
  }
}

const List<Linkifier> defaultLinkifiers = [UrlLinkifier(), EmailLinkifier()];

List<LinkifyElement> linkify(String text, {List<Linkifier> linkifiers = defaultLinkifiers}) {
  if (text.isEmpty) {
    return [];
  }

  var elements = <LinkifyElement>[TextElement(text)];

  for (final linkifier in linkifiers) {
    elements = linkifier.parse(elements);
  }

  return elements;
}
