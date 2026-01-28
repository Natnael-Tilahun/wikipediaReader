import 'titles_set.dart';

class Summary {
  /// Returns a new [Summary] instance.
  Summary({
    required this.titles,
    required this.pageid,
    required this.extract,
    required this.extractHtml,
    required this.lang,
    required this.dir,
    this.url,
    this.description,
    this.thumbnail,
    this.originalImage,
  });

  ///
  TitlesSet titles;

  /// The page ID
  int pageid;

  /// First several sentences of an article in plain text
  String extract;

  /// First several sentences of an article in simple HTML format
  String extractHtml;

  /// Url to the article on Wikipedia
  String? url;

  /// The page language code
  String lang;

  /// The page language direction code
  String dir;

  /// Wikidata description for the page
  String? description;

  /// Main thumbnail for the page
  ImageInfo? thumbnail;

  /// Original image for the page
  ImageInfo? originalImage;

  /// Returns a new [Summary] instance
  static Summary fromJson(Map<String, Object?> json) {
    return switch (json) {
      {
        'titles': final Map<String, Object?> titles,
        'pageid': final int pageid,
        'extract': final String extract,
        'extract_html': final String extractHtml,
        'lang': final String lang,
        'dir': final String dir,
        'content_urls': {'desktop': {'page': final String url}},
      } =>
        Summary(
          titles: TitlesSet.fromJson(titles),
          pageid: pageid,
          extract: extract,
          extractHtml: extractHtml,
          lang: lang,
          dir: dir,
          url: url,
          description: json['description'] as String?,
          thumbnail: json['thumbnail'] != null
              ? ImageInfo.fromJson(json['thumbnail'] as Map<String, Object?>)
              : null,
          originalImage: json['originalimage'] != null
              ? ImageInfo.fromJson(
                  json['originalimage'] as Map<String, Object?>,
                )
              : null,
        ),
      _ => throw FormatException('Could not deserialize Summary, json=$json'),
    };
  }

  @override
  String toString() =>
      'Summary['
      'titles=$titles, '
      'pageid=$pageid, '
      'extract=$extract, '
      'extractHtml=$extractHtml, '
      'lang=$lang, '
      'dir=$dir, '
      'description=$description, '
      'thumbnail=$thumbnail, '
      'originalImage=$originalImage'
      ']';
}

class ImageInfo {
  final String source;
  final int width;
  final int height;

  ImageInfo({required this.source, required this.width, required this.height});

  static ImageInfo fromJson(Map<String, Object?> json) {
    return ImageInfo(
      source: json['source'] as String,
      width: json['width'] as int,
      height: json['height'] as int,
    );
  }

  @override
  String toString() =>
      'ImageInfo(source=$source, width=$width, height=$height)';
}
