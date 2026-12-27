import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/visit_route.dart';
import 'api_exception.dart';
import 'mapbox_config.dart';

/// The way by car between two points, from the Mapbox Directions API.
class DirectionsService {
  DirectionsService({
    http.Client? client,
    this.token = mapboxToken,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String token;
  final Duration timeout;

  Future<VisitRoute> route(LatLng from, LatLng to) async {
    if (token.isEmpty) {
      throw const ApiException('لم تُفعّل خدمة الخرائط في هذه النسخة.');
    }
    // Mapbox wants the longitude first.
    final points =
        '${from.longitude},${from.latitude};${to.longitude},${to.latitude}';
    final options = {
      'geometries': 'geojson',
      'overview': 'full',
      'steps': 'true',
      'language': 'ar',
      'access_token': token,
    };
    final path = '/directions/v5/mapbox/driving/$points';
    final url = Uri.https('api.mapbox.com', path, options);
    final response = await _get(url);
    if (response.statusCode != 200) {
      debugPrint('Mapbox directions answered ${response.statusCode}');
      throw ApiException('تعذر تحميل الطريق (رمز ${response.statusCode}).');
    }
    return _firstRoute(response);
  }

  Future<http.Response> _get(Uri url) async {
    try {
      return await _client.get(url).timeout(timeout);
    } on TimeoutException {
      throw const ApiException('انتهت مهلة تحميل الطريق. تأكد من الشبكة.');
    } on http.ClientException {
      // The exception text holds the token, so it is not printed.
      debugPrint('Mapbox directions: no connection');
      throw const ApiException('تعذر تحميل الطريق. تأكد من الاتصال.');
    }
  }

  /// Closes the connections to Mapbox.
  void close() => _client.close();

  VisitRoute _firstRoute(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final routes = data is Map ? data['routes'] : null;
      if (routes is! List || routes.isEmpty || routes.first is! Map) {
        throw const ApiException('لا يوجد طريق معروف إلى هذا المحل.');
      }
      return VisitRoute.fromJson(
        Map<String, dynamic>.from(routes.first as Map),
      );
    } on FormatException catch (error) {
      debugPrint('Mapbox directions: $error');
      throw const ApiException('بيانات الطريق الواردة غير صالحة.');
    }
  }
}
