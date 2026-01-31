import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum UserRole {
  user,
  librarian,
  admin,
}

enum Department {
  gic,
  gim,
  gci,
  gar,
  gee,
  ggg,
  gtr,
  gti,
  ams,
  wee,
  others,
}

enum LocationType {
  home,
  shelf,
  table,
}

class User {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final UserRole role;
  final Department department;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.department,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      role: _parseUserRole(json['role']),
      department: _parseDepartment(json['department']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  static UserRole _parseUserRole(String role) {
    switch (role.toLowerCase()) {
      case 'user':
        return UserRole.user;
      case 'librarian':
        return UserRole.librarian;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.user;
    }
  }

  static Department _parseDepartment(String dept) {
    switch (dept.toUpperCase()) {
      case 'GIC':
        return Department.gic;
      case 'GIM':
        return Department.gim;
      case 'GCI':
        return Department.gci;
      case 'GAR':
        return Department.gar;
      case 'GEE':
        return Department.gee;
      case 'GGG':
        return Department.ggg;
      case 'GTR':
        return Department.gtr;
      case 'GTI':
        return Department.gti;
      case 'AMS':
        return Department.ams;
      case 'WEE':
        return Department.wee;
      default:
        return Department.others;
    }
  }

  String get departmentString => department.name.toUpperCase();
  String get roleString => role.name.toUpperCase();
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
      token: json['token'] ?? '',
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
        return LocationType.table;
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

  IconData get typeIcon {
    switch (type) {
      case LocationType.home:
        return Icons.home;
      case LocationType.shelf:
        return Icons.shelves;
      case LocationType.table:
        return Icons.table_restaurant;
    }
  }

  Color get typeColor {
    switch (type) {
      case LocationType.home:
        return const Color(0xFF6AB7FB);
      case LocationType.shelf:
        return const Color(0xFF4CAF50);
      case LocationType.table:
        return const Color(0xFFFF9800);
    }
  }
}

class Book {
  final String id;
  final String isbn;
  final String title;
  final String author;
  final String publisher;
  final int publicationYear;
  final String category;
  final String? currentLocationId;
  final Location? currentLocation;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  Book({
    required this.id,
    required this.isbn,
    required this.title,
    required this.author,
    required this.publisher,
    required this.publicationYear,
    required this.category,
    this.currentLocationId,
    this.currentLocation,
    required this.isAvailable,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      isbn: json['isbn'],
      title: json['title'],
      author: json['author'],
      publisher: json['publisher'] ?? 'Unknown',
      publicationYear: json['publicationYear'] ?? 0,
      category: json['category'] ?? 'General',
      currentLocationId: json['currentLocationId'],
      currentLocation: json['currentLocation'] != null
          ? Location.fromJson(json['currentLocation'])
          : null,
      isAvailable: json['isAvailable'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

enum CheckInStatus {
  reading,
  returned,
}

class BookCheckIn {
  final String id;
  final String userId;
  final String bookId;
  final String locationId;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final CheckInStatus status;
  final Book? book;
  final Location? location;
  final User? user;

  BookCheckIn({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.locationId,
    required this.checkInTime,
    this.checkOutTime,
    required this.status,
    this.book,
    this.location,
    this.user,
  });

  factory BookCheckIn.fromJson(Map<String, dynamic> json) {
    return BookCheckIn(
      id: json['id'],
      userId: json['userId'],
      bookId: json['bookId'],
      locationId: json['locationId'],
      checkInTime: DateTime.parse(json['checkInTime']),
      checkOutTime: json['checkOutTime'] != null
          ? DateTime.parse(json['checkOutTime'])
          : null,
      status: json['status'].toString().toLowerCase() == 'reading'
          ? CheckInStatus.reading
          : CheckInStatus.returned,
      book: json['book'] != null ? Book.fromJson(json['book']) : null,
      location: json['location'] != null ? Location.fromJson(json['location']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  String get statusString => status == CheckInStatus.reading ? 'Reading' : 'Returned';

  Duration get readingDuration {
    final endTime = checkOutTime ?? DateTime.now();
    return endTime.difference(checkInTime);
  }

  String get formattedDuration {
    final duration = readingDuration;
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return '$hours hr ${minutes} min';
    }
    return '$minutes min';
  }
}

class ApiService {
  static final ApiService _instance = ApiService._internal();

  factory ApiService() {
    return _instance;
  }

  ApiService._internal();

  static const String baseUrl = 'https://09m5ce57m2.execute-api.us-east-1.amazonaws.com'; // Android emulator

  String? _authToken;
  User? _currentUser;

  void setAuthToken(String token) {
    _authToken = token;
  }

  String? getAuthToken() => _authToken;

  void setCurrentUser(User user) {
    _currentUser = user;
  }

  User? getCurrentUserData() => _currentUser;

  void clearAuth() {
    _authToken = null;
    _currentUser = null;
  }

  Map<String, String> get _headers {
    final headers = {'Content-Type': 'application/json'};
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  // And Point
  Future<Map<String, dynamic>> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
    Department department = Department.others,
  }) async {
    try {
      debugPrint('🚀 Signing up user: $email');
      debugPrint('📍 URL: $baseUrl/auth/register');

      final requestBody = {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phoneNumber': phoneNumber,
        'password': password,
        'department': department.name.toUpperCase(),
      };

      debugPrint('📦 Request body: ${json.encode(requestBody)}');

      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'), // Changed from /auth/signup
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      ).timeout(const Duration(seconds: 15));

      debugPrint('✅ Signup response status: ${response.statusCode}');
      debugPrint('📄 Signup response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        // Handle different response formats
        String? token;
        Map<String, dynamic>? userData;

        if (data['access_token'] != null) {
          token = data['access_token'];
        } else if (data['token'] != null) {
          token = data['token'];
        }

        if (data['user'] != null) {
          userData = data['user'];
        } else if (data['data'] != null && data['data']['user'] != null) {
          userData = data['data']['user'];
        }

        if (token != null) {
          setAuthToken(token);
          await _saveToken(token);
        }

        if (userData != null) {
          setCurrentUser(User.fromJson(userData));
          debugPrint('👤 User saved: ${userData['firstName']} ${userData['lastName']}');
        }

        return data;
      } else if (response.statusCode == 409 || response.statusCode == 400) {
        final error = json.decode(response.body);
        String errorMessage = 'Email or phone already exists';

        if (error['message'] != null) {
          if (error['message'] is List) {
            errorMessage = (error['message'] as List).join(', ');
          } else {
            errorMessage = error['message'];
          }
        }

        throw Exception(errorMessage);
      } else {
        throw Exception('Failed to create account (Status: ${response.statusCode})');
      }
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException {
      throw Exception('Connection timeout. Please try again.');
    } catch (e) {
      debugPrint('❌ Signup error: $e');
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Error: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('🚀 Logging in: $email');
      debugPrint('📍 URL: $baseUrl/auth/login');

      final requestBody = {
        'email': email,
        'password': password,
      };

      debugPrint('📦 Request body: ${json.encode(requestBody)}');

      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      ).timeout(const Duration(seconds: 15));

      debugPrint('✅ Login response status: ${response.statusCode}');
      debugPrint('📄 Login response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        // Handle different response formats
        String? token;
        Map<String, dynamic>? userData;

        if (data['access_token'] != null) {
          token = data['access_token'];
        } else if (data['token'] != null) {
          token = data['token'];
        }

        if (data['user'] != null) {
          userData = data['user'];
        } else if (data['data'] != null && data['data']['user'] != null) {
          userData = data['data']['user'];
        }

        if (token != null) {
          setAuthToken(token);
          await _saveToken(token);
        }

        if (userData != null) {
          setCurrentUser(User.fromJson(userData));
          debugPrint('👤 User logged in: ${userData['firstName']} ${userData['lastName']}');
        }

        return data;
      } else if (response.statusCode == 401 || response.statusCode == 400) {
        final error = json.decode(response.body);
        String errorMessage = 'Invalid email or password';

        if (error['message'] != null) {
          if (error['message'] is List) {
            errorMessage = (error['message'] as List).join(', ');
          } else {
            errorMessage = error['message'];
          }
        }

        throw Exception(errorMessage);
      } else {
        throw Exception('Failed to login (Status: ${response.statusCode})');
      }
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException {
      throw Exception('Connection timeout. Please try again.');
    } catch (e) {
      debugPrint('❌ Login error: $e');
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Error: ${e.toString()}');
    }
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('jwt_token');
  }


  Future<User> getCurrentUser() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final user = User.fromJson(data);
        setCurrentUser(user);
        return user;
      } else {
        throw Exception('Failed to get user data');
      }
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }

  // ============ LOCATION ENDPOINTS ============
  // Matching your backend: GET /locations (all), GET /locations/:id

  Future<List<Location>> getAllLocations() async {
    try {
      debugPrint('Fetching all locations');

      final response = await http.get(
        Uri.parse('$baseUrl/locations'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      debugPrint('Get locations response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Location.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Please login to view locations');
      } else {
        throw Exception('Failed to load locations');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      debugPrint('Get locations error: $e');
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Error: ${e.toString()}');
    }
  }

  Future<Location> getLocationById(String id) async {
    try {
      debugPrint('Fetching location by ID: $id');

      final response = await http.get(
        Uri.parse('$baseUrl/locations/$id'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      debugPrint('Get location response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Location.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Location not found');
      } else if (response.statusCode == 401) {
        throw Exception('Please login to view location');
      } else {
        throw Exception('Failed to load location');
      }
    } catch (e) {
      debugPrint('Get location error: $e');
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Since your backend doesn't have /locations/token/:token endpoint,
  // we'll fetch all locations and search by token locally
  Future<Location?> findLocationByToken(String token) async {
    try {
      debugPrint('Searching for location with token: $token');

      // Fetch all locations
      final locations = await getAllLocations();

      // Find matching token
      final location = locations.firstWhere(
            (loc) => loc.token.toLowerCase() == token.toLowerCase(),
        orElse: () => throw Exception('Location not found with token: $token'),
      );

      return location;
    } catch (e) {
      debugPrint('Find location by token error: $e');
      rethrow;
    }
  }

  // ============ BOOK ENDPOINTS ============
  // Assuming you have: GET /books/isbn/:isbn, GET /books/:id

  Future<Book> getBookByISBN(String isbn) async {
    try {
      debugPrint('Fetching book by ISBN: $isbn');

      final response = await http.get(
        Uri.parse('$baseUrl/books/isbn/$isbn'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      debugPrint('Get book response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Book.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Book not found with ISBN: $isbn');
      } else if (response.statusCode == 401) {
        throw Exception('Please login to view books');
      } else {
        throw Exception('Failed to load book');
      }
    } catch (e) {
      debugPrint('Get book error: $e');
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Error: ${e.toString()}');
    }
  }

  Future<Book> getBookById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/books/$id'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Book.fromJson(data);
      } else {
        throw Exception('Failed to load book');
      }
    } catch (e) {
      throw Exception('Error fetching book: $e');
    }
  }

  Future<List<Book>> searchBooks(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/books/search?q=$query'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Book.fromJson(json)).toList();
      } else {
        throw Exception('Failed to search books');
      }
    } catch (e) {
      throw Exception('Error searching books: $e');
    }
  }

  // ============ CHECK-IN/OUT ENDPOINTS ============
  // Assuming you have these endpoints

  Future<BookCheckIn> checkIn({
    required String bookId,
    required String locationId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/checkins'),
        headers: _headers,
        body: json.encode({
          'bookId': bookId,
          'locationId': locationId,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return BookCheckIn.fromJson(data);
      } else if (response.statusCode == 400) {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Invalid check-in data');
      } else if (response.statusCode == 409) {
        throw Exception('You already have an active reading session');
      } else {
        throw Exception('Failed to check in');
      }
    } catch (e) {
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Error checking in: $e');
    }
  }

  Future<BookCheckIn> checkOut(String checkInId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/checkins/$checkInId/checkout'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return BookCheckIn.fromJson(data);
      } else {
        throw Exception('Failed to check out');
      }
    } catch (e) {
      throw Exception('Error checking out: $e');
    }
  }

  Future<BookCheckIn?> getCurrentReadingSession() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/checkins/current'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return BookCheckIn.fromJson(data);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to get reading session');
      }
    } catch (e) {
      return null;
    }
  }

  Future<List<BookCheckIn>> getReadingHistory() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/checkins/history'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => BookCheckIn.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load history');
      }
    } catch (e) {
      throw Exception('Error fetching history: $e');
    }
  }
}