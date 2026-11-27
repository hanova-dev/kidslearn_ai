import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../app/app_config.dart';
import '../core/errors/illustration_failure.dart';
import '../data/models/scene_image.dart';
import 'illustration_service.dart';

/// [IllustrationService] that calls FLUX.1 schnell on Cloudflare Workers AI (decision 012).
class FluxIllustrator implements IllustrationService {
  FluxIllustrator({
    required this.accountId,
    required this.apiToken,
    http.Client? client,
    this.retryDelay = const Duration(seconds: 1),
  }) : _client = client ?? http.Client();

  final String accountId;
  final String apiToken;
  final http.Client _client;

  /// Wait before retry 1; retry 2 waits twice as long (FR-ILLUS-04).
  final Duration retryDelay;

  // ── Same style text for every scene (FR-ILLUS-01, decision 043) ──
  static const String styleText =
      "Children's picture-book cartoon illustration, clean bold outlines, "
      'flat bright colours, simple rounded shapes, gentle and friendly. '
      'Every character looks exactly as described, with every detail. '
      'A wordless picture: no writing, letters, titles, labels or signatures.';

  /// The API accepts at most this many prompt characters.
  static const int maxPromptLength = 2048;

  // ── Only the characters in this picture (decision 032) ──
  /// The sheet lines ("The fox: …") whose animal is named in [scenePrompt]; the whole sheet if none match.
  static String sheetFor(String scenePrompt, String characterSheet) {
    final kept = linesFor(scenePrompt, characterSheet);
    if (kept.isEmpty) {
      return characterSheet;
    }
    return kept.join(' ');
  }

  /// The sheet lines whose animal is named in [scenePrompt]; empty when none match.
  static List<String> linesFor(String scenePrompt, String characterSheet) {
    final scene = scenePrompt.toLowerCase();
    final kept = <String>[];
    for (final line in characterSheet.split('\n')) {
      final colon = line.indexOf(':');
      if (colon <= 0) {
        continue;
      }
      final animal = line
          .substring(0, colon)
          .toLowerCase()
          .replaceFirst('the ', '')
          .trim();
      if (animal.isNotEmpty && scene.contains(animal)) {
        kept.add(line.trim());
      }
    }
    return kept;
  }

  // ── "two characters": how many are in the picture, in words up to five ──
  static String countText(int count) {
    const words = ['', 'one', 'two', 'three', 'four', 'five'];
    if (count == 1) {
      return 'one character';
    }
    if (count < words.length) {
      return '${words[count]} characters';
    }
    return '$count characters';
  }

  // ── Build the full prompt ──
  /// Style text, then the characters for this picture (with how many), then the scene, cut to [maxPromptLength].
  static String buildPrompt(String scenePrompt, String characterSheet) {
    final kept = linesFor(scenePrompt, characterSheet);
    var characters = 'Characters: $characterSheet';
    if (kept.isNotEmpty) {
      characters =
          'Exactly ${countText(kept.length)} in this picture and nobody else: '
          '${kept.join(' ')}';
    }
    final prompt = '$styleText $characters Scene: $scenePrompt';
    if (prompt.length <= maxPromptLength) {
      return prompt;
    }
    return prompt.substring(0, maxPromptLength);
  }

  @override
  Future<SceneImage> renderScene(
    String scenePrompt,
    String characterSheet,
    int seed,
  ) async {
    if (accountId.isEmpty || apiToken.isEmpty) {
      throw const IllustrationFailure('Pictures are not set up on this phone.');
    }
    final url =
        '${AppConfig.cloudflareAccountsUrl}/$accountId/ai/run/'
        '${AppConfig.imageModelId}';
    final body = jsonEncode({
      'prompt': buildPrompt(scenePrompt, characterSheet),
      'steps': AppConfig.imageSteps,
    });

    // ── Call Cloudflare API, retrying failed calls ──
    var problem = 'The picture could not be drawn.';
    for (var attempt = 0; attempt <= AppConfig.maxRetries; attempt++) {
      if (attempt > 0) {
        await Future.delayed(retryDelay * attempt);
      }
      try {
        final response = await _client
            .post(
              Uri.parse(url),
              headers: {
                'Authorization': 'Bearer $apiToken',
                'Content-Type': 'application/json',
              },
              body: body,
            )
            .timeout(AppConfig.requestTimeout);
        if (response.statusCode == 200) {
          return _readImage(response.body);
        }
        if (response.statusCode == 401 || response.statusCode == 403) {
          throw const IllustrationFailure('The picture key is not working.');
        }
        problem = 'The picture helper is busy.';
      } on TimeoutException {
        problem = 'The picture helper took too long.';
      } on http.ClientException {
        problem = 'No internet for pictures.';
      }
    }
    throw IllustrationFailure(problem);
  }

  // ── Read base64 image ──
  SceneImage _readImage(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
      final result = decoded['result'] as Map<String, dynamic>;
      return SceneImage(
        bytes: base64Decode(result['image'] as String),
        source: 'FLUX',
        fileExtension: 'jpg',
      );
    } on FormatException {
      throw const IllustrationFailure('The picture came back broken.');
    } on TypeError {
      throw const IllustrationFailure('The picture came back broken.');
    }
  }
}
