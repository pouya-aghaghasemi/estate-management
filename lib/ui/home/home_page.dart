import 'package:estate_management/constants/constant.dart';
import 'package:estate_management/service/property_storage.dart';
import 'package:estate_management/ui/customers/add_customers_page.dart';
import 'package:estate_management/ui/customers/list_customers.dart';
import 'package:estate_management/ui/files/add_files_page.dart';
import 'package:estate_management/ui/files/list_files.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int? _propertyCount;
  int? _customerCount;
  bool _statsLoading = true;
  String? _statsError;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final properties = await PropertyStorage.instance.getAllProperties();
      final customers = await PropertyStorage.instance.getAllCustomers();

      if (!mounted) return;

      setState(() {
        _propertyCount = properties.length;
        _customerCount = customers.length;
        _statsLoading = false;
        _statsError = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _statsLoading = false;
        _statsError = 'بارگذاری آمار ناموفق بود';
      });
    }
  }

  Future<void> _openPage(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    if (mounted) {
      _loadStats();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;

              final horizontalPadding = width < 360
                  ? 12.0
                  : width < 600
                  ? 16.0
                  : width < 1000
                  ? 28.0
                  : 40.0;

              final contentMaxWidth = width >= 1200 ? 1100.0 : double.infinity;

              final isCompact = width < 400;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 18,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: contentMaxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSectionTitle(
                          'خلاصه وضعیت',
                          'نگاهی سریع به اطلاعات املاک',
                        ),

                        const SizedBox(height: 12),

                        _buildStats(width, isCompact),

                        if (_statsError != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _statsError!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _statsLoading = true;
                                    _statsError = null;
                                  });
                                  _loadStats();
                                },
                                icon: const Icon(
                                  Icons.refresh,
                                  color: AppColors.iconMuted,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 26),

                        _buildSectionTitle(
                          'مدیریت املاک',
                          'دسترسی سریع به بخش‌های برنامه',
                        ),

                        SizedBox(height: width >= 850 ? 30 : 14),

                        _buildHomeGrid(width),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      toolbarHeight: 56,
      backgroundColor: AppColors.appBar,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: Row(
        children: [
          const Icon(Icons.home_rounded, color: AppColors.files, size: 27),
          const SizedBox(width: 7),
          const Text(
            'املاک من',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.nightlight_round,
              color: AppColors.iconMuted,
              size: 21,
            ),
          ),
          const SizedBox(width: 4),
          const CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.avatar,
            child: Icon(Icons.person, size: 19, color: AppColors.white),
          ),
          const SizedBox(width: 7),
          const Text(
            'مدیر',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildStats(double width, bool compact) {
    final spacing = width < 360 ? 8.0 : 12.0;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'فایل‌های ملکی',
            count: _propertyCount,
            icon: Icons.description_outlined,
            color: AppColors.files,
            compact: compact,
          ),
        ),
        SizedBox(width: spacing),
        Expanded(
          child: _buildStatCard(
            title: 'مشتری‌ها',
            count: _customerCount,
            icon: Icons.people_alt_outlined,
            color: AppColors.customers,
            compact: compact,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required int? count,
    required IconData icon,
    required Color color,
    required bool compact,
  }) {
    return Container(
      padding: EdgeInsets.all(compact ? 10 : 15),
      decoration: BoxDecoration(
        color: AppColors.appBar,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          Container(
            width: compact ? 35 : 44,
            height: compact ? 35 : 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: compact ? 19 : 23),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _statsLoading ? '...' : count?.toString() ?? '—',
                  style: TextStyle(
                    color: color,
                    fontSize: compact ? 21 : 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeGrid(double width) {
    final int columns = width >= 850 ? 4 : 2;
    final double spacing = width >= 850
        ? 20
        : width < 400
        ? 10
        : 14;

    final double aspectRatio = width >= 850
        ? 1.05
        : width >= 600
        ? 1.35
        : width < 360
        ? 0.95
        : 1.05;

    return GridView.count(
      padding: EdgeInsets.zero,
      crossAxisCount: columns,
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      childAspectRatio: aspectRatio,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        HomeCard(
          title: 'فایل‌ها',
          subtitle: 'مشاهده فایل‌های ملکی',
          icon: Icons.description_outlined,
          color: AppColors.files,
          compact: width < 400,
          onTap: () => _openPage(PropertiesPage()),
        ),
        HomeCard(
          title: 'مشتری‌ها',
          subtitle: 'مدیریت مشتری‌ها',
          icon: Icons.people_alt_outlined,
          color: AppColors.customers,
          compact: width < 400,
          onTap: () => _openPage(const CustomersPage()),
        ),
        HomeCard(
          title: 'افزودن فایل',
          subtitle: 'ثبت ملک جدید',
          icon: Icons.post_add_rounded,
          color: AppColors.addFile,
          compact: width < 400,
          onTap: () {
            _openPage(
              AddPropertyPage(
                onSave: (customer) {
                  Navigator.pop(context);
                },
              ),
            );
          },
        ),
        HomeCard(
          title: 'افزودن مشتری',
          subtitle: 'ثبت مشتری جدید',
          icon: Icons.person_add_alt_1_rounded,
          color: AppColors.addCustomer,
          compact: width < 400,
          onTap: () {
            _openPage(
              AddCustomerPage(
                onSave: (customer) {
                  Navigator.pop(context);
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class HomeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool compact;
  final VoidCallback onTap;

  const HomeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: color.withValues(alpha: 0.15),
        child: Container(
          padding: EdgeInsets.all(compact ? 9 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.24), width: 1),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableHeight = constraints.maxHeight;

              final iconSize = availableHeight < 120
                  ? 34.0
                  : availableHeight < 160
                  ? 42.0
                  : compact
                  ? 46.0
                  : 60.0;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.19),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color, size: iconSize * 0.53),
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 15 : 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: compact ? 10 : 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: color,
                      size: 18,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
