import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aquameter_pro/theme/app_theme.dart';
import 'package:aquameter_pro/models/client_model.dart';
import 'package:aquameter_pro/screens/client_profile_screen.dart';
import 'package:aquameter_pro/widgets/glass_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  List<ClientModel> _filteredClients = [];

  bool _isOffline = false;
  late AnimationController _pulseController;

  // Track simulated offline outbox sync queue
  List<Map<String, String>> _offlineQueue = [];

  // Track recent activity logs
  final List<Map<String, dynamic>> _recentActivity = [
    {
      'client': 'Amina Omondi',
      'meter': 'MTR-9081-X',
      'amount': 'KES 1,250',
      'time': '10:14 AM',
      'phone': '+254 712 345 678',
    },
    {
      'client': 'John Doe',
      'meter': 'MTR-1022-A',
      'amount': 'KES 980',
      'time': '09:30 AM',
      'phone': '+254 722 000 111',
    },
    {
      'client': 'Ezra Kipkemboi',
      'meter': 'MTR-5543-Y',
      'amount': 'KES 3,400',
      'time': '08:45 AM',
      'phone': '+254 733 999 888',
    },
  ];

  @override
  void initState() {
    super.initState();
    _filteredClients = List.from(MockData.clients);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() {
      _filteredClients = MockData.clients.where((c) {
        return c.name.toLowerCase().contains(query.toLowerCase()) ||
            c.meterNumber.toLowerCase().contains(query.toLowerCase()) ||
            c.accountNumber.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatsRow(),
                  if (_isOffline && _offlineQueue.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildOfflineOutboxBanner(),
                  ],
                  const SizedBox(height: 24),
                  _buildProgressTracker(),
                  const SizedBox(height: 24),
                  _buildRouteMapCard(),
                  const SizedBox(height: 24),
                  _buildQuickActionGrid(),
                  const SizedBox(height: 32),
                  _buildRoutesSection(),
                  const SizedBox(height: 32),
                  _buildRecentClientsSection(),
                  const SizedBox(height: 32),
                  _buildActivityLogSection(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.water_drop_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AquaMeter Pro',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Water Billing System',
                        style: GoogleFonts.outfit(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isOffline = !_isOffline;
                    if (_isOffline) {
                      _offlineQueue = [
                        {'client': 'Sarah Wambui', 'meter': 'MTR-4412-K', 'amount': 'KES 1,850'},
                        {'client': 'David Ndwiga', 'meter': 'MTR-7089-P', 'amount': 'KES 920'},
                        {'client': 'Mercy Chebet', 'meter': 'MTR-1256-R', 'amount': 'KES 3,100'},
                      ];
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.orange,
                          content: Text(
                            'Simulated Offline Mode active. 3 readings queued.',
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ),
                      );
                    } else {
                      _offlineQueue.clear();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.success,
                          content: Text(
                            'Online Cloud connection restored!',
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ),
                      );
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _isOffline 
                        ? Colors.orange.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isOffline 
                          ? Colors.orange.withValues(alpha: 0.6)
                          : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isOffline ? Icons.cloud_off_rounded : Icons.check_circle, 
                        color: _isOffline ? Colors.orange : const Color(0xFF4CAF50), 
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _isOffline ? 'Offline' : 'Synced',
                        style: GoogleFonts.outfit(
                          color: Colors.white, 
                          fontSize: 11, 
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Text(
                'Hello, Mwangi',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              const Text('👋', style: TextStyle(fontSize: 24)),
            ],
          ),
          Text(
            '15 meters assigned for today',
            style: GoogleFonts.outfit(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          _buildSearchBar(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearch,
        decoration: InputDecoration(
          hintText: 'Search client or meter number...',
          hintStyle: GoogleFonts.outfit(color: AppColors.textDim, fontSize: 15),
          prefixIcon: const Icon(Icons.search, color: AppColors.textDim),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            '12',
            'Readings',
            Icons.water_drop_rounded,
            AppColors.primaryBlue,
            'Today',
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildStatCard(
            '5',
            'Routes',
            Icons.location_on_rounded,
            AppColors.orange,
            'Pending',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color, String badge) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              badge,
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineOutboxBanner() {
    return GlassCard(
      borderColor: Colors.orange.withValues(alpha: 0.4),
      shadows: [
        BoxShadow(
          color: Colors.orange.withValues(alpha: 0.05),
          blurRadius: 15,
          spreadRadius: 0,
          offset: const Offset(0, 4),
        ),
      ],
      onTap: () => _showSyncQueueDialog(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.sync_problem_rounded, color: Colors.orange, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offline Sync Queue',
                  style: GoogleFonts.outfit(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${_offlineQueue.length} readings pending cloud upload',
                  style: GoogleFonts.outfit(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Sync Now',
              style: GoogleFonts.outfit(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSyncQueueDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  const Icon(Icons.cloud_upload_rounded, color: AppColors.primaryBlue),
                  const SizedBox(width: 10),
                  Text(
                    'Offline Queue',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'These readings were collected offline and are waiting to sync with the server database.',
                      style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _offlineQueue.length,
                        itemBuilder: (context, index) {
                          final item = _offlineQueue[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.person_outline, size: 16, color: AppColors.textSecondary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['client'] ?? '',
                                        style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary),
                                      ),
                                      Text(
                                        'Meter: ${item['meter']} | Billed: ${item['amount']}',
                                        style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Close',
                    style: GoogleFonts.outfit(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _forceUploadQueue();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    'Force Upload',
                    style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _forceUploadQueue() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const CircularProgressIndicator(color: AppColors.primaryBlue),
            const SizedBox(height: 20),
            Text(
              'Uploading queued logs...',
              style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Syncing local SQLite buffer to server',
              style: GoogleFonts.outfit(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
      setState(() {
        _isOffline = false;
        _offlineQueue.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(
            'Sync Complete! Database and Cloud server in full agreement.',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
          ),
        ),
      );
    });
  }

  Widget _buildProgressTracker() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.military_tech_rounded, color: AppColors.success, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Daily Target Completion',
                style: GoogleFonts.outfit(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Text(
                '12/15 Completed',
                style: GoogleFonts.outfit(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Stack(
            children: [
              Container(
                height: 8,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: 0.8,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryBlue, AppColors.success],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.speed, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                '80% goal reached. Excellent pace!',
                style: GoogleFonts.outfit(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRouteMapCard() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.map_rounded, color: AppColors.primaryBlue, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Zone A — Live Reader Map',
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    'Visualizing daily GPS route map',
                    style: GoogleFonts.outfit(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.navigation_rounded, size: 10, color: AppColors.textPrimary),
                    const SizedBox(width: 4),
                    Text(
                      '3 Target Nodes',
                      style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Map Canvas container
          Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: RouteMapPainter(_pulseController.value),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text('2 Completed', style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.primaryBlue, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text('Active Target', style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.textDim, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text('1 Pending', style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Report Utilities',
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildQuickButton('Report Leak', Icons.opacity_rounded, Colors.redAccent, () => _showReportLeakSheet())),
            const SizedBox(width: 12),
            Expanded(child: _buildQuickButton('Register Meter', Icons.person_add_rounded, AppColors.primaryBlue, () => _showRegisterMeterModal())),
            const SizedBox(width: 12),
            Expanded(child: _buildQuickButton('Rate Check', Icons.calculate_rounded, Colors.purpleAccent, () => _showRateCalculatorSheet())),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showReportLeakSheet() {
    String selectedSeverity = 'Low';
    final TextEditingController leakNotes = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.report_problem_rounded, color: Colors.redAccent),
                      const SizedBox(width: 10),
                      Text(
                        'Report Pipe Leak',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Severity',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Low', 'Medium', 'Critical'].map((level) {
                      final isSelected = selectedSeverity == level;
                      final chipColor = level == 'Critical' 
                          ? Colors.redAccent 
                          : level == 'Medium' ? Colors.orange : Colors.green;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => setSheetState(() => selectedSeverity = level),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? chipColor : chipColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              level,
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: isSelected ? Colors.white : chipColor,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Notes / Location Details',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: leakNotes,
                    decoration: InputDecoration(
                      hintText: 'Describe exact spot of leakage (e.g. Near gate A)...',
                      hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textDim),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Mock camera
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black.withValues(alpha: 0.08), style: BorderStyle.solid),
                      borderRadius: BorderRadius.circular(16),
                      color: AppColors.background,
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.camera_enhance_rounded, color: AppColors.primaryBlue),
                        const SizedBox(height: 8),
                        Text(
                          'Upload Photo of Water Pipe Leak',
                          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.success,
                            content: Text(
                              'Leak Report Submitted! Reference No: LEAK-${DateTime.now().millisecond}',
                              style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                            ),
                          ),
                        );
                      },
                      child: Text(
                        'Submit Leak Report',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showRegisterMeterModal() {
    final TextEditingController nameC = TextEditingController();
    final TextEditingController accountC = TextEditingController();
    final TextEditingController meterC = TextEditingController();
    final TextEditingController readingC = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.person_add_alt_1_rounded, color: AppColors.primaryBlue),
                  const SizedBox(width: 10),
                  Text(
                    'Register New Meter',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildModalInput('Client Full Name', nameC, 'e.g. Beatrice Mwangi'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildModalInput('Account No.', accountC, 'e.g. ACC-4402')),
                  const SizedBox(width: 12),
                  Expanded(child: _buildModalInput('Meter No.', meterC, 'e.g. MTR-9901')),
                ],
              ),
              const SizedBox(height: 10),
              _buildModalInput('Initial Reading (units)', readingC, 'e.g. 150', keyboardType: TextInputType.number),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    if (nameC.text.isNotEmpty && meterC.text.isNotEmpty) {
                      final newClient = ClientModel(
                        id: '00${MockData.clients.length + 1}',
                        name: nameC.text,
                        accountNumber: accountC.text.isEmpty ? 'ACC-2026-${DateTime.now().millisecond}' : accountC.text,
                        meterNumber: meterC.text,
                        phone: '+254 700 000 000',
                        address: 'Kilimani, Nairobi',
                        lastReading: double.tryParse(readingC.text) ?? 0.0,
                        lastReadingDate: DateTime.now(),
                        monthlyUsage: const [
                          MonthlyUsage(month: 'Feb', units: 12),
                          MonthlyUsage(month: 'Mar', units: 14),
                          MonthlyUsage(month: 'Apr', units: 18),
                        ],
                        latitude: -1.2921,
                        longitude: 36.8219,
                      );
                      setState(() {
                        MockData.clients.add(newClient);
                        _filteredClients = List.from(MockData.clients);
                      });
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.success,
                          content: Text(
                            'Client "${newClient.name}" successfully registered!',
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    'Register Client & Meter',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModalInput(String label, TextEditingController controller, String hint, {TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.outfit(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textDim),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }

  void _showRateCalculatorSheet() {
    double units = 0.0;
    double waterCharge = 0.0;
    double serviceFee = 200.0;
    double total = 0.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setCalcState) {
            return Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.calculate_rounded, color: Colors.purpleAccent),
                      const SizedBox(width: 10),
                      Text(
                        'On-Site Rate Calculator',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Instantly estimate client billing totals based on standard tariff parameters.',
                    style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Input Consumption Units',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.outfit(fontSize: 14),
                    onChanged: (val) {
                      setCalcState(() {
                        units = double.tryParse(val) ?? 0.0;
                        waterCharge = units * 50.0; // Tariffs: KES 50/unit
                        total = waterCharge + serviceFee;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Enter total water units (e.g. 25)...',
                      hintStyle: GoogleFonts.outfit(fontSize: 13, color: AppColors.textDim),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _calcRow('Water Charge (KES 50 / unit)', 'KES ${waterCharge.toStringAsFixed(0)}'),
                        const SizedBox(height: 8),
                        _calcRow('Fixed Service Fee', 'KES ${serviceFee.toStringAsFixed(0)}'),
                        const Divider(height: 20),
                        _calcRow('Estimated Total Bill', 'KES ${total.toStringAsFixed(0)}', isBold: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purpleAccent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Close Calculator',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _calcRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.outfit(fontSize: 13, color: isBold ? AppColors.textPrimary : AppColors.textSecondary, fontWeight: isBold ? FontWeight.w700 : FontWeight.normal)),
        Text(value, style: GoogleFonts.outfit(fontSize: 14, fontWeight: isBold ? FontWeight.w800 : FontWeight.w500, color: isBold ? AppColors.primaryBlue : AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildRoutesSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Today\'s Routes',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Row(
                children: [
                  Text('See all', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(color: AppColors.primaryBlue, shape: BoxShape.circle),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Zone A — Kilimani',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    Text('8 meters', style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 14)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Active',
                  style: GoogleFonts.outfit(color: AppColors.primaryBlue, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentClientsSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Clients',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Row(
                children: [
                  Text('See all', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _filteredClients.length > 2 ? 2 : _filteredClients.length,
          itemBuilder: (context, index) {
            final client = _filteredClients[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ClientProfileScreen(client: client),
                    ),
                  );
                },
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Text(
                      client.name.substring(0, 1),
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                title: Text(client.name, style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
                subtitle: Text(client.meterNumber, style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 13)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${client.lastReading.toInt()} units',
                      style: GoogleFonts.outfit(color: AppColors.primaryBlue, fontWeight: FontWeight.w800),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textDim),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActivityLogSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity Logs',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _recentActivity.length,
          itemBuilder: (context, index) {
            final log = _recentActivity[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log['client'],
                          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary),
                        ),
                        Text(
                          'Meter: ${log['meter']} | ${log['time']}',
                          style: GoogleFonts.outfit(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        log['amount'],
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w800, color: AppColors.primaryBlue, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.success,
                              content: Text(
                                'SMS Receipt successfully re-sent to ${log['client']} (${log['phone']})!',
                                style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            const Icon(Icons.sms_rounded, size: 10, color: AppColors.primaryBlue),
                            const SizedBox(width: 4),
                            Text(
                              'Resend SMS',
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFAB() {
    return Container(
      width: 65,
      height: 65,
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Icon(Icons.add, color: Colors.white, size: 35),
    );
  }
}

class RouteMapPainter extends CustomPainter {
  final double pulseValue;

  RouteMapPainter(this.pulseValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = AppColors.primaryBlue.withValues(alpha: 0.3)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final paintCompletedLine = Paint()
      ..color = AppColors.success.withValues(alpha: 0.5)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final points = [
      Offset(size.width * 0.15, size.height * 0.75), // Node 1 (Completed)
      Offset(size.width * 0.35, size.height * 0.45), // Node 2 (Completed)
      Offset(size.width * 0.60, size.height * 0.60), // Node 3 (Active Target)
      Offset(size.width * 0.85, size.height * 0.25), // Node 4 (Pending)
    ];

    // Connecting paths
    canvas.drawLine(points[0], points[1], paintCompletedLine);
    canvas.drawLine(points[1], points[2], paintCompletedLine);
    canvas.drawLine(points[2], points[3], paintLine);

    // Completed nodes
    final nodePaintCompleted = Paint()
      ..color = AppColors.success
      ..style = PaintingStyle.fill;

    canvas.drawCircle(points[0], 8, nodePaintCompleted);
    canvas.drawCircle(points[1], 8, nodePaintCompleted);

    // Pulsing current active node
    final pulsePaint = Paint()
      ..color = AppColors.primaryBlue.withValues(alpha: 0.4 * (1 - pulseValue))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(points[2], 8 + (pulseValue * 14), pulsePaint);

    final nodePaintTarget = Paint()
      ..color = AppColors.primaryBlue
      ..style = PaintingStyle.fill;
    canvas.drawCircle(points[2], 8, nodePaintTarget);

    // Pending node
    final nodePaintPending = Paint()
      ..color = AppColors.textDim
      ..style = PaintingStyle.fill;
    canvas.drawCircle(points[3], 7, nodePaintPending);
  }

  @override
  bool shouldRepaint(covariant RouteMapPainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue;
  }
}
