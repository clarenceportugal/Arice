import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'rice_data.dart';
import 'firebase_service.dart';
import 'offline_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isByWeight = true;
  double _weight = 1.0;
  double _budget = 50.0;
  int _selectedRiceIndex = 0;
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  
  // Previous values for change detection
  int _prevRiceIndex = -1;
  double _prevWeight = -1;
  double _prevPrice = -1;
  
  // Debounce timer to prevent spam updates
  Timer? _updateTimer;
  
  // Flag to prevent weight recalculation when programmatically updating budget
  bool _isUpdatingBudgetProgrammatically = false;
  
  // Offline status
  bool _isOnline = true;
  StreamSubscription<bool>? _connectivitySubscription;
  
  @override
  void initState() {
    super.initState();
    _budgetController.text = _budget.toStringAsFixed(2);
    // Initialize Firebase data and update selection after data is loaded
    FirebaseService.getRiceTypes().then((riceTypes) {
      if (mounted && riceTypes.isNotEmpty) {
        setState(() {
          _selectedRiceIndex = 0;
          _updatePriceController();
          // Calculate initial budget based on first rice type's price and initial weight
          // This ensures consistency for all rice types, not just hardcoded 50.0
          final price = riceTypes[0].price;
          _budget = _weight * price;
          _isUpdatingBudgetProgrammatically = true;
          _budgetController.text = _budget.toStringAsFixed(2);
          _isUpdatingBudgetProgrammatically = false;
          // Force initial update after data is loaded
          _prevRiceIndex = -1;
          _prevWeight = -1;
          _prevPrice = -1;
          _updateFirebaseSelection(immediate: true);
        });
      }
    });
    
    // Listen to connectivity changes
    _connectivitySubscription = OfflineService().connectivityStream.listen((isOnline) {
      if (mounted) {
        setState(() {
          _isOnline = isOnline;
        });
        if (isOnline) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Back online - Syncing data...'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Offline mode - Using cached data'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    });
    
    // Get initial connectivity status
    _isOnline = OfflineService().isOnline;
  }
  
  @override
  void dispose() {
    _updateTimer?.cancel();
    _connectivitySubscription?.cancel();
    _priceController.dispose();
    _budgetController.dispose();
    super.dispose();
  }
  
  void _updatePriceController() {
    final price = RiceData.riceTypes.isNotEmpty ? RiceData.riceTypes[_selectedRiceIndex].price : 50.0;
    _priceController.text = price.toStringAsFixed(2);
  }
  
  // Update Firebase selection only when values change (with debounce)
  void _updateFirebaseSelection({bool immediate = false}) {
    // Don't update if rice types are not loaded yet
    if (RiceData.riceTypes.isEmpty) {
      return;
    }
    
    // Cancel previous timer if exists
    _updateTimer?.cancel();
    
    // Get current values
    final riceName = _selectedRiceIndex < RiceData.riceTypes.length
        ? RiceData.riceTypes[_selectedRiceIndex].name
        : 'Unknown';
    final price = double.tryParse(_priceController.text) ?? 
        (_selectedRiceIndex < RiceData.riceTypes.length
            ? RiceData.riceTypes[_selectedRiceIndex].price
            : 50.0);
    final weight = _weight;
    
    // Check if values actually changed
    final riceChanged = _selectedRiceIndex != _prevRiceIndex;
    final weightChanged = (_weight - _prevWeight).abs() > 0.01; // 0.01kg threshold
    final priceChanged = (price - _prevPrice).abs() > 0.01; // 0.01 peso threshold
    
    if (!riceChanged && !weightChanged && !priceChanged && !immediate) {
      return; // No changes, skip update
    }
    
    // Update previous values
    _prevRiceIndex = _selectedRiceIndex;
    _prevWeight = _weight;
    _prevPrice = price;
    
    // Debounce: wait 300ms before updating (unless immediate)
    if (immediate) {
      FirebaseService.updateCurrentSelection(
        riceName: riceName,
        price: price,
        weight: weight,
      ).catchError((error) {
        print('Error updating Firebase selection: $error');
      });
    } else {
      _updateTimer = Timer(const Duration(milliseconds: 300), () {
        FirebaseService.updateCurrentSelection(
          riceName: riceName,
          price: price,
          weight: weight,
        ).catchError((error) {
          print('Error updating Firebase selection: $error');
        });
      });
    }
  }

  // Responsive helper methods
  bool _isSmallScreen(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return height < 700;
  }
  
  bool _isVerySmallScreen(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return height < 600;
  }
  
  bool _isLargeScreen(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width > 600;
  }
  
  double _getResponsiveFontSize(BuildContext context, double small, double medium, [double? large]) {
    if (_isVerySmallScreen(context)) return small;
    if (_isSmallScreen(context)) return medium;
    return large ?? medium;
  }
  
  double _getResponsivePadding(BuildContext context, double small, double medium, [double? large]) {
    if (_isVerySmallScreen(context)) return small;
    if (_isSmallScreen(context)) return medium;
    return large ?? medium;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = _isSmallScreen(context);
    final isVerySmallScreen = _isVerySmallScreen(context);
    
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false, // Prevent keyboard from pushing content up
      body: SafeArea(
        child: Column(
          children: [
            // ARICE Banner
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: _getResponsivePadding(context, 10, 14, 20),
                horizontal: screenWidth * 0.04,
              ),
              decoration: const BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      // Centered ARICE text
                      Center(
                        child: Text(
                          'ARICE',
                          style: TextStyle(
                            fontSize: _getResponsiveFontSize(context, 32, 40, 48),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      // Offline indicator positioned on the right side
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: _getResponsivePadding(context, 6, 8, 10),
                            vertical: _getResponsivePadding(context, 3, 4, 5),
                          ),
                          decoration: BoxDecoration(
                            color: _isOnline ? Colors.green.shade700 : Colors.orange.shade700,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isOnline ? Icons.wifi : Icons.wifi_off,
                                size: _getResponsiveFontSize(context, 12, 14, 16),
                                color: Colors.white,
                              ),
                              SizedBox(width: _getResponsivePadding(context, 3, 4, 5)),
                              Text(
                                _isOnline ? 'Online' : 'Offline',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _getResponsiveFontSize(context, 10, 11, 12),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: _getResponsivePadding(context, 2, 4, 8)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                    child: Text(
                      'Digital Automated Rice Dispenser and Sealing With AI-Assistance and Smart Storage Notification',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: _getResponsiveFontSize(context, 9, 11, 12),
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: isVerySmallScreen ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            // Main content
            Expanded(
              child: StreamBuilder<List<RiceType>>(
                stream: FirebaseService.getRiceTypesStream(),
                builder: (context, snapshot) {
                  // Show cached data immediately if available, even if snapshot is loading
                  if (RiceData.riceTypes.isNotEmpty && !snapshot.hasData) {
                    // Use cached data while loading
                    return _buildContent(RiceData.riceTypes);
                  }
                  
                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    final wasEmpty = RiceData.riceTypes.isEmpty;
                    RiceData.riceTypes = snapshot.data!;
                    // Ensure selected index is valid
                    if (_selectedRiceIndex >= RiceData.riceTypes.length) {
                      _selectedRiceIndex = 0;
                    }
                    _updatePriceController();
                    // Sync budget with selected rice type's price for all rice types
                    // This ensures consistency when rice types are loaded or updated
                    final price = RiceData.riceTypes[_selectedRiceIndex].price;
                    _budget = _weight * price;
                    _isUpdatingBudgetProgrammatically = true;
                    _budgetController.text = _budget.toStringAsFixed(2);
                    _isUpdatingBudgetProgrammatically = false;
                    // Update Firebase if this is the first time data is loaded
                    if (wasEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _prevRiceIndex = -1;
                        _prevWeight = -1;
                        _prevPrice = -1;
                        _updateFirebaseSelection(immediate: true);
                      });
                    }
                    return _buildContent(snapshot.data!);
                  }
                  
                  // Show loading only if we have no cached data
                  if (snapshot.connectionState == ConnectionState.waiting && RiceData.riceTypes.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  
                  // Fallback to cached data or empty
                  return _buildContent(RiceData.riceTypes);
                },
              ),
            ),
            // Pay & Dispense Button - Fixed at bottom
            Container(
              margin: EdgeInsets.all(_getResponsivePadding(context, 10, 12, 16)),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (RiceData.riceTypes.isNotEmpty) {
                    _showPaymentDialog(context, RiceData.riceTypes);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: _getResponsivePadding(context, 10, 12, 16)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.payment, size: _getResponsiveFontSize(context, 18, 20, 22)),
                    SizedBox(width: _getResponsivePadding(context, 6, 8, 10)),
                    Text(
                      'Pay & Dispense',
                      style: TextStyle(
                        fontSize: _getResponsiveFontSize(context, 15, 17, 18),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildContent(List<RiceType> riceTypes) {
  final screenHeight = MediaQuery.of(context).size.height;
  final screenWidth = MediaQuery.of(context).size.width;
  final isSmallScreen = _isSmallScreen(context);
  final isVerySmallScreen = _isVerySmallScreen(context);
  
  // Filter out rice types with empty names and find valid indices
  final validIndices = <int>[];
  for (int i = 0; i < riceTypes.length; i++) {
    if (riceTypes[i].name.trim().isNotEmpty) {
      validIndices.add(i);
    }
  }
  
  // Ensure selected index is valid and points to a rice type with non-empty name
  if (validIndices.isNotEmpty) {
    if (!validIndices.contains(_selectedRiceIndex) || 
        _selectedRiceIndex >= riceTypes.length || 
        _selectedRiceIndex < 0 ||
        riceTypes[_selectedRiceIndex].name.trim().isEmpty) {
      _selectedRiceIndex = validIndices.first;
      _updatePriceController();
    }
  } else if (riceTypes.isNotEmpty) {
    // If all have empty names, still set to 0 but this shouldn't happen
    _selectedRiceIndex = 0;
    _updatePriceController();
  }
  
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(height: _getResponsivePadding(context, 4, 6, 8)), // Top spacing
        // Selection Tabs
        Container(
          margin: EdgeInsets.symmetric(
            horizontal: _getResponsivePadding(context, 12, 14, 16),
            vertical: _getResponsivePadding(context, 4, 6, 8),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: _getResponsivePadding(context, 12, 14, 16),
            vertical: _getResponsivePadding(context, 10, 12, 14),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (!_isByWeight) {
                        // Switching from Budget to Weight
                        // Weight is already correct, just recalculate budget from weight
                        final price = RiceData.riceTypes.isNotEmpty ? RiceData.riceTypes[_selectedRiceIndex].price : 50.0;
                        _budget = _weight * price;
                        // Set budget controller text without triggering recalculation
                        _isUpdatingBudgetProgrammatically = true;
                        _budgetController.text = _budget.toStringAsFixed(2);
                        _isUpdatingBudgetProgrammatically = false;
                        // Ensure price controller is synced with actual rice price
                        _updatePriceController();
                        _updateFirebaseSelection();
                      }
                      _isByWeight = true;
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: _getResponsivePadding(context, 12, 14, 16),
                    ),
                    decoration: BoxDecoration(
                      color: _isByWeight ? Colors.green : Colors.transparent,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      ),
                      boxShadow: _isByWeight
                          ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      'By Weight',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _isByWeight ? Colors.white : Colors.grey,
                        fontWeight: FontWeight.w600,
                        fontSize: _getResponsiveFontSize(context, 14, 15, 16),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (_isByWeight) {
                        // Switching from Weight to Budget
                        // IMPORTANT: Preserve weight exactly - don't recalculate it
                        // Weight is the source of truth when switching from By Weight mode
                        final price = RiceData.riceTypes.isNotEmpty ? RiceData.riceTypes[_selectedRiceIndex].price : 50.0;
                        // Calculate budget from weight: budget = weight × price
                        _budget = _weight * price;
                        // Round budget to 2 decimal places for display
                        _budget = double.parse(_budget.toStringAsFixed(2));
                        // Set budget controller text without triggering weight recalculation
                        _isUpdatingBudgetProgrammatically = true;
                        _budgetController.text = _budget.toStringAsFixed(2);
                        _isUpdatingBudgetProgrammatically = false;
                        // Ensure price controller is synced with actual rice price
                        _updatePriceController();
                        _updateFirebaseSelection();
                      }
                      _isByWeight = false;
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: _getResponsivePadding(context, 14, 16, 18),
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _isByWeight ? Colors.transparent : Colors.green,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      boxShadow: !_isByWeight
                          ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      'By Budget',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _isByWeight ? Colors.grey : Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: _getResponsiveFontSize(context, 14, 15, 16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Weight/Budget Input Section
        SizedBox(height: _getResponsivePadding(context, 8, 10, 12)), // Spacing before section
        Flexible(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: _getResponsivePadding(context, 12, 14, 16)),
            padding: EdgeInsets.all(_getResponsivePadding(context, 12, 14, 16)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _isByWeight ? _buildWeightInput(isSmallScreen) : _buildBudgetInput(isSmallScreen),
          ),
        ),
        
        SizedBox(height: _getResponsivePadding(context, 8, 10, 12)), // More spacing between sections
        
        // Rice Variety and Price Section
        Flexible(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: _getResponsivePadding(context, 12, 14, 16)),
            padding: EdgeInsets.all(_getResponsivePadding(context, 12, 14, 16)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        Text(
          'Select Rice Variety',
          style: TextStyle(
            color: Colors.grey,
            fontSize: _getResponsiveFontSize(context, 13, 14, 15),
          ),
        ),
        SizedBox(height: _getResponsivePadding(context, 14, 16, 18)),
              DropdownButtonFormField<int>(
                initialValue: validIndices.isNotEmpty && validIndices.contains(_selectedRiceIndex)
                    ? _selectedRiceIndex
                    : (validIndices.isNotEmpty ? validIndices.first : null),
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: _getResponsivePadding(context, 12, 14, 16),
                    vertical: _getResponsivePadding(context, 12, 14, 16),
                  ),
                ),
                items: validIndices.isNotEmpty
                    ? validIndices.map((index) {
                        return DropdownMenuItem<int>(
                          value: index,
                          child: Text(riceTypes[index].name.trim()),
                        );
                      }).toList()
                    : [],
                onChanged: validIndices.isNotEmpty ? (value) {
                  if (value != null && value < riceTypes.length && riceTypes[value].name.trim().isNotEmpty) {
                    setState(() {
                      _selectedRiceIndex = value;
                      _updatePriceController();
                      final price = riceTypes[value].price;
                      // Always sync weight and budget when rice type changes
                      if (_isByWeight) {
                        // In weight mode: recalculate budget from weight (preserve weight)
                        _budget = _weight * price;
                        _isUpdatingBudgetProgrammatically = true;
                        _budgetController.text = _budget.toStringAsFixed(2);
                        _isUpdatingBudgetProgrammatically = false;
                      } else {
                        // In budget mode: recalculate weight from budget (preserve budget)
                        // Round to 2 decimal places to ensure precision consistency
                        final calculatedWeight = (_budget / price).clamp(0.0, 1.0);
                        _weight = double.parse(calculatedWeight.toStringAsFixed(2));
                      }
                      // Update Firebase when rice type changes
                      _updateFirebaseSelection(immediate: true);
                    });
                  }
                } : null,
              ),
              SizedBox(height: _getResponsivePadding(context, 16, 18, 20)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Price per Kg →',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: _getResponsiveFontSize(context, 13, 14, 15),
                    ),
                  ),
                  SizedBox(
                    width: screenWidth * 0.25, // Responsive width: 25% of screen
                    child: TextField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: _getResponsiveFontSize(context, 13, 14, 15),
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (value) {
                        final price = double.tryParse(value) ?? 0.0;
                        if (price > 0) {
                          setState(() {
                            RiceData.updateRicePrice(_selectedRiceIndex, price);
                            // Always sync weight and budget when price changes
                            if (_isByWeight) {
                              // In weight mode: recalculate budget from weight (preserve weight)
                              _budget = _weight * price;
                              _isUpdatingBudgetProgrammatically = true;
                              _budgetController.text = _budget.toStringAsFixed(2);
                              _isUpdatingBudgetProgrammatically = false;
                            } else {
                              // In budget mode: recalculate weight from budget (preserve budget)
                              // Round to 2 decimal places to ensure precision consistency
                              final calculatedWeight = (_budget / price).clamp(0.0, 1.0);
                              _weight = double.parse(calculatedWeight.toStringAsFixed(2));
                            }
                            // Update Firebase when price changes
                            _updateFirebaseSelection();
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ],
    );
  }

  Widget _buildWeightInput(bool isSmallScreen) {
    final price = RiceData.riceTypes.isNotEmpty ? RiceData.riceTypes[_selectedRiceIndex].price : 50.0;
    final cost = _weight * price;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Enter Weight (kg)',
          style: TextStyle(
            color: Colors.grey,
            fontSize: _getResponsiveFontSize(context, 11, 12, 13),
          ),
        ),
        SizedBox(height: _getResponsivePadding(context, 6, 8, 10)),
        Text(
          _weight.toStringAsFixed(2),
          style: TextStyle(
            color: Colors.green,
            fontSize: _getResponsiveFontSize(context, 28, 36, 44),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: _getResponsivePadding(context, 6, 8, 10)),
        Slider(
          value: _weight.clamp(0.5, 1.0),
          min: 0.5,
          max: 1.0,
          divisions: 50, // 50 divisions = 0.01kg steps (0.5 to 1.0 = 0.5 range / 50 = 0.01 per step)
          activeColor: Colors.green,
          inactiveColor: Colors.grey[300],
          onChanged: (value) {
            setState(() {
              // Round weight to 2 decimal places for consistency
              _weight = double.parse(value.toStringAsFixed(2));
              // Sync budget with weight: budget = weight × price
              final price = RiceData.riceTypes.isNotEmpty ? RiceData.riceTypes[_selectedRiceIndex].price : 50.0;
              _budget = _weight * price;
              // Set budget controller text without triggering recalculation
              _isUpdatingBudgetProgrammatically = true;
              _budgetController.text = _budget.toStringAsFixed(2);
              _isUpdatingBudgetProgrammatically = false;
              // Update Firebase when weight changes
              _updateFirebaseSelection();
            });
          },
        ),
        SizedBox(height: _getResponsivePadding(context, 3, 4, 6)),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: _getResponsivePadding(context, 6, 8, 10),
              vertical: _getResponsivePadding(context, 3, 4, 6),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFC8E6C9), // Light green background
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Cost : ${cost.toStringAsFixed(2)}',
              style: TextStyle(
                color: Colors.white,
                fontSize: _getResponsiveFontSize(context, 11, 12, 13),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetInput(bool isSmallScreen) {
    // Always use the actual rice price from RiceData, not from text controller
    final price = RiceData.riceTypes.isNotEmpty ? RiceData.riceTypes[_selectedRiceIndex].price : 50.0;
    final maxBudget = price * 1.0; // Maximum budget for 1kg
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Enter Budget (₱)',
          style: TextStyle(
            color: Colors.grey,
            fontSize: _getResponsiveFontSize(context, 11, 12, 13),
          ),
        ),
        SizedBox(height: _getResponsivePadding(context, 6, 8, 10)),
        TextField(
          controller: _budgetController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textAlign: TextAlign.center,
          maxLines: 1,
          style: TextStyle(
            color: Colors.green,
            fontSize: _getResponsiveFontSize(context, 28, 36, 44),
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
          decoration: InputDecoration(
            prefixText: '₱',
            prefixStyle: TextStyle(
              color: Colors.green,
              fontSize: _getResponsiveFontSize(context, 28, 36, 44),
              fontWeight: FontWeight.bold,
            ),
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (value) {
            // Skip recalculation if we're programmatically updating the budget controller
            if (_isUpdatingBudgetProgrammatically) {
              return;
            }
            final budget = double.tryParse(value) ?? 0.0;
            if (budget >= 0) {
              setState(() {
                // Always use the actual rice price from RiceData
                final price = RiceData.riceTypes.isNotEmpty ? RiceData.riceTypes[_selectedRiceIndex].price : 50.0;
                final maxBudget = price * 1.0;
                _budget = budget.clamp(0.0, maxBudget);
                if (price > 0) {
                  // Only recalculate weight when user manually changes budget
                  // Calculate weight from budget: weight = budget / price
                  // Round to 2 decimal places to ensure precision consistency for all rice variants
                  final calculatedWeight = (_budget / price).clamp(0.0, 1.0);
                  _weight = double.parse(calculatedWeight.toStringAsFixed(2));
                  // Update Firebase when budget/weight changes
                  _updateFirebaseSelection();
                }
              });
            }
          },
        ),
        SizedBox(height: _getResponsivePadding(context, 4, 6, 8)),
        Slider(
          value: _budget.clamp(10.0, maxBudget),
          min: 10.0,
          max: maxBudget,
          divisions: ((maxBudget - 10.0) / 1.0).round().clamp(1, 1000),
          activeColor: Colors.green,
          inactiveColor: Colors.grey[300],
            onChanged: (value) {
              setState(() {
                _budget = value;
                _budgetController.text = value.toStringAsFixed(2);
                // Always use the actual rice price from RiceData
                final price = RiceData.riceTypes.isNotEmpty ? RiceData.riceTypes[_selectedRiceIndex].price : 50.0;
                if (price > 0) {
                  // Calculate weight from budget and update it
                  // Round to 2 decimal places to ensure precision consistency for all rice variants
                  final calculatedWeight = (value / price).clamp(0.0, 1.0);
                  _weight = double.parse(calculatedWeight.toStringAsFixed(2));
                  // Update Firebase when slider changes weight
                  _updateFirebaseSelection();
                }
              });
            },
        ),
        SizedBox(height: _getResponsivePadding(context, 3, 4, 6)),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: _getResponsivePadding(context, 6, 8, 10),
              vertical: _getResponsivePadding(context, 3, 4, 6),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFC8E6C9), // Light green background
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Weight : ${_weight.toStringAsFixed(2)} kg',
              style: TextStyle(
                color: Colors.white,
                fontSize: _getResponsiveFontSize(context, 11, 12, 13),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showPaymentDialog(BuildContext context, List<RiceType> riceTypes) {
    if (riceTypes.isEmpty || _selectedRiceIndex >= riceTypes.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rice type')),
      );
      return;
    }

    final rice = riceTypes[_selectedRiceIndex];
    // Always use the actual rice price from RiceData, ensure consistency
    final price = rice.price;
    // Always calculate totalCost from weight * price to ensure consistency across all rice variants
    // This ensures weight and cost match correctly for all rice types, not just Jasmine
    final totalCost = _weight * price;
    // Always use _weight directly - it's the source of truth and is kept in sync
    // Whether in "By Weight" or "By Budget" mode, _weight is always correct
    final weight = _weight;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PaymentDialog(
        riceName: rice.name,
        weight: weight,
        price: price,
        totalCost: totalCost,
      ),
    );
  }
}

// Payment Dialog Widget
class _PaymentDialog extends StatefulWidget {
  final String riceName;
  final double weight;
  final double price;
  final double totalCost;

  const _PaymentDialog({
    required this.riceName,
    required this.weight,
    required this.price,
    required this.totalCost,
  });

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> with TickerProviderStateMixin {
  String _selectedPaymentMethod = 'cash';
  bool _isProcessing = false;
  bool _isSuccess = false;
  String _currentStatus = 'idle'; // 'idle', 'dispensing', 'sealing', 'complete'
  StreamSubscription? _statusSubscription;
  
  // Completion states for checkmarks
  bool _paymentComplete = false;
  bool _dispensingComplete = false;
  bool _sealingComplete = false;
  
  // Transition states
  bool _isHiding = false;
  
  // Offline status
  bool _isOffline = false;
  StreamSubscription<bool>? _offlineSubscription;
  
  // Credential controllers
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  
  // Animation controllers
  late AnimationController _dispensingAnimationController;
  late AnimationController _sealingAnimationController;
  late Animation<double> _dispensingAnimation;
  late Animation<double> _sealingAnimation;
  
  // Text to Speech
  late FlutterTts _flutterTts;

  // Responsive helper methods for dialog
  bool _isSmallScreenDialog(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return height < 700;
  }
  
  bool _isVerySmallScreenDialog(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return height < 600;
  }
  
  bool _isLargeScreenDialog(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width > 600;
  }
  
  double _getResponsiveFontSizeDialog(BuildContext context, double small, double medium, [double? large]) {
    if (_isVerySmallScreenDialog(context)) return small;
    if (_isSmallScreenDialog(context)) return medium;
    return large ?? medium;
  }
  
  double _getResponsivePaddingDialog(BuildContext context, double small, double medium, [double? large]) {
    if (_isVerySmallScreenDialog(context)) return small;
    if (_isSmallScreenDialog(context)) return medium;
    return large ?? medium;
  }

  @override
  void initState() {
    super.initState();
    // Initialize animation controllers with continuous pulse animation
    _dispensingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _sealingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    // Smooth heartbeat/pulse animation that goes from 0 to 1 and back
    _dispensingAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _dispensingAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    
    _sealingAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _sealingAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    
    // Initialize Text to Speech
    _flutterTts = FlutterTts();
    _initTts();
    
    // Check offline status
    _isOffline = !OfflineService().isOnline;
    
    // Listen to connectivity changes
    _offlineSubscription = OfflineService().connectivityStream.listen((isOnline) {
      if (mounted) {
        setState(() {
          _isOffline = !isOnline;
        });
      }
    });
  }

  Future<void> _initTts() async {
    try {
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
    } catch (e) {
      print('TTS initialization error: $e');
      // TTS might not be available, continue without it
    }
  }

  Future<void> _speak(String text) async {
    try {
      await _flutterTts.speak(text);
    } catch (e) {
      print('TTS speak error: $e');
      // Silently fail if TTS is not available
    }
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    _accountNumberController.dispose();
    _passwordController.dispose();
    _bankNameController.dispose();
    _dispensingAnimationController.dispose();
    _sealingAnimationController.dispose();
    try {
      _flutterTts.stop();
    } catch (e) {
      print('TTS stop error: $e');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        padding: EdgeInsets.all(_getResponsivePaddingDialog(context, 16, 20, 24)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          switchInCurve: Curves.easeIn,
          switchOutCurve: Curves.easeOut,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: SizeTransition(
                sizeFactor: animation,
                child: child,
              ),
            );
          },
          layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
            return Stack(
              alignment: Alignment.center,
              children: <Widget>[
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            );
          },
          child: _isSuccess
              ? _buildSuccessView()
              : _isHiding
                  ? const SizedBox(
                      key: ValueKey('hiding'),
                      height: 0,
                      width: 0,
                    )
                  : _currentStatus == 'dispensing' || _currentStatus == 'sealing'
                      ? _buildDispensingView()
                      : _isProcessing
                          ? _buildProcessingView()
                          : _buildPaymentView(),
        ),
      ),
    );
  }

  Widget _buildPaymentView() {
    return SingleChildScrollView(
      key: const ValueKey('payment'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        // Header
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(_getResponsivePaddingDialog(context, 8, 10, 12)),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.payment,
                color: Colors.green,
                size: _getResponsiveFontSizeDialog(context, 20, 24, 28),
              ),
            ),
            SizedBox(width: _getResponsivePaddingDialog(context, 12, 14, 16)),
            Expanded(
              child: Text(
                'Payment',
                style: TextStyle(
                  fontSize: _getResponsiveFontSizeDialog(context, 18, 20, 22),
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        SizedBox(height: _getResponsivePaddingDialog(context, 16, 20, 24)),
        // Order Summary
        Container(
          padding: EdgeInsets.all(_getResponsivePaddingDialog(context, 12, 14, 16)),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: _getResponsiveFontSizeDialog(context, 14, 15, 16),
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: _getResponsivePaddingDialog(context, 8, 10, 12)),
              _buildSummaryRow('Rice Type', widget.riceName),
              _buildSummaryRow('Weight', '${widget.weight.toStringAsFixed(2)} kg'),
              _buildSummaryRow('Price per Kg', '₱${widget.price.toStringAsFixed(2)}'),
              const Divider(height: 24),
              _buildSummaryRow(
                'Total Amount',
                '₱${widget.totalCost.toStringAsFixed(2)}',
                isTotal: true,
              ),
            ],
          ),
        ),
        SizedBox(height: _getResponsivePaddingDialog(context, 16, 20, 24)),
        // Payment Methods
        Text(
          'Select Payment Method',
          style: TextStyle(
            fontSize: _getResponsiveFontSizeDialog(context, 14, 15, 16),
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: _getResponsivePaddingDialog(context, 8, 10, 12)),
        _buildPaymentMethodOption('cash', 'Cash', Icons.money),
        _buildPaymentMethodOption('gcash', 'GCash', Icons.phone_android),
        if (_selectedPaymentMethod == 'gcash') ...[
          _buildCredentialFields(),
        ],
        _buildPaymentMethodOption('paymaya', 'PayMaya', Icons.account_balance_wallet),
        if (_selectedPaymentMethod == 'paymaya') ...[
          _buildCredentialFields(),
        ],
        _buildPaymentMethodOption('bank', 'Bank', Icons.account_balance),
        if (_selectedPaymentMethod == 'bank') ...[
          _buildCredentialFields(),
        ],
        SizedBox(height: _getResponsivePaddingDialog(context, 16, 20, 24)),
        // Pay Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _processPayment(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                vertical: _getResponsivePaddingDialog(context, 12, 14, 16),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: _getResponsiveFontSizeDialog(context, 16, 18, 20)),
                SizedBox(width: _getResponsivePaddingDialog(context, 6, 7, 8)),
                Text(
                  'Pay Now',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSizeDialog(context, 14, 15, 16),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: _getResponsivePaddingDialog(context, 2, 3, 4)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
              color: Colors.grey[700],
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
              color: isTotal ? Colors.green : Colors.black87,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodOption(String value, String label, IconData icon) {
    final isSelected = _selectedPaymentMethod == value;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
          // Clear credentials when switching payment methods
          _accountNumberController.clear();
          _passwordController.clear();
          _bankNameController.clear();
          
          // Auto-set "09" prefix for GCash and Maya
          if (value == 'gcash' || value == 'paymaya') {
            _accountNumberController.text = '09';
            _accountNumberController.selection = TextSelection.collapsed(offset: 2);
          }
        });
      },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isSelected 
                  ? Colors.green.withOpacity(0.12) 
                  : Colors.grey[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected 
                    ? Colors.green 
                    : Colors.grey[300]!,
                width: isSelected ? 2.5 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.green.withOpacity(0.15)
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? Colors.green[700] : Colors.grey[700],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.green[700] : Colors.black87,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCredentialFields() {
    if (_selectedPaymentMethod == 'bank') {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue[50]!,
              Colors.blue[100]!,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.blue[200]!,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.account_balance,
                    color: Colors.blue[700],
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Bank Account Details',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _bankNameController,
              style: const TextStyle(fontSize: 15),
              decoration: InputDecoration(
                labelText: 'Bank Name',
                hintText: 'e.g., BDO, BPI, Metrobank',
                prefixIcon: Icon(Icons.account_balance, color: Colors.blue[700]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.blue[700]!, width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _accountNumberController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 15),
              decoration: InputDecoration(
                labelText: 'Account Number',
                hintText: 'Enter your account number',
                prefixIcon: Icon(Icons.numbers, color: Colors.blue[700]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.blue[700]!, width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              style: const TextStyle(fontSize: 15),
              decoration: InputDecoration(
                labelText: 'Password/PIN',
                hintText: 'Enter your password or PIN',
                prefixIcon: Icon(Icons.lock, color: Colors.blue[700]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.blue[700]!, width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ],
        ),
      );
    } else if (_selectedPaymentMethod == 'gcash') {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF003D7A).withOpacity(0.08),
              const Color(0xFF003D7A).withOpacity(0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF003D7A).withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF003D7A).withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF003D7A).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.phone_android,
                    color: Color(0xFF003D7A),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'GCash Account Details',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _accountNumberController,
              keyboardType: TextInputType.phone,
              maxLength: 11,
              style: const TextStyle(fontSize: 15),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _PhoneNumberFormatter(),
              ],
              onTap: () {
                if (_accountNumberController.text.isEmpty) {
                  _accountNumberController.text = '09';
                  _accountNumberController.selection = TextSelection.fromPosition(
                    TextPosition(offset: _accountNumberController.text.length),
                  );
                }
              },
              decoration: InputDecoration(
                labelText: 'GCash Mobile Number',
                hintText: '09XX XXX XXXX',
                prefixIcon: const Icon(Icons.phone, color: Color(0xFF003D7A)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF003D7A), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              style: const TextStyle(fontSize: 15),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                labelText: 'GCash MPIN',
                hintText: 'Enter your 4-digit MPIN',
                prefixIcon: const Icon(Icons.lock, color: Color(0xFF003D7A)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF003D7A), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ],
        ),
      );
    } else if (_selectedPaymentMethod == 'paymaya') {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF00A3E0).withOpacity(0.08),
              const Color(0xFF00A3E0).withOpacity(0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF00A3E0).withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00A3E0).withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00A3E0).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    color: Color(0xFF00A3E0),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Maya Account Details',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _accountNumberController,
              keyboardType: TextInputType.phone,
              maxLength: 11,
              style: const TextStyle(fontSize: 15),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _PhoneNumberFormatter(),
              ],
              onTap: () {
                if (_accountNumberController.text.isEmpty) {
                  _accountNumberController.text = '09';
                  _accountNumberController.selection = TextSelection.fromPosition(
                    TextPosition(offset: _accountNumberController.text.length),
                  );
                }
              },
              decoration: InputDecoration(
                labelText: 'Maya Mobile Number',
                hintText: '09XX XXX XXXX',
                prefixIcon: const Icon(Icons.phone, color: Color(0xFF00A3E0)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF00A3E0), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              style: const TextStyle(fontSize: 15),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                labelText: 'Maya PIN',
                hintText: 'Enter your 4-digit PIN',
                prefixIcon: const Icon(Icons.lock, color: Color(0xFF00A3E0)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF00A3E0), width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildProcessingView() {
    return Container(
      key: const ValueKey('processing'),
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: 200,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(
                scale: animation,
                child: FadeTransition(
                  opacity: animation,
                  child: child,
                ),
              );
            },
            child: _paymentComplete
                ? Container(
                    key: const ValueKey('check'),
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 50,
                    ),
                  )
                : const SizedBox(
                    key: ValueKey('loading'),
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                      strokeWidth: 5,
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: Text(
              _paymentComplete ? 'Payment Processed!' : 'Processing Payment...',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: Text(
              _paymentComplete
                  ? 'Payment successful'
                  : 'Please wait while we process your payment',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDispensingView() {
    final isDispensing = _currentStatus == 'dispensing';
    final isSealing = _currentStatus == 'sealing';
    final isVerySmallScreen = _isVerySmallScreenDialog(context);
    final isSmallScreen = _isSmallScreenDialog(context);
    
    return Container(
      key: ValueKey('dispensing-$_currentStatus'),
      padding: EdgeInsets.all(_getResponsivePaddingDialog(context, 20, 24, 32)),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Order Info (top)
          Container(
            padding: EdgeInsets.all(_getResponsivePaddingDialog(context, 12, 14, 16)),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Rice Variety',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
                      ),
                    ),
                    Text(
                      widget.riceName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Price per Kg',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
                      ),
                    ),
                    Text(
                      '₱${widget.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (isDispensing) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cost',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
                        ),
                      ),
                      Text(
                        '₱${widget.totalCost.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: _getResponsivePaddingDialog(context, 24, 32, 40)),
          // Animated Loading Indicator with Icon Inside or Checkmark
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(
                scale: Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.elasticOut,
                  ),
                ),
                child: FadeTransition(
                  opacity: animation,
                  child: child,
                ),
              );
            },
            child: (isDispensing && _dispensingComplete) || (isSealing && _sealingComplete)
                ? Container(
                    key: ValueKey('check-${isDispensing ? 'dispensing' : 'sealing'}'),
                    width: isVerySmallScreen ? 100 : (isSmallScreen ? 110 : 120),
                    height: isVerySmallScreen ? 100 : (isSmallScreen ? 110 : 120),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (isDispensing ? Colors.green : Colors.orange),
                      boxShadow: [
                        BoxShadow(
                          color: (isDispensing ? Colors.green : Colors.orange).withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: isVerySmallScreen ? 50 : (isSmallScreen ? 55 : 60),
                    ),
                  )
                : AnimatedBuilder(
                    key: ValueKey('loading-${isDispensing ? 'dispensing' : 'sealing'}'),
                    animation: isDispensing ? _dispensingAnimation : _sealingAnimation,
                    builder: (context, child) {
                      // Create smooth pulse effect (heartbeat-like) that goes from 0.8 to 1.0 and back
                      final pulseValue = 0.8 + (isDispensing ? _dispensingAnimation.value : _sealingAnimation.value) * 0.2;
                      // Smooth vertical movement for icon
                      final iconOffset = -3 * (0.5 - (isDispensing ? _dispensingAnimation.value : _sealingAnimation.value).abs()) * 2;
                      
                      return Transform.scale(
                        scale: pulseValue,
                        child: Container(
                          width: isVerySmallScreen ? 100 : (isSmallScreen ? 110 : 120),
                          height: isVerySmallScreen ? 100 : (isSmallScreen ? 110 : 120),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (isDispensing ? Colors.green : Colors.orange).withOpacity(0.2),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Circular Progress Indicator
                              SizedBox(
                                width: 100,
                                height: 100,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isDispensing ? Colors.green : Colors.orange,
                                  ),
                                  strokeWidth: 6,
                                  value: null,
                                ),
                              ),
                              // Icon inside the circle with smooth movement
                              Transform.translate(
                                offset: Offset(0, iconOffset),
                                child: Icon(
                                  isDispensing ? Icons.inventory_2 : Icons.local_fire_department,
                                  size: 40,
                                  color: isDispensing ? Colors.green : Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 20),
          // Status Bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.green[900],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  isDispensing
                      ? (_dispensingComplete ? 'Dispensing Complete!' : 'Dispensing Rice...')
                      : (_sealingComplete ? 'Sealing Complete!' : 'Heat Sealing Package...'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: _getResponsiveFontSizeDialog(context, 16, 18, 20),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: _getResponsivePaddingDialog(context, 8, 10, 12)),
                if (isDispensing) ...[
                  if (_dispensingComplete)
                    Text(
                      'Rice dispensed successfully',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: _getResponsiveFontSizeDialog(context, 11, 12, 13),
                      ),
                    )
                  else ...[
                    Text(
                      'Servo Motor Active',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: _getResponsiveFontSizeDialog(context, 11, 12, 13),
                      ),
                    ),
                    SizedBox(height: _getResponsivePaddingDialog(context, 2, 3, 4)),
                    Text(
                      'Load Cell Measuring',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: _getResponsiveFontSizeDialog(context, 11, 12, 13),
                      ),
                    ),
                  ],
                ] else if (isSealing) ...[
                  Text(
                    _sealingComplete
                        ? 'Package sealed successfully'
                        : 'Please wait for sealing complete',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: _getResponsiveFontSizeDialog(context, 11, 12, 13),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return SingleChildScrollView(
      key: const ValueKey('success'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Receipt Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(_getResponsivePaddingDialog(context, 16, 20, 24)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ARICE Receipt Title
                Text(
                  'ARICE Receipt',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSizeDialog(context, 20, 22, 24),
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: _getResponsivePaddingDialog(context, 12, 14, 16)),
                // Dashed Line
                CustomPaint(
                  painter: DashedLinePainter(),
                  child: const SizedBox(height: 1, width: double.infinity),
                ),
                const SizedBox(height: 16),
                // Transaction Details
                _buildReceiptRow('Date', _formatDateTime(DateTime.now())),
                const SizedBox(height: 8),
                _buildReceiptRow('Item', widget.riceName),
                const SizedBox(height: 8),
                _buildReceiptRow('Weight', '${widget.weight.toStringAsFixed(2)} kg', isBold: true),
                const SizedBox(height: 8),
                _buildReceiptRow('Payment Method', _getPaymentMethodDisplayName(_selectedPaymentMethod)),
                const SizedBox(height: 8),
                _buildReceiptRow('Total Paid', '₱${widget.totalCost.toStringAsFixed(2)}', isBold: true, isTotal: true),
                const SizedBox(height: 20),
                // AI ASSISTANT Section
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(_getResponsivePaddingDialog(context, 12, 14, 16)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD), // Light blue
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.psychology, color: Colors.blue[700], size: _getResponsiveFontSizeDialog(context, 14, 16, 18)),
                          SizedBox(width: _getResponsivePaddingDialog(context, 4, 5, 6)),
                          Text(
                            'AI ASSISTANT',
                            style: TextStyle(
                              fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
                              fontWeight: FontWeight.w600,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: _getResponsivePaddingDialog(context, 8, 10, 12)),
                      _buildAIInfoRow('Nutrition', '~${_calculateCalories(widget.weight).toStringAsFixed(0)} kcal'),
                      const SizedBox(height: 6),
                      _buildAIInfoRow('Serves', '${_calculateServes(widget.weight)} people'),
                      const SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(_getResponsivePaddingDialog(context, 8, 9, 10)),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.restaurant_menu, size: _getResponsiveFontSizeDialog(context, 12, 13, 14), color: Colors.blue[800]),
                                SizedBox(width: _getResponsivePaddingDialog(context, 3, 3.5, 4)),
                                Text(
                                  'Cooking Tip:',
                                  style: TextStyle(
                                    fontSize: _getResponsiveFontSizeDialog(context, 10, 11, 12),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue[800],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: _getResponsivePaddingDialog(context, 4, 5, 6)),
                            Text(
                              _getCookingInstruction(widget.riceName, widget.weight),
                              style: TextStyle(
                                fontSize: _getResponsiveFontSizeDialog(context, 10, 11, 12),
                                color: Colors.blue[900],
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: _getResponsivePaddingDialog(context, 16, 20, 24)),
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _printReceipt(context),
                  icon: Icon(Icons.print, size: _getResponsiveFontSizeDialog(context, 16, 18, 20)),
                  label: Text(
                    'Print',
                    style: TextStyle(
                      fontSize: _getResponsiveFontSizeDialog(context, 14, 15, 16),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      vertical: _getResponsivePaddingDialog(context, 10, 12, 14),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
              ),
              SizedBox(width: _getResponsivePaddingDialog(context, 8, 10, 12)),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      vertical: _getResponsivePaddingDialog(context, 12, 14, 16),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Done',
                    style: TextStyle(
                      fontSize: _getResponsiveFontSizeDialog(context, 14, 15, 16),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isBold = false, bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
            color: Colors.grey[700],
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: _getResponsiveFontSizeDialog(context, 12, 13, 14),
            color: isTotal ? Colors.green : Colors.black87,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildAIInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: _getResponsiveFontSizeDialog(context, 11, 12, 13),
            color: Colors.blue[900],
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: _getResponsiveFontSizeDialog(context, 11, 12, 13),
            color: Colors.blue[900],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final month = months[dateTime.month - 1];
    final day = dateTime.day;
    final year = dateTime.year;
    final hour = dateTime.hour > 12 ? dateTime.hour - 12 : (dateTime.hour == 0 ? 12 : dateTime.hour);
    final hourStr = hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$month $day, $year $hourStr:$minute $period';
  }

  String _getPaymentMethodDisplayName(String method) {
    switch (method) {
      case 'cash':
        return 'Cash';
      case 'gcash':
        return 'GCash';
      case 'paymaya':
        return 'Maya';
      case 'bank':
        return 'Bank';
      default:
        return method;
    }
  }

  // Get AI Assistant information based on rice type with 100 variations
  Map<String, dynamic> _getAIInfo(String riceName) {
    final name = riceName.toLowerCase().trim();
    final random = DateTime.now().millisecondsSinceEpoch % 100; // 0-99 variations
    
    // Premium Sinandomeng / Sinandomeng Rice
    if (name.contains('sinandomeng')) {
      final instructions = _getSinandomengInstructions();
      return {
        'caloriesPerKg': 1300,
        'servesPerKg': '4-5',
        'cookingInstruction': instructions[random % instructions.length],
        'nutritionNote': 'Popular Filipino rice variety, soft and slightly sticky when cooked.',
      };
    }
    // Jasmine Rice
    else if (name.contains('jasmine')) {
      final instructions = _getJasmineInstructions();
      return {
        'caloriesPerKg': 1300,
        'servesPerKg': '4-5',
        'cookingInstruction': instructions[random % instructions.length],
        'nutritionNote': 'Fragrant and slightly sticky when cooked, perfect for Asian dishes.',
      };
    }
    // Basmati Rice
    else if (name.contains('basmati')) {
      final instructions = _getBasmatiInstructions();
      return {
        'caloriesPerKg': 1200,
        'servesPerKg': '5-6',
        'cookingInstruction': instructions[random % instructions.length],
        'nutritionNote': 'Long-grain, aromatic rice that stays separate when cooked, ideal for biryani and pilaf.',
      };
    }
    // Brown Rice
    else if (name.contains('brown')) {
      final instructions = _getBrownRiceInstructions();
      return {
        'caloriesPerKg': 1110,
        'servesPerKg': '4-5',
        'cookingInstruction': instructions[random % instructions.length],
        'nutritionNote': 'Whole grain rice with bran layer, rich in fiber, vitamins, and minerals.',
      };
    }
    // White Rice (generic)
    else if (name.contains('white') || name.contains('regular')) {
      final instructions = _getWhiteRiceInstructions();
      return {
        'caloriesPerKg': 1300,
        'servesPerKg': '4-5',
        'cookingInstruction': instructions[random % instructions.length],
        'nutritionNote': 'Standard white rice, versatile and perfect for everyday meals.',
      };
    }
    // Sticky/Glutinous Rice
    else if (name.contains('sticky') || name.contains('glutinous') || name.contains('malagkit')) {
      final instructions = _getStickyRiceInstructions();
      return {
        'caloriesPerKg': 1300,
        'servesPerKg': '5-6',
        'cookingInstruction': instructions[random % instructions.length],
        'nutritionNote': 'Sticky texture when cooked, commonly used in Filipino desserts and sweet dishes.',
      };
    }
    // Red Rice
    else if (name.contains('red')) {
      final instructions = _getRedRiceInstructions();
      return {
        'caloriesPerKg': 1110,
        'servesPerKg': '4-5',
        'cookingInstruction': instructions[random % instructions.length],
        'nutritionNote': 'Nutritious whole grain rice with natural red color from anthocyanins, rich in antioxidants.',
      };
    }
    // Black Rice
    else if (name.contains('black')) {
      final instructions = _getBlackRiceInstructions();
      return {
        'caloriesPerKg': 1110,
        'servesPerKg': '4-5',
        'cookingInstruction': instructions[random % instructions.length],
        'nutritionNote': 'Premium rice with high antioxidant content, nutty flavor, and deep purple-black color when cooked.',
      };
    }
    // Default (for unknown rice types)
    else {
      final instructions = _getDefaultInstructions();
      return {
        'caloriesPerKg': 1300,
        'servesPerKg': '4-5',
        'cookingInstruction': instructions[random % instructions.length],
        'nutritionNote': 'Standard cooking method that works well for most rice varieties.',
      };
    }
  }

  // 100 variations of cooking instructions for each rice type
  List<String> _getSinandomengInstructions() {
    return [
      'For best results, rinse the rice until water runs clear. Use 1.5 cups of water for every 1 cup of rice. Cook for 15-18 minutes on medium heat, then let it rest for 5 minutes before fluffing. Perfect for daily meals!',
      'Rinse Sinandomeng rice 2-3 times to remove excess starch. Use 1.5:1 water ratio. Bring to boil, then simmer for 15-18 minutes. Let stand covered for 5 minutes before serving.',
      'Wash rice thoroughly until water is clear. Add 1.5 cups water per cup of rice. Cook on medium heat for 15-18 minutes. Rest for 5 minutes, then fluff with fork.',
      'Soak Sinandomeng for 15 minutes before cooking for fluffier results. Use 1.5 cups water per cup rice. Cook 15-18 minutes, rest 5 minutes covered.',
      'Rinse until water runs clear. Use 1.5:1 water ratio. Bring to boil, reduce heat, cover and simmer 15-18 minutes. Let rest 5 minutes before fluffing.',
      'For perfect Sinandomeng, wash 2-3 times. Add 1.5 cups water per cup rice. Cook 15-18 minutes on medium. Rest covered 5 minutes, then fluff gently.',
      'Rinse rice well to remove starch. Use 1.5 cups water for every cup of rice. Simmer covered for 15-18 minutes. Let stand 5 minutes before serving.',
      'Wash Sinandomeng until water is mostly clear. Use 1.5:1 water ratio. Cook on medium heat 15-18 minutes. Rest covered 5 minutes, fluff with fork.',
      'Rinse 2-3 times until water runs clear. Add 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest 5 minutes covered before fluffing.',
      'For best texture, rinse thoroughly. Use 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Let rest 5 minutes, then fluff gently.',
      'Wash rice until water is clear. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Rest 5 minutes before serving. Perfect for Filipino dishes!',
      'Rinse Sinandomeng 2-3 times. Add 1.5 cups water per cup rice. Cook on medium heat 15-18 minutes. Let stand covered 5 minutes, fluff with fork.',
      'For fluffy rice, rinse until water runs clear. Use 1.5 cups water per cup rice. Cook 15-18 minutes, rest 5 minutes covered before fluffing.',
      'Wash thoroughly to remove excess starch. Use 1.5:1 water ratio. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, then fluff gently.',
      'Rinse 2-3 times until water is mostly clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Let rest 5 minutes before serving.',
      'For perfect Sinandomeng, rinse until clear. Use 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'Wash rice well to remove starch. Use 1.5:1 water ratio. Cook on medium heat 15-18 minutes. Let stand covered 5 minutes before fluffing.',
      'Rinse thoroughly until water runs clear. Add 1.5 cups water per cup rice. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes.',
      'For best results, rinse 2-3 times. Use 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Rest covered 5 minutes, then fluff.',
      'Wash Sinandomeng until water is clear. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Let rest 5 minutes before serving. Perfect texture!',
      'Rinse until water runs mostly clear. Add 1.5 cups water per cup rice. Cook 15-18 minutes on medium heat. Rest 5 minutes covered, fluff gently.',
      'For fluffy results, rinse thoroughly. Use 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes before fluffing.',
      'Wash 2-3 times to remove excess starch. Use 1.5:1 water ratio. Cook on medium 15-18 minutes. Let stand 5 minutes, then fluff with fork.',
      'Rinse Sinandomeng until clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes, rest 5 minutes covered. Fluff gently before serving.',
      'For perfect texture, rinse well. Use 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, then fluff with fork.',
      'Wash thoroughly until water is clear. Use 1.5:1 water ratio. Cook 15-18 minutes on medium. Let rest covered 5 minutes before serving.',
      'Rinse 2-3 times until mostly clear. Add 1.5 cups water per cup rice. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes.',
      'For best Sinandomeng, rinse until clear. Use 1.5 cups water per cup rice. Cook on medium 15-18 minutes. Rest covered 5 minutes, fluff gently.',
      'Wash rice well to remove starch. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Let stand 5 minutes before fluffing with fork.',
      'Rinse thoroughly 2-3 times. Add 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Rest 5 minutes covered, then fluff.',
      'For fluffy rice, rinse until clear. Use 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes before serving.',
      'Wash Sinandomeng until water runs clear. Use 1.5:1 water ratio. Cook 15-18 minutes on medium heat. Let rest 5 minutes, fluff with fork.',
      'Rinse 2-3 times until mostly clear. Add 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, then fluff gently.',
      'For perfect results, rinse thoroughly. Use 1.5 cups water per cup rice. Cook on medium 15-18 minutes. Rest covered 5 minutes before fluffing.',
      'Wash well to remove excess starch. Use 1.5:1 water ratio. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'Rinse until water is clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Let stand covered 5 minutes, then fluff.',
      'For best texture, rinse 2-3 times. Use 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes before serving.',
      'Wash Sinandomeng thoroughly until clear. Use 1.5:1 water ratio. Cook 15-18 minutes on medium heat. Rest 5 minutes covered, fluff gently.',
      'Rinse until water runs mostly clear. Add 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, then fluff.',
      'For fluffy results, rinse well. Use 1.5 cups water per cup rice. Cook on medium 15-18 minutes. Let rest 5 minutes, fluff with fork.',
      'Wash 2-3 times to remove starch. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Rest covered 5 minutes before fluffing gently.',
      'Rinse Sinandomeng until clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes, rest 5 minutes covered. Fluff with fork before serving.',
      'For perfect Sinandomeng, rinse thoroughly. Use 1.5 cups water per cup rice. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes.',
      'Wash rice until water is clear. Use 1.5:1 water ratio. Cook on medium 15-18 minutes. Let stand covered 5 minutes, then fluff gently.',
      'Rinse 2-3 times until mostly clear. Add 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'For best results, rinse well. Use 1.5 cups water per cup rice. Cook 15-18 minutes on medium. Rest covered 5 minutes before serving.',
      'Wash thoroughly to remove excess starch. Use 1.5:1 water ratio. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, fluff gently.',
      'Rinse until water runs clear. Add 1.5 cups water per cup of rice. Cook on medium 15-18 minutes. Let rest 5 minutes, then fluff with fork.',
      'For fluffy texture, rinse 2-3 times. Use 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes covered, fluff gently.',
      'Wash Sinandomeng until clear. Use 1.5:1 water ratio. Cook 15-18 minutes on medium heat. Rest covered 5 minutes before fluffing.',
      'Rinse thoroughly until mostly clear. Add 1.5 cups water per cup rice. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes.',
      'For perfect rice, rinse well. Use 1.5 cups water per cup rice. Cook on medium 15-18 minutes. Let stand covered 5 minutes, fluff with fork.',
      'Wash 2-3 times to remove starch. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Rest 5 minutes, then fluff gently before serving.',
      'Rinse until water is clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Rest covered 5 minutes, fluff with fork.',
      'For best Sinandomeng, rinse thoroughly. Use 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes before fluffing.',
      'Wash rice well until clear. Use 1.5:1 water ratio. Cook on medium 15-18 minutes. Let rest 5 minutes covered, then fluff gently.',
      'Rinse 2-3 times until mostly clear. Add 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'For fluffy results, rinse until clear. Use 1.5 cups water per cup rice. Cook 15-18 minutes on medium. Rest covered 5 minutes before serving.',
      'Wash Sinandomeng thoroughly. Use 1.5:1 water ratio. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes, fluff gently.',
      'Rinse until water runs clear. Add 1.5 cups water per cup of rice. Cook on medium 15-18 minutes. Let stand covered 5 minutes, fluff with fork.',
      'For perfect texture, rinse 2-3 times. Use 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, then fluff gently.',
      'Wash well to remove excess starch. Use 1.5:1 water ratio. Cook 15-18 minutes on medium heat. Rest covered 5 minutes before fluffing.',
      'Rinse Sinandomeng until clear. Add 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, fluff with fork.',
      'For best results, rinse thoroughly. Use 1.5 cups water per cup rice. Cook on medium 15-18 minutes. Let rest 5 minutes, then fluff gently.',
      'Wash until water is mostly clear. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Rest covered 5 minutes, fluff with fork before serving.',
      'Rinse 2-3 times until clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Rest 5 minutes covered, fluff gently.',
      'For fluffy Sinandomeng, rinse well. Use 1.5 cups water per cup rice. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes.',
      'Wash thoroughly until clear. Use 1.5:1 water ratio. Cook on medium 15-18 minutes. Let stand covered 5 minutes, then fluff with fork.',
      'Rinse until water runs mostly clear. Add 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, fluff gently.',
      'For perfect rice, rinse 2-3 times. Use 1.5 cups water per cup rice. Cook 15-18 minutes on medium. Rest covered 5 minutes before fluffing.',
      'Wash Sinandomeng well to remove starch. Use 1.5:1 water ratio. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, fluff with fork.',
      'Rinse until clear. Add 1.5 cups water per cup of rice. Cook on medium 15-18 minutes. Let rest 5 minutes, then fluff gently before serving.',
      'For best texture, rinse thoroughly. Use 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest covered 5 minutes, fluff with fork.',
      'Wash 2-3 times until mostly clear. Use 1.5:1 water ratio. Cook 15-18 minutes on medium heat. Rest 5 minutes, fluff gently.',
      'Rinse Sinandomeng until water is clear. Add 1.5 cups water per cup rice. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes.',
      'For fluffy results, rinse well. Use 1.5 cups water per cup rice. Cook on medium 15-18 minutes. Let stand covered 5 minutes, fluff with fork.',
      'Wash thoroughly until clear. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Rest 5 minutes, then fluff gently before serving.',
      'Rinse 2-3 times until mostly clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Rest covered 5 minutes, fluff with fork.',
      'For perfect Sinandomeng, rinse until clear. Use 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, fluff gently.',
      'Wash rice well to remove starch. Use 1.5:1 water ratio. Cook on medium 15-18 minutes. Let rest 5 minutes, then fluff with fork.',
      'Rinse until water runs clear. Add 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes covered, fluff gently.',
      'For best results, rinse 2-3 times. Use 1.5 cups water per cup rice. Cook 15-18 minutes on medium. Rest covered 5 minutes before fluffing.',
      'Wash Sinandomeng thoroughly until clear. Use 1.5:1 water ratio. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'Rinse until mostly clear. Add 1.5 cups water per cup of rice. Cook on medium 15-18 minutes. Let stand covered 5 minutes, then fluff gently.',
      'For fluffy texture, rinse well. Use 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, fluff with fork before serving.',
      'Wash 2-3 times to remove excess starch. Use 1.5:1 water ratio. Cook 15-18 minutes on medium heat. Rest covered 5 minutes, fluff gently.',
      'Rinse Sinandomeng until clear. Add 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, then fluff with fork.',
      'For perfect rice, rinse thoroughly. Use 1.5 cups water per cup rice. Cook on medium 15-18 minutes. Let rest 5 minutes, fluff gently.',
      'Wash until water is clear. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Rest covered 5 minutes, fluff with fork before serving.',
      'Rinse 2-3 times until mostly clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Rest 5 minutes, then fluff gently.',
      'For best Sinandomeng, rinse well. Use 1.5 cups water per cup rice. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'Wash thoroughly to remove starch. Use 1.5:1 water ratio. Cook on medium 15-18 minutes. Let stand covered 5 minutes, fluff gently.',
      'Rinse until water runs clear. Add 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes covered, then fluff with fork.',
      'For fluffy results, rinse 2-3 times. Use 1.5 cups water per cup rice. Cook 15-18 minutes on medium. Rest covered 5 minutes, fluff gently.',
      'Wash Sinandomeng until clear. Use 1.5:1 water ratio. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, fluff with fork before serving.',
      'Rinse until mostly clear. Add 1.5 cups water per cup of rice. Cook on medium 15-18 minutes. Let rest 5 minutes, then fluff gently.',
      'For perfect texture, rinse well. Use 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'Wash 2-3 times until clear. Use 1.5:1 water ratio. Cook 15-18 minutes on medium heat. Rest covered 5 minutes, fluff gently before serving.',
      'Rinse Sinandomeng thoroughly until clear. Add 1.5 cups water per cup rice. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'For best results, rinse until clear. Use 1.5 cups water per cup rice. Cook on medium 15-18 minutes. Let stand covered 5 minutes, then fluff gently.',
      'Wash well to remove excess starch. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Rest 5 minutes, fluff with fork before serving.',
      'Rinse 2-3 times until mostly clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Rest covered 5 minutes, fluff gently.',
      'For fluffy Sinandomeng, rinse thoroughly. Use 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, fluff with fork.',
      'Wash until water is clear. Use 1.5:1 water ratio. Cook on medium 15-18 minutes. Let rest 5 minutes, then fluff gently before serving.',
      'Rinse Sinandomeng until clear. Add 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes covered, fluff with fork.',
      'For perfect rice, rinse 2-3 times. Use 1.5 cups water per cup rice. Cook 15-18 minutes on medium. Rest covered 5 minutes, fluff gently.',
      'Wash thoroughly until mostly clear. Use 1.5:1 water ratio. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'Rinse until clear. Add 1.5 cups water per cup of rice. Cook on medium 15-18 minutes. Let stand covered 5 minutes, then fluff gently.',
      'For best texture, rinse well. Use 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, fluff with fork before serving.',
      'Wash Sinandomeng 2-3 times until clear. Use 1.5:1 water ratio. Cook 15-18 minutes on medium heat. Rest covered 5 minutes, fluff gently.',
      'Rinse until water runs clear. Add 1.5 cups water per cup rice. Bring to boil, simmer 15-18 minutes. Rest covered 5 minutes, fluff with fork.',
      'For fluffy results, rinse thoroughly. Use 1.5 cups water per cup rice. Cook on medium 15-18 minutes. Let rest 5 minutes, then fluff gently.',
      'Wash until mostly clear. Use 1.5:1 water ratio. Simmer covered 15-18 minutes. Rest 5 minutes covered, fluff with fork before serving.',
      'Rinse 2-3 times until clear. Add 1.5 cups water per cup of rice. Cook 15-18 minutes on medium. Rest covered 5 minutes, fluff gently.',
      'For perfect Sinandomeng, rinse well. Use 1.5 cups water per cup rice. Bring to boil, reduce heat, cover 15-18 minutes. Rest 5 minutes, fluff with fork.',
      'Wash thoroughly to remove starch. Use 1.5:1 water ratio. Cook on medium 15-18 minutes. Let stand covered 5 minutes, fluff gently.',
      'Rinse Sinandomeng until clear. Add 1.5 cups water per cup rice. Simmer covered 15-18 minutes. Rest 5 minutes, then fluff with fork before serving.',
    ];
  }

  double _calculateCalories(double weightKg) {
    final aiInfo = _getAIInfo(widget.riceName);
    final caloriesPerKg = aiInfo['caloriesPerKg'] as int;
    // Calculate calories based on actual weight purchased
    final totalCalories = weightKg * caloriesPerKg;
    return totalCalories;
  }

  String _calculateServes(double weightKg) {
    final aiInfo = _getAIInfo(widget.riceName);
    final servesRange = aiInfo['servesPerKg'] as String;
    // Calculate based on actual weight purchased (servesPerKg is per kg)
    final parts = servesRange.split('-');
    if (parts.length == 2) {
      final minPerKg = double.parse(parts[0]);
      final maxPerKg = double.parse(parts[1]);
      
      // Calculate exact serves based on weight
      final minServesExact = weightKg * minPerKg;
      final maxServesExact = weightKg * maxPerKg;
      
      // For very small weights, show decimal or fraction
      if (weightKg < 0.5) {
        // For small amounts, show more precise calculation
        if (minServesExact < 1) {
          // Show as fraction or decimal
          if (minServesExact < 0.5) {
            return 'Less than 1';
          } else {
            return '1';
          }
        } else {
          // Round to 1 decimal for accuracy
          final minRounded = (minServesExact * 10).round() / 10;
          final maxRounded = (maxServesExact * 10).round() / 10;
          if (minRounded == maxRounded) {
            return minRounded.toStringAsFixed(1);
          }
          return '${minRounded.toStringAsFixed(1)}-${maxRounded.toStringAsFixed(1)}';
        }
      } else {
        // For larger weights, round to whole numbers
        final minServes = minServesExact.round();
        final maxServes = maxServesExact.round();
        // Ensure at least 1 person
        if (minServes < 1) {
          return maxServes >= 1 ? '1-$maxServes' : '1';
        }
        // If min and max are the same, show single number
        if (minServes == maxServes) {
          return minServes.toString();
        }
        return '$minServes-$maxServes';
      }
    }
    // If format is different, calculate based on standard serving
    final servesExact = weightKg * 4.5; // Average 4-5 per kg
    if (weightKg < 0.5) {
      final rounded = (servesExact * 10).round() / 10;
      return rounded.toStringAsFixed(1);
    }
    final serves = servesExact.round();
    return serves < 1 ? '1' : '$serves-${serves + 1}';
  }

  // Helper methods for 100 variations of each rice type using template system
  List<String> _getJasmineInstructions() {
    final rinses = ['Rinse', 'Wash', 'Clean', 'Rinse thoroughly', 'Wash well'];
    final rinseCounts = ['', '2-3 times', 'until water runs clear', 'until mostly clear', 'thoroughly'];
    final waterRatios = ['1.5 cups water per cup rice', '1.5:1 water ratio', '1.5 cups of water for every 1 cup of rice'];
    final cookingMethods = ['Cook on medium heat', 'Simmer covered', 'Bring to boil then reduce heat', 'Cook on medium', 'Simmer on medium heat'];
    final times = ['15-18 minutes', '15 to 18 minutes', 'about 15-18 minutes'];
    final rests = ['Rest covered 5 minutes', 'Let stand covered 5 minutes', 'Let rest 5 minutes', 'Rest 5 minutes covered'];
    final fluffs = ['fluff with fork', 'fluff gently', 'fluff with a fork', 'gently fluff'];
    final extras = ['Perfect for Asian dishes!', 'Fragrant and delicious!', 'Ideal for Thai cuisine!', 'Great with curries!', ''];
    
    return List.generate(100, (index) {
      final rinse = rinses[index % rinses.length];
      final rinseCount = rinseCounts[(index ~/ 5) % rinseCounts.length];
      final water = waterRatios[(index ~/ 10) % waterRatios.length];
      final method = cookingMethods[(index ~/ 20) % cookingMethods.length];
      final time = times[(index ~/ 33) % times.length];
      final rest = rests[(index ~/ 25) % rests.length];
      final fluff = fluffs[(index ~/ 50) % fluffs.length];
      final extra = extras[index % extras.length];
      
      return '$rinse jasmine rice $rinseCount to remove excess starch. Use $water. $method for $time, then $rest before $fluff. $extra'.trim();
    });
  }

  List<String> _getBasmatiInstructions() {
    final rinses = ['Rinse', 'Wash', 'Clean', 'Rinse thoroughly'];
    final soaks = ['Soak for 30 minutes', 'Soak 30 minutes', 'Soak for at least 30 minutes', 'Soak 30 minutes minimum'];
    final waterRatios = ['1.75 cups water per cup rice', '1.75:1 water ratio', '1.75 cups of water for every 1 cup of rice'];
    final cookingMethods = ['Cook on low heat', 'Simmer on low', 'Cook gently on low heat', 'Simmer covered on low'];
    final times = ['15-20 minutes', '15 to 20 minutes', 'about 15-20 minutes'];
    final fluffs = ['Fluff gently', 'Fluff gently with fork', 'Gently fluff', 'Fluff with fork'];
    final grains = ['Grains stay separate', 'Grains should be separate', 'Grains remain separate and fluffy', 'Separate fluffy grains'];
    final extras = ['Perfect for biryani!', 'Ideal for pilaf!', 'Great for Indian dishes!', ''];
    
    return List.generate(100, (index) {
      final rinse = rinses[index % rinses.length];
      final soak = soaks[(index ~/ 5) % soaks.length];
      final water = waterRatios[(index ~/ 10) % waterRatios.length];
      final method = cookingMethods[(index ~/ 20) % cookingMethods.length];
      final time = times[(index ~/ 33) % times.length];
      final fluff = fluffs[(index ~/ 25) % fluffs.length];
      final grain = grains[(index ~/ 50) % grains.length];
      final extra = extras[index % extras.length];
      
      return '$rinse basmati rice until clear, then $soak before cooking. Use $water. $method for $time, then $fluff. $grain. $extra'.trim();
    });
  }

  List<String> _getBrownRiceInstructions() {
    final rinses = ['Rinse', 'Wash', 'Clean'];
    final soaks = ['Soak overnight', 'Soak for at least 4 hours', 'Soak overnight for best results', 'Soak 4+ hours'];
    final waterRatios = ['2 cups water per cup rice', '2:1 water ratio', '2 cups of water for every 1 cup of rice'];
    final cookingMethods = ['Cook on low heat', 'Simmer on low', 'Cook gently on low heat', 'Simmer covered on low'];
    final times = ['45-50 minutes', '45 to 50 minutes', 'about 45-50 minutes'];
    final rests = ['Rest 10 minutes', 'Let rest 10 minutes', 'Rest covered 10 minutes', 'Let stand 10 minutes'];
    final benefits = ['Rich in fiber', 'High in fiber and nutrients', 'Nutritious whole grain', 'High fiber content'];
    final extras = ['Whole grain goodness!', 'Nutritious and filling!', 'Rich in vitamins!', ''];
    
    return List.generate(100, (index) {
      final rinse = rinses[index % rinses.length];
      final soak = soaks[(index ~/ 5) % soaks.length];
      final water = waterRatios[(index ~/ 10) % waterRatios.length];
      final method = cookingMethods[(index ~/ 20) % cookingMethods.length];
      final time = times[(index ~/ 33) % times.length];
      final rest = rests[(index ~/ 25) % rests.length];
      final benefit = benefits[(index ~/ 50) % benefits.length];
      final extra = extras[index % extras.length];
      
      return '$rinse brown rice, then $soak for faster cooking. Use $water. $method for $time, then $rest. $benefit. $extra'.trim();
    });
  }

  List<String> _getWhiteRiceInstructions() {
    final rinses = ['Rinse', 'Wash', 'Clean', 'Rinse thoroughly'];
    final rinseCounts = ['2-3 times', 'until water runs clear', 'until mostly clear', 'thoroughly'];
    final waterRatios = ['1.5 cups water per cup rice', '1.5:1 water ratio', '1.5 cups of water for every 1 cup of rice'];
    final cookingMethods = ['Cook on medium heat', 'Simmer covered', 'Bring to boil then reduce heat', 'Cook on medium'];
    final times = ['15-20 minutes', '15 to 20 minutes', 'about 15-20 minutes'];
    final rests = ['Rest 5 minutes', 'Let rest 5 minutes', 'Rest covered 5 minutes', 'Let stand 5 minutes'];
    final extras = ['Versatile for all dishes!', 'Perfect for any meal!', 'Goes with everything!', 'Serve hot!', ''];
    
    return List.generate(100, (index) {
      final rinse = rinses[index % rinses.length];
      final rinseCount = rinseCounts[(index ~/ 5) % rinseCounts.length];
      final water = waterRatios[(index ~/ 10) % waterRatios.length];
      final method = cookingMethods[(index ~/ 20) % cookingMethods.length];
      final time = times[(index ~/ 33) % times.length];
      final rest = rests[(index ~/ 25) % rests.length];
      final extra = extras[index % extras.length];
      
      return '$rinse white rice $rinseCount. Use $water. $method for $time, then $rest before serving. $extra'.trim();
    });
  }

  List<String> _getStickyRiceInstructions() {
    final rinses = ['Rinse', 'Wash', 'Clean'];
    final soaks = ['Soak for at least 4 hours', 'Soak overnight', 'Soak 4+ hours', 'Soak for 4 hours minimum'];
    final waterRatios = ['1 cup water per cup rice', '1:1 water ratio', '1 cup of water for every 1 cup of rice'];
    final steams = ['Steam for', 'Steam', 'Steam for about'];
    final times = ['20-25 minutes', '20 to 25 minutes', 'about 20-25 minutes'];
    final untils = ['until sticky and translucent', 'until translucent', 'until sticky', 'until translucent and sticky'];
    final extras = ['Perfect for desserts like biko and suman!', 'Great for Filipino desserts!', 'Ideal for sweets!', 'Perfect for biko!', ''];
    
    return List.generate(100, (index) {
      final rinse = rinses[index % rinses.length];
      final soak = soaks[(index ~/ 5) % soaks.length];
      final water = waterRatios[(index ~/ 10) % waterRatios.length];
      final steam = steams[(index ~/ 20) % steams.length];
      final time = times[(index ~/ 33) % times.length];
      final until = untils[(index ~/ 25) % untils.length];
      final extra = extras[index % extras.length];
      
      return '$rinse sticky rice, then $soak for best results. Use $water. $steam $time $until. $extra'.trim();
    });
  }

  List<String> _getRedRiceInstructions() {
    final rinses = ['Rinse', 'Wash', 'Clean'];
    final soaks = ['Soak for 2 hours', 'Soak 2 hours', 'Soak for at least 2 hours', 'Soak 2 hours minimum'];
    final waterRatios = ['2 cups water per cup rice', '2:1 water ratio', '2 cups of water for every 1 cup of rice'];
    final cookingMethods = ['Cook on low heat', 'Simmer on low', 'Cook gently on low heat', 'Simmer covered on low'];
    final times = ['40-45 minutes', '40 to 45 minutes', 'about 40-45 minutes'];
    final colors = ['Natural red color from anthocyanins', 'Red color comes from anthocyanins', 'Beautiful red color', 'Rich red hue from anthocyanins'];
    final extras = ['Rich in antioxidants!', 'Nutritious and colorful!', 'Antioxidant rich!', ''];
    
    return List.generate(100, (index) {
      final rinse = rinses[index % rinses.length];
      final soak = soaks[(index ~/ 5) % soaks.length];
      final water = waterRatios[(index ~/ 10) % waterRatios.length];
      final method = cookingMethods[(index ~/ 20) % cookingMethods.length];
      final time = times[(index ~/ 33) % times.length];
      final color = colors[(index ~/ 25) % colors.length];
      final extra = extras[index % extras.length];
      
      return '$rinse red rice, then $soak to reduce cooking time. Use $water. $method for $time. $color. $extra'.trim();
    });
  }

  List<String> _getBlackRiceInstructions() {
    final rinses = ['Rinse', 'Wash', 'Clean'];
    final soaks = ['Soak for at least 1 hour', 'Soak 1 hour', 'Soak for 1 hour minimum', 'Soak 1+ hours'];
    final waterRatios = ['2 cups water per cup rice', '2:1 water ratio', '2 cups of water for every 1 cup of rice'];
    final cookingMethods = ['Cook on low heat', 'Simmer on low', 'Cook gently on low heat', 'Simmer covered on low'];
    final times = ['30-35 minutes', '30 to 35 minutes', 'about 30-35 minutes'];
    final benefits = ['Rich in antioxidants', 'High in antioxidants', 'Premium with antioxidants', 'Antioxidant rich'];
    final flavors = ['nutty flavor', 'nutty taste', 'nutty and nutritious', 'premium nutty flavor'];
    final extras = ['Premium quality!', 'Nutritious and delicious!', 'High antioxidant content!', ''];
    
    return List.generate(100, (index) {
      final rinse = rinses[index % rinses.length];
      final soak = soaks[(index ~/ 5) % soaks.length];
      final water = waterRatios[(index ~/ 10) % waterRatios.length];
      final method = cookingMethods[(index ~/ 20) % cookingMethods.length];
      final time = times[(index ~/ 33) % times.length];
      final benefit = benefits[(index ~/ 25) % benefits.length];
      final flavor = flavors[(index ~/ 50) % flavors.length];
      final extra = extras[index % extras.length];
      
      return '$rinse black rice, then $soak before cooking. Use $water. $method for $time. $benefit with $flavor. $extra'.trim();
    });
  }

  List<String> _getDefaultInstructions() {
    final rinses = ['Rinse', 'Wash', 'Clean', 'Rinse thoroughly'];
    final rinseCounts = ['until water runs clear', '2-3 times until mostly clear', 'until clear', 'thoroughly'];
    final waterRatios = ['1.5 cups water per cup rice', '1.5:1 water ratio', '1.5 cups of water for every 1 cup of rice'];
    final cookingMethods = ['Cook on medium heat', 'Simmer covered', 'Bring to boil then reduce heat', 'Cook on medium'];
    final times = ['15-20 minutes', '15 to 20 minutes', 'about 15-20 minutes'];
    final untils = ['until tender', 'until cooked', 'until done', ''];
    final rests = ['Rest 5 minutes', 'Let rest 5 minutes', 'Rest covered 5 minutes', 'Let stand 5 minutes'];
    final extras = ['Perfect texture!', 'Serve hot!', 'Delicious!', ''];
    
    return List.generate(100, (index) {
      final rinse = rinses[index % rinses.length];
      final rinseCount = rinseCounts[(index ~/ 5) % rinseCounts.length];
      final water = waterRatios[(index ~/ 10) % waterRatios.length];
      final method = cookingMethods[(index ~/ 20) % cookingMethods.length];
      final time = times[(index ~/ 33) % times.length];
      final until = untils[(index ~/ 25) % untils.length];
      final rest = rests[(index ~/ 50) % rests.length];
      final extra = extras[index % extras.length];
      
      return '$rinse rice $rinseCount. Use $water. $method for $time $until, then $rest before serving. $extra'.trim();
    });
  }

  // Round weight to nearest 0.1kg increment (0.1, 0.2, 0.3, ..., 1.0)
  double _roundWeightToNearest(double weight) {
    // Round to nearest 0.1kg
    final rounded = (weight * 10).round() / 10.0;
    // Clamp between 0.1 and 1.0
    return rounded.clamp(0.1, 1.0);
  }

  // Get weight-based cooking tips
  String _getCookingInstruction(String riceName, double weight) {
    // Round weight to nearest 0.1kg increment
    final roundedWeight = _roundWeightToNearest(weight);
    
    // Get tips for this specific weight
    final tips = _getWeightBasedTips(riceName, roundedWeight);
    
    // Randomize tip selection using weight and rice name as seed
    final seed = (riceName.hashCode + (roundedWeight * 1000).toInt() + DateTime.now().millisecondsSinceEpoch).abs();
    final random = seed % tips.length;
    
    return tips[random];
  }

  // Get 100 cooking tips for specific weight and rice type
  List<String> _getWeightBasedTips(String riceName, double weight) {
    // Generate tips based on rice type and weight
    if (riceName.toLowerCase().contains('jasmine')) {
      return _getJasmineWeightTips(weight);
    } else if (riceName.toLowerCase().contains('basmati')) {
      return _getBasmatiWeightTips(weight);
    } else if (riceName.toLowerCase().contains('brown')) {
      return _getBrownRiceWeightTips(weight);
    } else if (riceName.toLowerCase().contains('sinandomeng')) {
      return _getSinandomengWeightTips(weight);
    } else if (riceName.toLowerCase().contains('glutinous') || riceName.toLowerCase().contains('sticky') || riceName.toLowerCase().contains('malagkit')) {
      return _getGlutinousWeightTips(weight);
    } else if (riceName.toLowerCase().contains('red')) {
      return _getRedRiceWeightTips(weight);
    } else if (riceName.toLowerCase().contains('black')) {
      return _getBlackRiceWeightTips(weight);
    } else {
      return _getDefaultWeightTips(weight);
    }
  }

  // Generate 100 UNIQUE tips for each specific weight (0.1, 0.2, 0.3, ..., 1.0 kg) for Jasmine
  // Each weight has its own set of 100 different tips
  List<String> _getJasmineWeightTips(double weight) {
    final weightStr = weight.toStringAsFixed(1);
    final weightIndex = (weight * 10).toInt(); // 0.1=1, 0.2=2, ..., 1.0=10
    
    final rinses = ['Rinse', 'Wash', 'Clean', 'Rinse thoroughly', 'Wash well', 'Thoroughly rinse', 'Carefully wash', 'Gently rinse'];
    final rinseCounts = ['', '2-3 times', 'until water runs clear', 'until mostly clear', 'thoroughly', '2 times', '3 times', 'until clear'];
    final waterRatios = ['1.5 cups water per cup rice', '1.5:1 water ratio', '1.5 cups of water for every 1 cup of rice', '1.5 cups per cup', 'ratio of 1.5:1'];
    final cookingMethods = ['Cook on medium heat', 'Simmer covered', 'Bring to boil then reduce heat', 'Cook on medium', 'Simmer on medium heat', 'Cook gently on medium', 'Simmer on medium'];
    final times = ['15-18 minutes', '15 to 18 minutes', 'about 15-18 minutes', '15-18 mins', 'around 15-18 minutes'];
    final rests = ['Rest covered 5 minutes', 'Let stand covered 5 minutes', 'Let rest 5 minutes', 'Rest 5 minutes covered', 'Let it rest 5 minutes covered', 'Rest covered for 5 minutes'];
    final fluffs = ['fluff with fork', 'fluff gently', 'fluff with a fork', 'gently fluff', 'fluff using fork', 'carefully fluff'];
    final extras = ['Perfect for Asian dishes!', 'Fragrant and delicious!', 'Ideal for Thai cuisine!', 'Great with curries!', 'Perfect texture!', 'Delicious!', ''];
    
    // Use weight as seed to generate different tips for each weight
    return List.generate(100, (index) {
      // Combine weight index with tip index to create unique variations per weight
      final seed = (weightIndex * 1000 + index) % 10000;
      final rinse = rinses[(seed) % rinses.length];
      final rinseCount = rinseCounts[(seed ~/ 7) % rinseCounts.length];
      final water = waterRatios[(seed ~/ 13) % waterRatios.length];
      final method = cookingMethods[(seed ~/ 19) % cookingMethods.length];
      final time = times[(seed ~/ 23) % times.length];
      final rest = rests[(seed ~/ 29) % rests.length];
      final fluff = fluffs[(seed ~/ 31) % fluffs.length];
      final extra = extras[(seed ~/ 37) % extras.length];
      
      return 'For $weightStr kg jasmine rice: $rinse $rinseCount to remove excess starch. Use $water. $method for $time, then $rest before $fluff. $extra'.trim();
    });
  }

  // Generate 100 UNIQUE tips for each specific weight for Basmati
  List<String> _getBasmatiWeightTips(double weight) {
    final weightStr = weight.toStringAsFixed(1);
    final weightIndex = (weight * 10).toInt();
    
    final rinses = ['Rinse', 'Wash', 'Clean', 'Rinse thoroughly', 'Thoroughly rinse', 'Gently wash'];
    final soaks = ['Soak for 30 minutes', 'Soak 30 minutes', 'Soak for at least 30 minutes', 'Soak 30 minutes minimum', 'Soak for 30 mins', 'Soak minimum 30 minutes'];
    final waterRatios = ['1.75 cups water per cup rice', '1.75:1 water ratio', '1.75 cups of water for every 1 cup of rice', '1.75 cups per cup', 'ratio of 1.75:1'];
    final cookingMethods = ['Cook on low heat', 'Simmer on low', 'Cook gently on low heat', 'Simmer covered on low', 'Cook on low', 'Gently simmer on low'];
    final times = ['15-20 minutes', '15 to 20 minutes', 'about 15-20 minutes', '15-20 mins', 'around 15-20 minutes'];
    final fluffs = ['Fluff gently', 'Fluff gently with fork', 'Gently fluff', 'Fluff with fork', 'Carefully fluff', 'Fluff using fork'];
    final grains = ['Grains stay separate', 'Grains should be separate', 'Grains remain separate and fluffy', 'Separate fluffy grains', 'Long separate grains', 'Fluffy separate grains'];
    final extras = ['Perfect for biryani!', 'Ideal for pilaf!', 'Great for Indian dishes!', 'Aromatic and delicious!', ''];
    
    return List.generate(100, (index) {
      final seed = (weightIndex * 1000 + index) % 10000;
      final rinse = rinses[(seed) % rinses.length];
      final soak = soaks[(seed ~/ 7) % soaks.length];
      final water = waterRatios[(seed ~/ 13) % waterRatios.length];
      final method = cookingMethods[(seed ~/ 19) % cookingMethods.length];
      final time = times[(seed ~/ 23) % times.length];
      final fluff = fluffs[(seed ~/ 29) % fluffs.length];
      final grain = grains[(seed ~/ 31) % grains.length];
      final extra = extras[(seed ~/ 37) % extras.length];
      
      return 'For $weightStr kg basmati rice: $rinse until clear, then $soak before cooking. Use $water. $method for $time, then $fluff. $grain. $extra'.trim();
    });
  }

  // Generate 100 UNIQUE tips for each specific weight for Brown Rice
  List<String> _getBrownRiceWeightTips(double weight) {
    final weightStr = weight.toStringAsFixed(1);
    final weightIndex = (weight * 10).toInt();
    
    final rinses = ['Rinse', 'Wash', 'Clean', 'Thoroughly rinse', 'Gently wash'];
    final soaks = ['Soak overnight', 'Soak for at least 4 hours', 'Soak overnight for best results', 'Soak 4+ hours', 'Soak for 4 hours minimum', 'Soak minimum 4 hours'];
    final waterRatios = ['2 cups water per cup rice', '2:1 water ratio', '2 cups of water for every 1 cup of rice', '2 cups per cup', 'ratio of 2:1'];
    final cookingMethods = ['Cook on low heat', 'Simmer on low', 'Cook gently on low heat', 'Simmer covered on low', 'Cook on low', 'Gently simmer on low'];
    final times = ['45-50 minutes', '45 to 50 minutes', 'about 45-50 minutes', '45-50 mins', 'around 45-50 minutes'];
    final rests = ['Rest 10 minutes', 'Let rest 10 minutes', 'Rest covered 10 minutes', 'Let stand 10 minutes', 'Rest for 10 minutes covered', 'Let it rest 10 minutes'];
    final benefits = ['Rich in fiber', 'High in fiber and nutrients', 'Nutritious whole grain', 'High fiber content', 'Fiber-rich', 'Nutritious whole grain rice'];
    final extras = ['Whole grain goodness!', 'Nutritious and filling!', 'Rich in vitamins!', 'Healthy choice!', ''];
    
    return List.generate(100, (index) {
      final seed = (weightIndex * 1000 + index) % 10000;
      final rinse = rinses[(seed) % rinses.length];
      final soak = soaks[(seed ~/ 7) % soaks.length];
      final water = waterRatios[(seed ~/ 13) % waterRatios.length];
      final method = cookingMethods[(seed ~/ 19) % cookingMethods.length];
      final time = times[(seed ~/ 23) % times.length];
      final rest = rests[(seed ~/ 29) % rests.length];
      final benefit = benefits[(seed ~/ 31) % benefits.length];
      final extra = extras[(seed ~/ 37) % extras.length];
      
      return 'For $weightStr kg brown rice: $rinse, then $soak for faster cooking. Use $water. $method for $time, then $rest. $benefit. $extra'.trim();
    });
  }

  // Generate 100 UNIQUE tips for each specific weight for Sinandomeng
  List<String> _getSinandomengWeightTips(double weight) {
    final weightStr = weight.toStringAsFixed(1);
    final weightIndex = (weight * 10).toInt();
    
    final rinses = ['Rinse', 'Wash', 'Clean', 'Rinse thoroughly', 'Wash well', 'Thoroughly rinse', 'Carefully wash', 'Gently rinse'];
    final rinseCounts = ['', '2-3 times', 'until water runs clear', 'until mostly clear', 'thoroughly', '2 times', '3 times', 'until clear'];
    final waterRatios = ['1.5 cups water per cup rice', '1.5:1 water ratio', '1.5 cups of water for every 1 cup of rice', '1.5 cups per cup', 'ratio of 1.5:1'];
    final cookingMethods = ['Cook on medium heat', 'Simmer covered', 'Bring to boil then reduce heat', 'Cook on medium', 'Simmer on medium heat', 'Cook gently on medium', 'Simmer on medium'];
    final times = ['15-18 minutes', '15 to 18 minutes', 'about 15-18 minutes', '15-18 mins', 'around 15-18 minutes'];
    final rests = ['Rest covered 5 minutes', 'Let stand covered 5 minutes', 'Let rest 5 minutes', 'Rest 5 minutes covered', 'Let it rest 5 minutes covered', 'Rest covered for 5 minutes'];
    final fluffs = ['fluff with fork', 'fluff gently', 'fluff with a fork', 'gently fluff', 'fluff using fork', 'carefully fluff'];
    final extras = ['Perfect for Filipino dishes!', 'Soft and slightly sticky!', 'Ideal for daily meals!', 'Great with adobo!', 'Perfect texture!', 'Delicious!', ''];
    
    return List.generate(100, (index) {
      final seed = (weightIndex * 1000 + index) % 10000;
      final rinse = rinses[(seed) % rinses.length];
      final rinseCount = rinseCounts[(seed ~/ 7) % rinseCounts.length];
      final water = waterRatios[(seed ~/ 13) % waterRatios.length];
      final method = cookingMethods[(seed ~/ 19) % cookingMethods.length];
      final time = times[(seed ~/ 23) % times.length];
      final rest = rests[(seed ~/ 29) % rests.length];
      final fluff = fluffs[(seed ~/ 31) % fluffs.length];
      final extra = extras[(seed ~/ 37) % extras.length];
      
      return 'For $weightStr kg Sinandomeng rice: $rinse $rinseCount to remove excess starch. Use $water. $method for $time, then $rest before $fluff. $extra'.trim();
    });
  }

  // Generate 100 UNIQUE tips for each specific weight for Glutinous/Sticky Rice
  List<String> _getGlutinousWeightTips(double weight) {
    final weightStr = weight.toStringAsFixed(1);
    final weightIndex = (weight * 10).toInt();
    
    final rinses = ['Rinse', 'Wash', 'Clean', 'Thoroughly rinse', 'Gently wash'];
    final soaks = ['Soak for at least 4 hours', 'Soak overnight', 'Soak 4+ hours', 'Soak for 4 hours minimum', 'Soak minimum 4 hours', 'Soak for 4 hours'];
    final waterRatios = ['1 cup water per cup rice', '1:1 water ratio', '1 cup of water for every 1 cup of rice', '1 cup per cup', 'equal water ratio'];
    final steams = ['Steam for', 'Steam', 'Steam for about', 'Steam approximately', 'Steam for around'];
    final times = ['20-25 minutes', '20 to 25 minutes', 'about 20-25 minutes', '20-25 mins', 'around 20-25 minutes'];
    final untils = ['until sticky and translucent', 'until translucent', 'until sticky', 'until translucent and sticky', 'until fully sticky', 'until sticky and clear'];
    final extras = ['Perfect for desserts like biko and suman!', 'Great for Filipino desserts!', 'Ideal for sweets!', 'Perfect for biko!', 'Great for kakanin!', ''];
    
    return List.generate(100, (index) {
      final seed = (weightIndex * 1000 + index) % 10000;
      final rinse = rinses[(seed) % rinses.length];
      final soak = soaks[(seed ~/ 7) % soaks.length];
      final water = waterRatios[(seed ~/ 13) % waterRatios.length];
      final steam = steams[(seed ~/ 19) % steams.length];
      final time = times[(seed ~/ 23) % times.length];
      final until = untils[(seed ~/ 29) % untils.length];
      final extra = extras[(seed ~/ 37) % extras.length];
      
      return 'For $weightStr kg sticky rice: $rinse, then $soak for best results. Use $water. $steam $time $until. $extra'.trim();
    });
  }

  // Generate 100 UNIQUE tips for each specific weight for Red Rice
  List<String> _getRedRiceWeightTips(double weight) {
    final weightStr = weight.toStringAsFixed(1);
    final weightIndex = (weight * 10).toInt();
    
    final rinses = ['Rinse', 'Wash', 'Clean', 'Thoroughly rinse', 'Gently wash'];
    final soaks = ['Soak for 2 hours', 'Soak 2 hours', 'Soak for at least 2 hours', 'Soak 2 hours minimum', 'Soak minimum 2 hours', 'Soak for 2 hrs'];
    final waterRatios = ['2 cups water per cup rice', '2:1 water ratio', '2 cups of water for every 1 cup of rice', '2 cups per cup', 'ratio of 2:1'];
    final cookingMethods = ['Cook on low heat', 'Simmer on low', 'Cook gently on low heat', 'Simmer covered on low', 'Cook on low', 'Gently simmer on low'];
    final times = ['40-45 minutes', '40 to 45 minutes', 'about 40-45 minutes', '40-45 mins', 'around 40-45 minutes'];
    final colors = ['Natural red color from anthocyanins', 'Red color comes from anthocyanins', 'Beautiful red color', 'Rich red hue from anthocyanins', 'Vibrant red color', 'Deep red color'];
    final extras = ['Rich in antioxidants!', 'Nutritious and colorful!', 'Antioxidant rich!', 'Healthy and beautiful!', ''];
    
    return List.generate(100, (index) {
      final seed = (weightIndex * 1000 + index) % 10000;
      final rinse = rinses[(seed) % rinses.length];
      final soak = soaks[(seed ~/ 7) % soaks.length];
      final water = waterRatios[(seed ~/ 13) % waterRatios.length];
      final method = cookingMethods[(seed ~/ 19) % cookingMethods.length];
      final time = times[(seed ~/ 23) % times.length];
      final color = colors[(seed ~/ 29) % colors.length];
      final extra = extras[(seed ~/ 37) % extras.length];
      
      return 'For $weightStr kg red rice: $rinse, then $soak to reduce cooking time. Use $water. $method for $time. $color. $extra'.trim();
    });
  }

  // Generate 100 UNIQUE tips for each specific weight for Black Rice
  List<String> _getBlackRiceWeightTips(double weight) {
    final weightStr = weight.toStringAsFixed(1);
    final weightIndex = (weight * 10).toInt();
    
    final rinses = ['Rinse', 'Wash', 'Clean', 'Thoroughly rinse', 'Gently wash'];
    final soaks = ['Soak for at least 1 hour', 'Soak 1 hour', 'Soak for 1 hour minimum', 'Soak 1+ hours', 'Soak minimum 1 hour', 'Soak for 1 hr'];
    final waterRatios = ['2 cups water per cup rice', '2:1 water ratio', '2 cups of water for every 1 cup of rice', '2 cups per cup', 'ratio of 2:1'];
    final cookingMethods = ['Cook on low heat', 'Simmer on low', 'Cook gently on low heat', 'Simmer covered on low', 'Cook on low', 'Gently simmer on low'];
    final times = ['30-35 minutes', '30 to 35 minutes', 'about 30-35 minutes', '30-35 mins', 'around 30-35 minutes'];
    final benefits = ['Rich in antioxidants', 'High in antioxidants', 'Premium with antioxidants', 'Antioxidant rich', 'Full of antioxidants', 'Antioxidant-packed'];
    final flavors = ['nutty flavor', 'nutty taste', 'nutty and nutritious', 'premium nutty flavor', 'rich nutty flavor', 'delicious nutty taste'];
    final extras = ['Premium quality!', 'Nutritious and delicious!', 'High antioxidant content!', 'Superfood rice!', ''];
    
    return List.generate(100, (index) {
      final seed = (weightIndex * 1000 + index) % 10000;
      final rinse = rinses[(seed) % rinses.length];
      final soak = soaks[(seed ~/ 7) % soaks.length];
      final water = waterRatios[(seed ~/ 13) % waterRatios.length];
      final method = cookingMethods[(seed ~/ 19) % cookingMethods.length];
      final time = times[(seed ~/ 23) % times.length];
      final benefit = benefits[(seed ~/ 29) % benefits.length];
      final flavor = flavors[(seed ~/ 31) % flavors.length];
      final extra = extras[(seed ~/ 37) % extras.length];
      
      return 'For $weightStr kg black rice: $rinse, then $soak before cooking. Use $water. $method for $time. $benefit with $flavor. $extra'.trim();
    });
  }

  // Generate 100 UNIQUE tips for each specific weight for Default/Generic Rice
  List<String> _getDefaultWeightTips(double weight) {
    final weightStr = weight.toStringAsFixed(1);
    final weightIndex = (weight * 10).toInt();
    
    final rinses = ['Rinse', 'Wash', 'Clean', 'Rinse thoroughly', 'Thoroughly rinse', 'Gently wash'];
    final rinseCounts = ['until water runs clear', '2-3 times until mostly clear', 'until clear', 'thoroughly', '2 times', '3 times', 'until mostly clear'];
    final waterRatios = ['1.5 cups water per cup rice', '1.5:1 water ratio', '1.5 cups of water for every 1 cup of rice', '1.5 cups per cup', 'ratio of 1.5:1'];
    final cookingMethods = ['Cook on medium heat', 'Simmer covered', 'Bring to boil then reduce heat', 'Cook on medium', 'Simmer on medium', 'Cook gently on medium'];
    final times = ['15-20 minutes', '15 to 20 minutes', 'about 15-20 minutes', '15-20 mins', 'around 15-20 minutes'];
    final untils = ['until tender', 'until cooked', 'until done', 'until fully cooked', 'until soft'];
    final rests = ['Rest 5 minutes', 'Let rest 5 minutes', 'Rest covered 5 minutes', 'Let stand 5 minutes', 'Let it rest 5 minutes', 'Rest for 5 minutes covered'];
    final extras = ['Perfect texture!', 'Serve hot!', 'Delicious!', 'Perfect for any meal!', ''];
    
    return List.generate(100, (index) {
      final seed = (weightIndex * 1000 + index) % 10000;
      final rinse = rinses[(seed) % rinses.length];
      final rinseCount = rinseCounts[(seed ~/ 7) % rinseCounts.length];
      final water = waterRatios[(seed ~/ 13) % waterRatios.length];
      final method = cookingMethods[(seed ~/ 19) % cookingMethods.length];
      final time = times[(seed ~/ 23) % times.length];
      final until = untils[(seed ~/ 29) % untils.length];
      final rest = rests[(seed ~/ 31) % rests.length];
      final extra = extras[(seed ~/ 37) % extras.length];
      
      return 'For $weightStr kg rice: $rinse $rinseCount. Use $water. $method for $time $until, then $rest before serving. $extra'.trim();
    });
  }

  Future<void> _printReceipt(BuildContext context) async {
    // Show share dialog for printing
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Print Receipt'),
        content: const Text('Receipt printing will be available when connected to a printer. For now, you can take a screenshot.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment() async {
    // Validate credentials for non-cash payment methods
    if (_selectedPaymentMethod == 'bank') {
      if (_bankNameController.text.trim().isEmpty ||
          _accountNumberController.text.trim().isEmpty ||
          _passwordController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter all bank account details'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    } else if (_selectedPaymentMethod == 'gcash' || 
               _selectedPaymentMethod == 'paymaya') {
      if (_accountNumberController.text.trim().isEmpty ||
          _passwordController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter ${_selectedPaymentMethod == 'gcash' ? 'GCash' : 'Maya'} account details'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    // Step 1: Show Processing Payment
    setState(() {
      _isProcessing = true;
      _currentStatus = 'idle';
      _paymentComplete = false;
      _dispensingComplete = false;
      _sealingComplete = false;
    });

    // ⚠️ FAKE PAYMENT - NO REAL MONEY INVOLVED ⚠️
    // This is a MOCK/SIMULATED payment system for testing only
    // No actual payment gateway is connected
    // No real money will be charged or processed
    
    // Generate FAKE transaction ID (for demo purposes only)
    final transactionId = 'DEMO_TXN${DateTime.now().millisecondsSinceEpoch}';

    // Update payment status in Firebase (for tracking only, not real payment)
    // Works offline - will queue if offline
    await FirebaseService.updatePaymentStatus(
      status: 'processing',
      transactionId: transactionId,
      amount: widget.totalCost,
    );

    // Simulate payment processing delay (2 seconds) - FAKE DELAY
    // In real system, this would connect to payment gateway
    // Here it's just a timer - NO ACTUAL PAYMENT PROCESSING
    await Future.delayed(const Duration(seconds: 2));

    // Show payment complete checkmark
    setState(() {
      _paymentComplete = true;
    });
    // Text to Speech: Payment completed
    _speak("Payment successful");
    await Future.delayed(const Duration(milliseconds: 500));

    // Update payment status to completed (FAKE - no real payment happened)
    // Works offline - will queue if offline
    await FirebaseService.updatePaymentStatus(
      status: 'completed',
      transactionId: transactionId,
      amount: widget.totalCost,
    );

    // Save transaction to Realtime Database for analytics
    // This will be fetched by the analytics report screen
    try {
      await FirebaseService.saveTransaction(
        transactionId: transactionId,
        riceName: widget.riceName,
        weight: widget.weight,
        price: widget.price,
        totalCost: widget.totalCost,
        paymentMethod: _selectedPaymentMethod,
      );
      print('✅ Transaction recorded in Realtime Database for analytics');
    } catch (e) {
      print('⚠️ Warning: Failed to save transaction to database: $e');
      // Continue with the flow even if saving fails
    }

    // Clear completion statuses before starting
    // Works offline - will queue if offline, but don't block the flow
    try {
      await FirebaseService.clearCompletionStatuses();
    } catch (e) {
      print('⚠️ Warning: Failed to clear completion statuses: $e');
      // Continue with the flow even if clearing fails
    }

    // Send dispense command to Firebase (this is the only real action)
    // Works offline - will queue if offline, but don't block the flow
    try {
      await FirebaseService.sendDispenseCommand(
        weight: widget.weight,
        riceName: widget.riceName,
        totalCost: widget.totalCost,
      );
    } catch (e) {
      print('⚠️ Warning: Failed to send dispense command: $e');
      // Continue with the flow even if sending fails (will queue for later)
    }

    // Hide payment processing view first
    setState(() {
      _isHiding = true;
    });
    await Future.delayed(const Duration(milliseconds: 400));

    // Step 2: Show Dispensing (with animation)
    setState(() {
      _isProcessing = false;
      _currentStatus = 'dispensing';
      _paymentComplete = false; // Reset for next time
      _isHiding = false;
    });
    // Start continuous smooth pulse animation
    _dispensingAnimationController.repeat(reverse: true);
    
    // Wait for dispensing_completed status from Firebase
    // Auto-proceed after 5 seconds if offline or no database update detected
    bool dispensingCompleted = false;
    final completionCompleter = Completer<void>();
    DateTime? lastUpdateTime = DateTime.now();
    Timer? timeoutTimer;
    StreamSubscription? completionSubscription;
    
    // If offline, auto-proceed after 5 seconds without waiting for Firebase
    if (_isOffline) {
      print('📴 Offline mode: Auto-proceeding dispensing after 5 seconds');
      timeoutTimer = Timer(const Duration(seconds: 5), () {
        if (!completionCompleter.isCompleted) {
          dispensingCompleted = true;
          completionCompleter.complete();
        }
      });
    } else {
      // Online mode: Listen to Firebase for completion status
      completionSubscription = FirebaseService.getCompletionStatusStream().listen((completion) {
        // Update last update time whenever we receive any data from database
        lastUpdateTime = DateTime.now();
        
        // Only proceed if we actually receive "completed" status from Firebase
        if (!dispensingCompleted && completion['dispensing']?.toString() == 'completed') {
          dispensingCompleted = true;
          print('✅ Dispensing completed flag received from Firebase');
          timeoutTimer?.cancel();
          if (!completionCompleter.isCompleted) {
            completionCompleter.complete();
          }
        } else {
          // Log what we're receiving for debugging
          print('Waiting for dispensing completion... Current status: ${completion['dispensing']}');
        }
      });
      
      // Monitor for 5-second timeout - check every 500ms
      timeoutTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
        if (lastUpdateTime != null) {
          final timeSinceLastUpdate = DateTime.now().difference(lastUpdateTime!);
          if (timeSinceLastUpdate.inSeconds >= 5) {
            print('⏱️ No database update for 5 seconds - auto-proceeding to sealing');
            timer.cancel();
            if (!completionCompleter.isCompleted) {
              dispensingCompleted = true; // Auto-complete
              completionCompleter.complete();
            }
          }
        }
      });
    }
    
    // Wait for completion (either from Firebase or timeout)
    try {
      await completionCompleter.future;
    } catch (e) {
      print('Error waiting for dispensing completion: $e');
    }
    
    timeoutTimer?.cancel();
    if (completionSubscription != null) {
      await completionSubscription.cancel();
    }
    
    // Show dispensing complete checkmark only after confirmation
    setState(() {
      _dispensingComplete = true;
    });
    _dispensingAnimationController.stop();
    // Text to Speech: Dispensing completed
    _speak("Dispensing completed");
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Hide dispensing view first
    setState(() {
      _isHiding = true;
    });
    await Future.delayed(const Duration(milliseconds: 400));
    
    // Step 3: Show Sealing (with animation)
    setState(() {
      _currentStatus = 'sealing';
      _dispensingComplete = false; // Reset for display
      _isHiding = false;
    });
    // Start continuous smooth pulse animation
    _sealingAnimationController.repeat(reverse: true);
    
    // Wait for sealing_completed status from Firebase
    // Auto-proceed after 5 seconds if offline or no database update detected
    bool sealingCompleted = false;
    final sealingCompleter = Completer<void>();
    DateTime? lastSealingUpdateTime = DateTime.now();
    Timer? sealingTimeoutTimer;
    StreamSubscription? sealingSubscription;
    
    // If offline, auto-proceed after 5 seconds without waiting for Firebase
    if (_isOffline) {
      print('📴 Offline mode: Auto-proceeding sealing after 5 seconds');
      sealingTimeoutTimer = Timer(const Duration(seconds: 5), () {
        if (!sealingCompleter.isCompleted) {
          sealingCompleted = true;
          sealingCompleter.complete();
        }
      });
    } else {
      // Online mode: Listen to Firebase for completion status
      sealingSubscription = FirebaseService.getCompletionStatusStream().listen((completion) {
        // Update last update time whenever we receive any data from database
        lastSealingUpdateTime = DateTime.now();
        
        // Only proceed if we actually receive "completed" status from Firebase
        if (!sealingCompleted && completion['sealing']?.toString() == 'completed') {
          sealingCompleted = true;
          print('✅ Sealing completed flag received from Firebase');
          sealingTimeoutTimer?.cancel();
          if (!sealingCompleter.isCompleted) {
            sealingCompleter.complete();
          }
        } else {
          // Log what we're receiving for debugging
          print('Waiting for sealing completion... Current status: ${completion['sealing']}');
        }
      });
      
      // Monitor for 5-second timeout - check every 500ms
      sealingTimeoutTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
        if (lastSealingUpdateTime != null) {
          final timeSinceLastUpdate = DateTime.now().difference(lastSealingUpdateTime!);
          if (timeSinceLastUpdate.inSeconds >= 5) {
            print('⏱️ No database update for 5 seconds - auto-proceeding to receipt');
            timer.cancel();
            if (!sealingCompleter.isCompleted) {
              sealingCompleted = true; // Auto-complete
              sealingCompleter.complete();
            }
          }
        }
      });
    }
    
    // Wait for completion (either from Firebase or timeout)
    try {
      await sealingCompleter.future;
    } catch (e) {
      print('Error waiting for sealing completion: $e');
    }
    
    sealingTimeoutTimer?.cancel();
    if (sealingSubscription != null) {
      await sealingSubscription.cancel();
    }
    
    // Show sealing complete checkmark only after confirmation
    setState(() {
      _sealingComplete = true;
    });
    _sealingAnimationController.stop();
    // Text to Speech: Sealing completed
    _speak("Sealing completed");
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Hide sealing view first
    setState(() {
      _isHiding = true;
    });
    await Future.delayed(const Duration(milliseconds: 400));
    
    // Step 4: Show Receipt
    setState(() {
      _currentStatus = 'complete';
      _isSuccess = true;
      _sealingComplete = false; // Reset for next time
      _isHiding = false;
    });
  }

}

// Custom Formatter for Phone Number with "09" prefix
class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;
    
    // If empty, return empty
    if (newText.isEmpty) {
      return newValue;
    }
    
    // Ensure it starts with "09"
    if (!newText.startsWith('09')) {
      // If user is trying to delete "09", prevent it
      if (oldValue.text.startsWith('09') && newText.length < oldValue.text.length) {
        // If trying to delete the "09" prefix, keep it
        if (newText.length < 2) {
          return TextEditingValue(
            text: '09',
            selection: TextSelection.collapsed(offset: 2),
          );
        }
      }
      
      // If doesn't start with "09", add it
      if (!newText.startsWith('0')) {
        newText = '09$newText';
      } else if (newText.startsWith('0') && !newText.startsWith('09')) {
        newText = '09${newText.substring(1)}';
      }
    }
    
    // Limit to 11 characters
    if (newText.length > 11) {
      newText = newText.substring(0, 11);
    }
    
    // Calculate cursor position
    int cursorPosition = newValue.selection.baseOffset;
    if (newText.length > oldValue.text.length) {
      // Text was added
      cursorPosition = newText.length;
    } else if (newText.length < oldValue.text.length) {
      // Text was deleted
      cursorPosition = newValue.selection.baseOffset;
    }
    
    // Ensure cursor doesn't go before "09"
    if (cursorPosition < 2) {
      cursorPosition = 2;
    }
    
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}

// Custom Painter for Dashed Line
class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 1.0;

    const dashWidth = 5.0;
    const dashSpace = 3.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

