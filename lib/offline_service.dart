import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

class OfflineService {
  static final OfflineService _instance = OfflineService._internal();
  factory OfflineService() => _instance;
  OfflineService._internal();

  static const String _riceTypesKey = 'cached_rice_types';
  static const String _transactionsKey = 'cached_transactions';
  static const String _pendingWritesKey = 'pending_writes';
  
  SharedPreferences? _prefs;
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  bool _isOnline = true;
  final List<Function> _pendingOperations = [];

  // Initialize offline service
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _checkConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((result) {
      _isOnline = _isConnected(result);
      if (_isOnline) {
        _syncPendingOperations();
      }
    });
  }

  // Check if connectivity result indicates online
  bool _isConnected(ConnectivityResult result) {
    return result == ConnectivityResult.mobile || 
           result == ConnectivityResult.wifi ||
           result == ConnectivityResult.ethernet;
  }

  // Check current connectivity
  Future<void> _checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    _isOnline = _isConnected(result);
  }

  // Get connectivity status
  bool get isOnline => _isOnline;
  Stream<bool> get connectivityStream => _connectivity.onConnectivityChanged.map((result) {
    return _isConnected(result);
  });

  // Cache rice types locally
  Future<void> cacheRiceTypes(List<dynamic> riceTypes) async {
    if (_prefs == null) await initialize();
    try {
      final jsonString = jsonEncode(riceTypes);
      await _prefs!.setString(_riceTypesKey, jsonString);
    } catch (e) {
      print('Error caching rice types: $e');
    }
  }

  // Get cached rice types
  Future<List<Map<String, dynamic>>> getCachedRiceTypes() async {
    if (_prefs == null) await initialize();
    try {
      final jsonString = _prefs!.getString(_riceTypesKey);
      if (jsonString != null) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        return decoded.map((item) => item as Map<String, dynamic>).toList();
      }
    } catch (e) {
      print('Error getting cached rice types: $e');
    }
    return [];
  }

  // Cache transactions locally
  Future<void> cacheTransactions(List<Map<String, dynamic>> transactions) async {
    if (_prefs == null) await initialize();
    try {
      final jsonString = jsonEncode(transactions);
      await _prefs!.setString(_transactionsKey, jsonString);
    } catch (e) {
      print('Error caching transactions: $e');
    }
  }

  // Get cached transactions
  Future<List<Map<String, dynamic>>> getCachedTransactions() async {
    if (_prefs == null) await initialize();
    try {
      final jsonString = _prefs!.getString(_transactionsKey);
      if (jsonString != null) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        return decoded.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    } catch (e) {
      print('Error getting cached transactions: $e');
    }
    return [];
  }

  // Add transaction to cache
  Future<void> addCachedTransaction(Map<String, dynamic> transaction) async {
    final transactions = await getCachedTransactions();
    transactions.add(transaction);
    await cacheTransactions(transactions);
  }

  // Queue write operation for when online
  Future<void> queueWriteOperation(Future<void> Function() operation) async {
    if (_isOnline) {
      try {
        await operation();
      } catch (e) {
        // If operation fails, queue it for retry
        _pendingOperations.add(operation);
      }
    } else {
      _pendingOperations.add(operation);
    }
  }

  // Sync pending operations when online
  Future<void> _syncPendingOperations() async {
    if (!_isOnline || _pendingOperations.isEmpty) return;
    
    final operations = List<Function>.from(_pendingOperations);
    _pendingOperations.clear();
    
    for (final operation in operations) {
      try {
        await operation();
      } catch (e) {
        print('Error syncing operation: $e');
        // Re-queue failed operations
        _pendingOperations.add(operation);
      }
    }
  }

  // Clear all cached data
  Future<void> clearCache() async {
    if (_prefs == null) await initialize();
    await _prefs!.remove(_riceTypesKey);
    await _prefs!.remove(_transactionsKey);
    await _prefs!.remove(_pendingWritesKey);
  }

  // Dispose
  void dispose() {
    _connectivitySubscription?.cancel();
  }
}

