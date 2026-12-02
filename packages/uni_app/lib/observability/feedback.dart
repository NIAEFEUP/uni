import 'dart:convert';

import 'dart:typed_data';

import 'package:image/image.dart' as image;
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:uni/observability/sentry_delivery.dart';

abstract final class FeedbackSubmission {
  static const maxImages = 5;

  static Uint8List sanitizeImage(Uint8List bytes) {
    final decoded = image.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException('Unreadable image');
    }
    final oriented = image.bakeOrientation(decoded);
    final resized = oriented.width > 1600 || oriented.height > 1600
        ? image.copyResize(
            oriented,
            width: oriented.width >= oriented.height ? 1600 : null,
            height: oriented.height > oriented.width ? 1600 : null,
          )
        : oriented;
    final pixels = resized.getBytes(order: image.ChannelOrder.rgb);
    final clean = image.Image.fromBytes(
      width: resized.width,
      height: resized.height,
      bytes: pixels.buffer,
      bytesOffset: pixels.offsetInBytes,
      numChannels: 3,
    );
    return image.encodeJpg(clean, quality: 85);
  }

  static Future<void> send({
    required SentryId reference,
    required String message,
    required String category,
    required List<Uint8List> images,
    String? email,
    String? diagnostics,
  }) async {
    if (uniSentryDsn.isEmpty) {
      throw StateError('Feedback endpoint unavailable');
    }
    if (message.runes.length > 4096 || images.length > maxImages) {
      throw const FormatException('Feedback exceeds allowed limits');
    }
    final options = SentryOptions(dsn: uniSentryDsn);
    final delivery = SentryDelivery(options);
    try {
      final event = SentryEvent(
        eventId: reference,
        type: 'feedback',
        platform: 'dart',
        environment: sentryEnvironment,
        tags: {'report.type': category},
        contexts: Contexts(
          feedback: SentryFeedback(message: message, contactEmail: email),
        ),
      );
      final envelope = SentryEnvelope.fromEvent(
        event,
        options.sdk,
        attachments: [
          for (final (index, bytes) in images.indexed)
            SentryAttachment.fromUint8List(
              bytes,
              'image-${index + 1}.jpg',
              contentType: 'image/jpeg',
            ),
          if (diagnostics != null)
            SentryAttachment.fromUint8List(
              Uint8List.fromList(utf8.encode(diagnostics)),
              'diagnostics.txt',
              contentType: 'text/plain',
            ),
        ],
      );
      if (await delivery.send(envelope) != reference) {
        throw StateError('Feedback was rejected');
      }
    } finally {
      delivery.close();
    }
  }
}
