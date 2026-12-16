import 'dart:async';
import 'dart:convert';
import 'dart:io' show TlsException;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../domain/store_builds.dart';

const _patience = Duration(seconds: 5);

Future<StoreBuilds?> fetchStoreBuilds(
  http.Client client,
  String backendUrl,
  TargetPlatform platform,
) async {
  try {
    final response = await client
        .get(Uri.parse('$backendUrl/api/oc/builds'))
        .timeout(_patience);
    if (response.statusCode != 200) return null;
    final body = jsonDecode(response.body);
    final key = platform == TargetPlatform.iOS ? 'ios' : 'android';
    final builds = body is Map ? body[key] : null;
    return switch (builds) {
      {'newest': final int newest, 'minimum': final int minimum} => StoreBuilds(
        newest: newest,
        minimum: minimum,
      ),
      _ => null,
    };
  } on TimeoutException {
    return null;
  } on http.ClientException {
    return null;
  } on FormatException {
    return null;
  } on TlsException {
    return null;
  }
}
