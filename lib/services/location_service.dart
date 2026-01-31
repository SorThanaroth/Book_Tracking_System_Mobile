import 'dart:convert';
import 'package:http/http.dart' as http;

enum LocationType {
  home,
  shelf,
  table,
}

class Location {
  final String id;
  final String token;
  final String name;
  final String description;
  final LocationType type;
  final DateTime createdAt;
  final DateTime updatedAt;

  Location({
    required this.id,
    required this.token,
    required this.name,
    required this.description,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'],
      token: json['token'],
      name: json['name'],
      description: json['description'],
      type: _parseLocationType(json['type']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  static LocationType _parseLocationType(String type) {
    switch (type.toLowerCase()) {
      case 'home':
        return LocationType.home;
      case 'shelf':
        return LocationType.shelf;
      case 'table':
        return LocationType.table;
      default:
        throw Exception('Unknown location type: $type');
    }
  }

  String get typeString {
    switch (type) {
      case LocationType.home:
        return 'Home';
      case LocationType.shelf:
        return 'Shelf';
      case LocationType.table:
        return 'Table';
    }
  }
}

class LocationService {
  static const String baseUrl = 'https://09m5ce57m2.execute-api.us-east-1.amazonaws.com';
  String? _authToken;

  void setAuthToken(String token) {
    _authToken = token;
  }

  Map<String, String> get _headers {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }

    return headers;
  }

  // Get location by token (scanned from QR code)
  Future<Location> getLocationByToken(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/locations/token/$token'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Location.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Location not found with this token');
      } else {
        throw Exception('Failed to load location: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching location: $e');
    }
  }

  // Get location by ID
  Future<Location> getLocationById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/locations/$id'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Location.fromJson(data);
      } else {
        throw Exception('Failed to load location: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching location: $e');
    }
  }

  // Get all locations
  Future<List<Location>> getAllLocations() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/locations'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Location.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load locations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching locations: $e');
    }
  }

  // Create new location
  Future<Location> createLocation({
    required String name,
    required String description,
    required LocationType type,
    String? token,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/locations'),
        headers: _headers,
        body: json.encode({
          'name': name,
          'description': description,
          'type': type.toString().split('.').last,
          if (token != null) 'token': token,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return Location.fromJson(data);
      } else {
        throw Exception('Failed to create location: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating location: $e');
    }
  }

  // Update location
  Future<Location> updateLocation(
      String id, {
        String? name,
        String? description,
        LocationType? type,
      }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (description != null) body['description'] = description;
      if (type != null) body['type'] = type.toString().split('.').last;

      final response = await http.put(
        Uri.parse('$baseUrl/locations/$id'),
        headers: _headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Location.fromJson(data);
      } else {
        throw Exception('Failed to update location: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating location: $e');
    }
  }

  // Delete location
  Future<void> deleteLocation(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/locations/$id'),
        headers: _headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete location: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting location: $e');
    }
  }
}