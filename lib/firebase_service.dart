import 'package:firebase_database/firebase_database.dart';
import 'rice_data.dart';
import 'offline_service.dart';

class FirebaseService {
  static final DatabaseReference _database = FirebaseDatabase.instance.ref();
  static final DatabaseReference _riceRef = _database.child('riceTypes');
  static final OfflineService _offlineService = OfflineService();
  
  // Cache for faster loading
  static List<RiceType>? _cachedRiceTypes;
  static bool _isInitialized = false;

  // Listen to rice types changes with cached initial value
  static Stream<List<RiceType>> getRiceTypesStream() {
    // If we have cached data, emit it immediately, then stream updates
    if (_cachedRiceTypes != null && _cachedRiceTypes!.isNotEmpty) {
      return Stream.value(_cachedRiceTypes!).asyncExpand((cached) async* {
        yield cached; // Emit cached data first
        yield* _riceRef.onValue.map((event) {
          return _parseRiceTypes(event.snapshot.value);
        });
      });
    }
    
    // Otherwise, load once first, then stream
    return Stream.fromFuture(_loadRiceTypesOnce()).asyncExpand((initial) async* {
      yield initial; // Emit initial data
      yield* _riceRef.onValue.map((event) {
        return _parseRiceTypes(event.snapshot.value);
      });
    });
  }
  
  // Parse rice types from snapshot value
  static List<RiceType> _parseRiceTypes(dynamic value) {
    if (value == null) {
      // Initialize with default data if database is empty
      if (!_isInitialized) {
        _initializeDefaultData();
        _isInitialized = true;
      }
      return _cachedRiceTypes ?? [];
    }
    
    final data = value as Map<dynamic, dynamic>?;
    if (data == null) {
      return [];
    }
    
    List<RiceType> riceTypes = [];
    data.forEach((key, value) {
      if (value is Map) {
        riceTypes.add(RiceType(
          name: value['name'] ?? '',
          price: (value['price'] ?? 0.0).toDouble(),
        ));
      }
    });
    
    // Update cache and local RiceData
    _cachedRiceTypes = riceTypes;
    RiceData.riceTypes = riceTypes;
    
    // Cache locally for offline use
    if (riceTypes.isNotEmpty) {
      final cacheData = riceTypes.map((rt) => {
        'name': rt.name,
        'price': rt.price,
      }).toList();
      _offlineService.cacheRiceTypes(cacheData);
    }
    
    return riceTypes;
  }
  
  // Load rice types once (for initial load)
  static Future<List<RiceType>> _loadRiceTypesOnce() async {
    if (_cachedRiceTypes != null && _cachedRiceTypes!.isNotEmpty) {
      return _cachedRiceTypes!;
    }
    
    // Try to load from Firebase
    try {
      if (_offlineService.isOnline) {
        final snapshot = await _riceRef.get();
        if (!snapshot.exists) {
          await _initializeDefaultData();
          return _cachedRiceTypes ?? [];
        }
        
        final riceTypes = _parseRiceTypes(snapshot.value);
        // Cache locally for offline use
        if (riceTypes.isNotEmpty) {
          final cacheData = riceTypes.map((rt) => {
            'name': rt.name,
            'price': rt.price,
          }).toList();
          await _offlineService.cacheRiceTypes(cacheData);
        }
        return riceTypes;
      }
    } catch (e) {
      print('Error loading from Firebase, trying cache: $e');
    }
    
    // If offline or Firebase fails, try local cache
    final cachedData = await _offlineService.getCachedRiceTypes();
    if (cachedData.isNotEmpty) {
      final riceTypes = cachedData.map((data) => 
        RiceType(name: data['name'] ?? '', price: (data['price'] ?? 0.0).toDouble())
      ).toList();
      _cachedRiceTypes = riceTypes;
      RiceData.riceTypes = riceTypes;
      return riceTypes;
    }
    
    // If no cache, return empty or default
    return _cachedRiceTypes ?? [];
  }

  // Initialize default data
  static Future<void> _initializeDefaultData() async {
    if (_isInitialized) return;
    _isInitialized = true;
    
    final snapshot = await _riceRef.get();
    if (!snapshot.exists) {
      final defaultData = {
        '0': {'name': 'Jasmine', 'price': 50.00},
        '1': {'name': 'Basmati', 'price': 60.00},
        '2': {'name': 'Brown Rice', 'price': 45.00},
      };
      await _riceRef.set(defaultData);
      
      // Update cache with default data
      _cachedRiceTypes = [
        RiceType(name: 'Jasmine', price: 50.00),
        RiceType(name: 'Basmati', price: 60.00),
        RiceType(name: 'Brown Rice', price: 45.00),
      ];
      RiceData.riceTypes = _cachedRiceTypes!;
    }
  }

  // Add a new rice type
  static Future<void> addRiceType(String name, double price) async {
    final newRef = _riceRef.push();
    await newRef.set({
      'name': name,
      'price': price,
    });
    // Clear cache to force refresh
    _cachedRiceTypes = null;
  }

  // Update rice price
  static Future<void> updateRicePrice(String key, double newPrice) async {
    await _riceRef.child(key).update({'price': newPrice});
    // Clear cache to force refresh
    _cachedRiceTypes = null;
  }

  // Remove rice type
  static Future<void> removeRiceType(String key) async {
    await _riceRef.child(key).remove();
    // Clear cache to force refresh
    _cachedRiceTypes = null;
  }

  // Get all rice types as a one-time read (with cache)
  static Future<List<RiceType>> getRiceTypes() async {
    // Return cached data immediately if available
    if (_cachedRiceTypes != null && _cachedRiceTypes!.isNotEmpty) {
      RiceData.riceTypes = _cachedRiceTypes!;
      return _cachedRiceTypes!;
    }
    
    // Otherwise load from Firebase
    return await _loadRiceTypesOnce();
  }

  // Get the key for a rice type by index (for compatibility with existing code)
  static Future<String?> getRiceTypeKey(int index) async {
    final snapshot = await _riceRef.get();
    if (!snapshot.exists) {
      return null;
    }
    
    final data = snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) {
      return null;
    }
    
    final keys = data.keys.toList();
    if (index >= 0 && index < keys.length) {
      return keys[index].toString();
    }
    return null;
  }

  // Update current selection (rice type, price, weight)
  static Future<void> updateCurrentSelection({
    required String riceName,
    required double price,
    required double weight,
  }) async {
    final selectionData = {
      'riceName': riceName,
      'price': price,
      'weight': weight,
      'totalCost': price * weight,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    
    if (_offlineService.isOnline) {
      try {
        final selectionRef = _database.child('arice/selection');
        await selectionRef.set(selectionData);
        print('Successfully updated selection: $riceName, Price: $price, Weight: $weight');
      } catch (e) {
        print('Error in updateCurrentSelection, will retry when online: $e');
        // Queue for retry when online
        await _offlineService.queueWriteOperation(() async {
          final selectionRef = _database.child('arice/selection');
          await selectionRef.set(selectionData);
        });
      }
    } else {
      // Queue for when online
      await _offlineService.queueWriteOperation(() async {
        final selectionRef = _database.child('arice/selection');
        await selectionRef.set(selectionData);
      });
      print('Offline: Selection queued for sync: $riceName');
    }
  }

  // Send dispense command to ESP32
  static Future<void> sendDispenseCommand({
    required double weight,
    required String riceName,
    required double totalCost,
  }) async {
    final commandData = {
      'target': weight,
      'riceName': riceName,
      'totalCost': totalCost,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'status': 'pending',
    };
    
    if (_offlineService.isOnline) {
      try {
        final commandRef = _database.child('arice/command');
        await commandRef.set(commandData);
        print('Dispense command sent: $weight kg of $riceName');
      } catch (e) {
        print('Error sending dispense command, will retry when online: $e');
        // Queue for retry when online
        await _offlineService.queueWriteOperation(() async {
          final commandRef = _database.child('arice/command');
          await commandRef.set(commandData);
        });
      }
    } else {
      // Queue for when online
      await _offlineService.queueWriteOperation(() async {
        final commandRef = _database.child('arice/command');
        await commandRef.set(commandData);
      });
      print('Offline: Dispense command queued for sync: $weight kg of $riceName');
    }
  }

  // Update payment status
  static Future<void> updatePaymentStatus({
    required String status, // 'pending', 'processing', 'completed', 'failed'
    required String transactionId,
    required double amount,
  }) async {
    final paymentData = {
      'status': status,
      'transactionId': transactionId,
      'amount': amount,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    
    if (_offlineService.isOnline) {
      try {
        final paymentRef = _database.child('arice/payment');
        await paymentRef.set(paymentData);
        print('Payment status updated: $status');
      } catch (e) {
        print('Error updating payment status, will retry when online: $e');
        // Queue for retry when online
        await _offlineService.queueWriteOperation(() async {
          final paymentRef = _database.child('arice/payment');
          await paymentRef.set(paymentData);
        });
      }
    } else {
      // Queue for when online
      await _offlineService.queueWriteOperation(() async {
        final paymentRef = _database.child('arice/payment');
        await paymentRef.set(paymentData);
      });
      print('Offline: Payment status queued for sync: $status');
    }
  }

  // Listen to system status from ESP32
  static Stream<Map<String, dynamic>> getSystemStatusStream() {
    return _database.child('arice/status').onValue.map((event) {
      if (event.snapshot.value == null) {
        return {'state': 'idle', 'message': 'System ready'};
      }
      
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        return {'state': 'idle', 'message': 'System ready'};
      }
      
      return {
        'state': data['state'] ?? 'idle',
        'message': data['message'] ?? 'System ready',
      };
    });
  }

  // Listen to completion statuses (dispensing_completed, sealing_completed)
  static Stream<Map<String, dynamic>> getCompletionStatusStream() {
    return _database.child('arice/completion').onValue.map((event) {
      if (event.snapshot.value == null) {
        return {
          'dispensing': null,
          'sealing': null,
        };
      }
      
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        return {
          'dispensing': null,
          'sealing': null,
        };
      }
      
      return {
        'dispensing': data['dispensing']?.toString(),
        'sealing': data['sealing']?.toString(),
        'dispensing_timestamp': data['dispensing_timestamp'],
        'sealing_timestamp': data['sealing_timestamp'],
      };
    });
  }

  // Clear completion statuses (call after reading)
  static Future<void> clearCompletionStatuses() async {
    final completionData = {
      'dispensing': null,
      'sealing': null,
      'dispensing_timestamp': null,
      'sealing_timestamp': null,
    };
    
    if (_offlineService.isOnline) {
      try {
        final completionRef = _database.child('arice/completion');
        await completionRef.set(completionData);
        print('Completion statuses cleared');
      } catch (e) {
        print('Error clearing completion statuses, will retry when online: $e');
        // Queue for retry when online
        await _offlineService.queueWriteOperation(() async {
          final completionRef = _database.child('arice/completion');
          await completionRef.set(completionData);
        });
      }
    } else {
      // Queue for when online
      await _offlineService.queueWriteOperation(() async {
        final completionRef = _database.child('arice/completion');
        await completionRef.set(completionData);
      });
      print('Offline: Completion statuses clear queued for sync');
    }
  }

  // Save completed transaction for analytics in Realtime Database
  static Future<void> saveTransaction({
    required String transactionId,
    required String riceName,
    required double weight,
    required double price,
    required double totalCost,
    required String paymentMethod,
  }) async {
    final now = DateTime.now();
    final transactionData = {
      'transactionId': transactionId,
      'riceName': riceName,
      'weight': weight,
      'price': price,
      'totalCost': totalCost,
      'paymentMethod': paymentMethod,
      'timestamp': now.millisecondsSinceEpoch,
      'date': now.toIso8601String().split('T')[0], // YYYY-MM-DD format
      'createdAt': now.toIso8601String(), // Full ISO timestamp
    };
    
    // Always save to local cache first (for offline viewing)
    await _offlineService.addCachedTransaction(transactionData);
    
    if (_offlineService.isOnline) {
      try {
        // Save to Realtime Database at arice/transactions path
        final transactionsRef = _database.child('arice/transactions');
        final transactionRef = transactionsRef.push();
        await transactionRef.set(transactionData);
        print('✅ Transaction saved to Realtime Database: $transactionId');
        print('   Path: arice/transactions/${transactionRef.key}');
      } catch (e) {
        print('❌ Error saving transaction to Firebase, will retry when online: $e');
        // Queue for retry when online
        await _offlineService.queueWriteOperation(() async {
          final transactionsRef = _database.child('arice/transactions');
          final transactionRef = transactionsRef.push();
          await transactionRef.set(transactionData);
        });
      }
    } else {
      // Queue for when online
      await _offlineService.queueWriteOperation(() async {
        final transactionsRef = _database.child('arice/transactions');
        final transactionRef = transactionsRef.push();
        await transactionRef.set(transactionData);
      });
      print('Offline: Transaction saved locally, will sync when online: $transactionId');
    }
  }

  // Get all transactions from Realtime Database
  static Future<List<Map<String, dynamic>>> getTransactions() async {
    List<Map<String, dynamic>> transactions = [];
    
    // Try to fetch from Firebase if online
    if (_offlineService.isOnline) {
      try {
        final transactionsRef = _database.child('arice/transactions');
        final snapshot = await transactionsRef.get();
        
        if (snapshot.exists) {
          final data = snapshot.value as Map<dynamic, dynamic>?;
          if (data != null) {
            data.forEach((key, value) {
              if (value is Map) {
                transactions.add({
                  'id': key.toString(),
                  'transactionId': value['transactionId'] ?? '',
                  'riceName': value['riceName'] ?? '',
                  'weight': (value['weight'] ?? 0.0).toDouble(),
                  'price': (value['price'] ?? 0.0).toDouble(),
                  'totalCost': (value['totalCost'] ?? 0.0).toDouble(),
                  'paymentMethod': value['paymentMethod'] ?? '',
                  'timestamp': value['timestamp'] ?? 0,
                  'date': value['date'] ?? '',
                  'createdAt': value['createdAt'] ?? '',
                });
              }
            });
            
            // Cache transactions locally
            await _offlineService.cacheTransactions(transactions);
          }
        }
      } catch (e) {
        print('❌ Error getting transactions from Firebase, using cache: $e');
      }
    }
    
    // If no Firebase data or offline, use local cache
    if (transactions.isEmpty) {
      transactions = await _offlineService.getCachedTransactions();
      print('📊 Loaded ${transactions.length} transactions from local cache');
    } else {
      print('📊 Fetched ${transactions.length} transactions from Realtime Database');
    }
    
    // Sort by timestamp (newest first)
    transactions.sort((a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int));
    return transactions;
  }

  // Get transactions stream for real-time updates from Realtime Database
  static Stream<List<Map<String, dynamic>>> getTransactionsStream() {
    // Listen to Realtime Database at arice/transactions path
    final transactionsRef = _database.child('arice/transactions');
    return transactionsRef.onValue.map((event) {
      if (event.snapshot.value == null) {
        return <Map<String, dynamic>>[];
      }
      
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        return <Map<String, dynamic>>[];
      }
      
      List<Map<String, dynamic>> transactions = [];
      data.forEach((key, value) {
        if (value is Map) {
          transactions.add({
            'id': key.toString(),
            'transactionId': value['transactionId'] ?? '',
            'riceName': value['riceName'] ?? '',
            'weight': (value['weight'] ?? 0.0).toDouble(),
            'price': (value['price'] ?? 0.0).toDouble(),
            'totalCost': (value['totalCost'] ?? 0.0).toDouble(),
            'paymentMethod': value['paymentMethod'] ?? '',
            'timestamp': value['timestamp'] ?? 0,
            'date': value['date'] ?? '',
            'createdAt': value['createdAt'] ?? '',
          });
        }
      });
      
      // Sort by timestamp (newest first)
      transactions.sort((a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int));
      return transactions;
    });
  }
}

