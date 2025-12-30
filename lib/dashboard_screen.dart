import 'package:flutter/material.dart';
import 'firebase_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart' as intl;
import 'management_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  String _selectedPeriod = 'All Time'; // 'Today', 'Week', 'Month', 'All Time'
  List<Map<String, dynamic>> _allTransactions = [];
  AnimationController? _pieChartAnimationController;
  AnimationController? _barChartAnimationController;
  Animation<double>? _pieChartAnimation;
  Animation<double>? _barChartAnimation;
  bool _animationsStarted = false;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
    
    // Initialize pie chart animation
    _pieChartAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _pieChartAnimation = CurvedAnimation(
      parent: _pieChartAnimationController!,
      curve: Curves.easeOutCubic,
    );
    
    // Initialize bar chart animation
    _barChartAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _barChartAnimation = CurvedAnimation(
      parent: _barChartAnimationController!,
      curve: Curves.easeOutCubic,
    );
  }

  void _startAnimations() {
    if (!_animationsStarted && _pieChartAnimationController != null && _barChartAnimationController != null) {
      _animationsStarted = true;
      // Reset and start animations
      _pieChartAnimationController!.reset();
      _barChartAnimationController!.reset();
      _pieChartAnimationController!.forward();
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          _barChartAnimationController?.forward();
        }
      });
    }
  }

  void _restartAnimations() {
    _animationsStarted = false;
    _startAnimations();
  }

  @override
  void dispose() {
    _pieChartAnimationController?.dispose();
    _barChartAnimationController?.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    final transactions = await FirebaseService.getTransactions();
    setState(() {
      _allTransactions = transactions;
    });
  }

  List<Map<String, dynamic>> _filterTransactions(List<Map<String, dynamic>> transactions) {
    final now = DateTime.now();
    List<Map<String, dynamic>> filtered = [];

    switch (_selectedPeriod) {
      case 'Today':
        final today = DateTime(now.year, now.month, now.day);
        filtered = transactions.where((txn) {
          final txnDate = DateTime.fromMillisecondsSinceEpoch(txn['timestamp'] as int);
          return txnDate.isAfter(today);
        }).toList();
        break;
      case 'Week':
        final weekAgo = now.subtract(const Duration(days: 7));
        filtered = transactions.where((txn) {
          final txnDate = DateTime.fromMillisecondsSinceEpoch(txn['timestamp'] as int);
          return txnDate.isAfter(weekAgo);
        }).toList();
        break;
      case 'Month':
        final monthAgo = DateTime(now.year, now.month - 1, now.day);
        filtered = transactions.where((txn) {
          final txnDate = DateTime.fromMillisecondsSinceEpoch(txn['timestamp'] as int);
          return txnDate.isAfter(monthAgo);
        }).toList();
        break;
      default: // All Time
        filtered = List.from(transactions);
    }

    return filtered;
  }

  Map<String, dynamic> _calculateStats(List<Map<String, dynamic>> transactions) {
    if (transactions.isEmpty) {
      return {
        'totalRevenue': 0.0,
        'totalTransactions': 0,
        'averageTransaction': 0.0,
        'totalWeight': 0.0,
      };
    }

    double totalRevenue = 0.0;
    double totalWeight = 0.0;
    for (var txn in transactions) {
      totalRevenue += (txn['totalCost'] as double);
      totalWeight += (txn['weight'] as double);
    }

    return {
      'totalRevenue': totalRevenue,
      'totalTransactions': transactions.length,
      'averageTransaction': totalRevenue / transactions.length,
      'totalWeight': totalWeight,
    };
  }

  Map<String, double> _getSalesByRiceType(List<Map<String, dynamic>> transactions) {
    Map<String, double> sales = {};
    for (var txn in transactions) {
      final riceName = txn['riceName'] as String;
      final cost = txn['totalCost'] as double;
      sales[riceName] = (sales[riceName] ?? 0.0) + cost;
    }
    return sales;
  }

  Map<String, double> _getSalesByPaymentMethod(List<Map<String, dynamic>> transactions) {
    Map<String, double> sales = {};
    for (var txn in transactions) {
      final method = txn['paymentMethod'] as String;
      final cost = txn['totalCost'] as double;
      sales[method] = (sales[method] ?? 0.0) + cost;
    }
    return sales;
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
    final isVerySmallScreen = _isVerySmallScreen(context);
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Dashboard Title Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: _getResponsivePadding(context, 16, 20, 24),
                horizontal: _getResponsivePadding(context, 12, 16, 20),
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF424242), // Dark grey background
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DASHBOARD',
                          style: TextStyle(
                            fontSize: _getResponsiveFontSize(context, 24, 28, 32),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                        SizedBox(height: isVerySmallScreen ? 2 : 4),
                        Text(
                          'Analytics Report',
                          style: TextStyle(
                            fontSize: _getResponsiveFontSize(context, 12, 14, 16),
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.inventory_2, color: Colors.white, size: 28),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ManagementScreen(),
                        ),
                      );
                    },
                    tooltip: 'Inventory',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.green.withOpacity(0.2),
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirebaseService.getTransactionsStream(),
                builder: (context, snapshot) {
          final transactions = snapshot.hasData ? snapshot.data! : _allTransactions;
          final filteredTransactions = _filterTransactions(transactions);
          final stats = _calculateStats(filteredTransactions);
          final salesByRice = _getSalesByRiceType(filteredTransactions);
          final salesByPayment = _getSalesByPaymentMethod(filteredTransactions);
          
          // Start animations when data is available
          if ((salesByRice.isNotEmpty || salesByPayment.isNotEmpty) && mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _startAnimations();
            });
                  }
                  
          return RefreshIndicator(
            onRefresh: _loadTransactions,
            child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                  // Period Selector
                    Container(
                    padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['Today', 'Week', 'Month', 'All Time'].map((period) {
                        final isSelected = _selectedPeriod == period;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedPeriod = period;
                            });
                            // Restart animations when period changes
                            _restartAnimations();
                          },
                                  child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                              color: isSelected ? Colors.green : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                                      child: Text(
                              period,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.grey[700],
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 14,
                                        ),
                                      ),
                                    ),
                        );
                      }).toList(),
                            ),
                          ),
                          const SizedBox(height: 16),
                  
                  // Summary Cards
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _buildStatCard(
                        'Total Revenue',
                        '₱${stats['totalRevenue']!.toStringAsFixed(2)}',
                        Icons.attach_money,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Transactions',
                        stats['totalTransactions'].toString(),
                        Icons.receipt_long,
                        Colors.blue,
                            ),
                      _buildStatCard(
                        'Avg Transaction',
                        '₱${stats['averageTransaction']!.toStringAsFixed(2)}',
                        Icons.trending_up,
                        Colors.orange,
                      ),
                      _buildStatCard(
                        'Total Weight',
                        '${stats['totalWeight']!.toStringAsFixed(2)} kg',
                        Icons.scale,
                        Colors.purple,
                          ),
                        ],
                    ),
                    const SizedBox(height: 16),
                  
                  // Sales by Rice Type Chart
                  if (salesByRice.isNotEmpty) ...[
                    _buildSectionTitle('Sales by Rice Type'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1.0,
                            child: _pieChartAnimation != null
                                ? AnimatedBuilder(
                                    animation: _pieChartAnimation!,
                                    builder: (context, child) {
                                      return PieChart(
                                        PieChartData(
                                          sections: _buildPieChartSections(salesByRice, _pieChartAnimation!.value),
                                          sectionsSpace: 2,
                                          centerSpaceRadius: 50,
                                        ),
                                      );
                            },
                                  )
                                : PieChart(
                                    PieChartData(
                                      sections: _buildPieChartSections(salesByRice, 0.0),
                                      sectionsSpace: 2,
                                      centerSpaceRadius: 50,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 16),
                          _buildLegend(salesByRice),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Sales by Payment Method Chart
                  if (salesByPayment.isNotEmpty) ...[
                    _buildSectionTitle('Sales by Payment Method'),
                    const SizedBox(height: 12),
                    Container(
                      height: 250,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: _barChartAnimation != null
                          ? AnimatedBuilder(
                              animation: _barChartAnimation!,
                              builder: (context, child) {
                                return BarChart(
                                  BarChartData(
                                    alignment: BarChartAlignment.spaceAround,
                                    maxY: salesByPayment.values.reduce((a, b) => a > b ? a : b) * 1.2,
                                    barTouchData: BarTouchData(enabled: false),
                                    titlesData: FlTitlesData(
                                      show: true,
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, meta) {
                                            final methods = salesByPayment.keys.toList();
                                            if (value.toInt() >= 0 && value.toInt() < methods.length) {
                                              return Padding(
                                                padding: const EdgeInsets.only(top: 8),
                                                child: Text(
                                                  _formatPaymentMethod(methods[value.toInt()]),
                                                  style: const TextStyle(fontSize: 10),
                                                  textAlign: TextAlign.center,
                                ),
                                              );
                                            }
                                            return const Text('');
                                          },
                                          reservedSize: 40,
                                        ),
                                      ),
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, meta) {
                                            return Text(
                                              '₱${value.toInt()}',
                                              style: const TextStyle(fontSize: 10),
                                            );
                                },
                                          reservedSize: 50,
                                        ),
                          ),
                                      topTitles: const AxisTitles(
                                        sideTitles: SideTitles(showTitles: false),
                                      ),
                                      rightTitles: const AxisTitles(
                                        sideTitles: SideTitles(showTitles: false),
                                      ),
                                    ),
                                    gridData: FlGridData(show: false),
                                    borderData: FlBorderData(show: false),
                                    barGroups: salesByPayment.entries.toList().asMap().entries.map((entry) {
                                      final index = entry.key;
                                      final method = entry.value.key;
                                      final value = entry.value.value;
                                      // Animate the bar height
                                      final animatedValue = value * _barChartAnimation!.value;
                                      return BarChartGroupData(
                                        x: index,
                                        barRods: [
                                          BarChartRodData(
                                            toY: animatedValue,
                                            color: _getPaymentMethodColor(method),
                                            width: 40,
                                            borderRadius: const BorderRadius.vertical(
                                              top: Radius.circular(4),
                                            ),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                      ),
                                );
                              },
                                    )
                          : BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: salesByPayment.values.reduce((a, b) => a > b ? a : b) * 1.2,
                                barTouchData: BarTouchData(enabled: false),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        final methods = salesByPayment.keys.toList();
                                        if (value.toInt() >= 0 && value.toInt() < methods.length) {
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 8),
                      child: Text(
                                              _formatPaymentMethod(methods[value.toInt()]),
                                              style: const TextStyle(fontSize: 10),
                                              textAlign: TextAlign.center,
                        ),
                                          );
                                        }
                                        return const Text('');
                                      },
                                      reservedSize: 40,
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          '₱${value.toInt()}',
                                          style: const TextStyle(fontSize: 10),
                                        );
                                      },
                                      reservedSize: 50,
                                    ),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                gridData: FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                barGroups: salesByPayment.entries.toList().asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final method = entry.value.key;
                                  final value = entry.value.value;
                                  return BarChartGroupData(
                                    x: index,
                                    barRods: [
                                      BarChartRodData(
                                        toY: value,
                                        color: _getPaymentMethodColor(method),
                                        width: 40,
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(4),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
            ),
          ),
        ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Recent Transactions
                  _buildSectionTitle('Recent Transactions'),
                  const SizedBox(height: 12),
                  if (filteredTransactions.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
          ),
                        ],
        ),
                      child: const Center(
          child: Text(
                          'No transactions found',
                        style: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
            ),
          ),
        ),
                    )
                  else
                    ...filteredTransactions.take(10).map((txn) => _buildTransactionCard(txn)),
                ],
              ),
                  ),
                );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
              style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(Map<String, double> sales, double animationValue) {
    final colors = [
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    
    double total = sales.values.reduce((a, b) => a + b);
    int colorIndex = 0;
    
    return sales.entries.map((entry) {
      final percentage = (entry.value / total * 100);
      // Animate the value from 0 to actual value
      final animatedValue = entry.value * animationValue;
      final section = PieChartSectionData(
        value: animatedValue,
        title: animatedValue > 0.3 ? '${percentage.toStringAsFixed(1)}%' : '', // Show percentage only when animated enough
        color: colors[colorIndex % colors.length],
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
      colorIndex++;
      return section;
    }).toList();
  }

  Widget _buildLegend(Map<String, double> sales) {
    final colors = [
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: sales.entries.toList().asMap().entries.map((entry) {
        final index = entry.key;
        final riceName = entry.value.key;
        final amount = entry.value.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
        children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: colors[index % colors.length],
                shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
            Text(
              '$riceName (₱${amount.toStringAsFixed(2)})',
              style: const TextStyle(fontSize: 12),
          ),
        ],
        );
      }).toList(),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> txn) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(txn['timestamp'] as int);
    final formattedDate = intl.DateFormat('MMM dd, yyyy HH:mm').format(dateTime);
    
    return InkWell(
      onTap: () => _showReceiptDialog(context, txn),
      borderRadius: BorderRadius.circular(12),
        child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
                      ),
            child: const Icon(Icons.receipt, color: Colors.green, size: 24),
                    ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn['riceName'] as String,
                  style: const TextStyle(
                    fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                const SizedBox(height: 4),
                Text(
                  '${txn['weight']} kg • ${_formatPaymentMethod(txn['paymentMethod'] as String)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formattedDate,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                '₱${(txn['totalCost'] as double).toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                                fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
                Text(
                'ID: ${(txn['transactionId'] as String).substring(0, 8)}...',
                  style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[500],
                  ),
                ),
                  ],
          ),
        ],
      ),
      ),
    );
  }

  void _showReceiptDialog(BuildContext context, Map<String, dynamic> txn) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(txn['timestamp'] as int);
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
                          shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
                          ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
                        ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ARICE Receipt Title
                const Text(
                  'ARICE Receipt',
                          style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                const SizedBox(height: 16),
                // Dashed Line
                CustomPaint(
                  painter: DashedLinePainter(),
                  child: const SizedBox(height: 1, width: double.infinity),
                ),
                const SizedBox(height: 16),
                // Transaction Details
                _buildReceiptRow('Date', _formatDateTime(dateTime)),
                const SizedBox(height: 8),
                _buildReceiptRow('Transaction ID', '${(txn['transactionId'] as String).substring(0, 12)}...'),
                const SizedBox(height: 8),
                _buildReceiptRow('Item', txn['riceName'] as String),
                const SizedBox(height: 8),
                _buildReceiptRow('Weight', '${(txn['weight'] as double).toStringAsFixed(2)} kg', isBold: true),
                const SizedBox(height: 8),
                _buildReceiptRow('Price per kg', '₱${(txn['price'] as double).toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                _buildReceiptRow('Payment Method', _formatPaymentMethod(txn['paymentMethod'] as String)),
                const SizedBox(height: 8),
                _buildReceiptRow('Total Paid', '₱${(txn['totalCost'] as double).toStringAsFixed(2)}', isBold: true, isTotal: true),
                const SizedBox(height: 24),
                // Action Buttons
                SizedBox(
                  width: double.infinity,
                      child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                    child: const Text(
                      'Close',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                      ),
                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
            fontSize: 14,
            color: Colors.grey[700],
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: isTotal ? Colors.green : Colors.black87,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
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

  String _formatPaymentMethod(String method) {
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

  Color _getPaymentMethodColor(String method) {
    switch (method) {
      case 'cash':
        return Colors.green;
      case 'gcash':
        return Colors.blue;
      case 'paymaya':
        return Colors.orange;
      case 'bank':
        return Colors.purple;
      default:
        return Colors.grey;
    }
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
