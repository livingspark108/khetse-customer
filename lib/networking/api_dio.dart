import 'dart:convert';

import 'package:dio/dio.dart';

final RegExp _leadingHtmlComments = RegExp(r'^\s*(?:<!--[\s\S]*?-->\s*)+');

/// Decodes a JSON response, ignoring any HTML comments printed before it.
///
/// The backend currently prints an HTML comment before every response, which is
/// not valid JSON. Responses without one are decoded as usual.
dynamic decodeApiJson(String text) =>
    jsonDecode(text.replaceFirst(_leadingHtmlComments, ''));

/// Creates the client to use for calls to the backend.
Dio createDio() =>
    Dio()..transformer = SyncTransformer(jsonDecodeCallback: decodeApiJson);
