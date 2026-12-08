import 'package:estate_management/constants/constant.dart';
import 'package:estate_management/ui/files/add_sale_page.dart.dart';
import 'package:estate_management/ui/files/add_rent_page.dart';
import 'package:material_ui/material_ui.dart';

class AddFileTypePage extends StatelessWidget {
  const AddFileTypePage({super.key});

  Future<void> _openForm(BuildContext context, bool isSale) async {
    if (isSale) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AddPropertyPage(
            onSave: (_) {
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ),
      );
    } else {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AddRentPage(
            onSave: (_) {
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.appBar,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          title: const Text(
            'انتخاب نوع معامله',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;

              final isWide = width >= 650;
              final horizontalPadding = width < 400 ? 14.0 : 24.0;
              final imageHeight = (height * 0.27).clamp(125.0, 210.0);

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 950),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.real_estate_agent_rounded,
                          color: AppColors.addFile,
                          size: 46,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'نوع فایل را انتخاب کنید',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'برای ادامه، نوع معامله ملک را مشخص کنید.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 28),

                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildTypeCard(
                                  context,
                                  isSale: true,
                                  imageHeight: imageHeight,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: _buildTypeCard(
                                  context,
                                  isSale: false,
                                  imageHeight: imageHeight,
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              _buildTypeCard(
                                context,
                                isSale: true,
                                imageHeight: imageHeight,
                              ),
                              const SizedBox(height: 16),
                              _buildTypeCard(
                                context,
                                isSale: false,
                                imageHeight: imageHeight,
                              ),
                            ],
                          ),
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

  Widget _buildTypeCard(
    BuildContext context, {
    required bool isSale,
    required double imageHeight,
  }) {
    final color = isSale ? AppColors.files : AppColors.customers;

    final title = isSale ? 'خرید و فروش' : 'رهن و اجاره';

    final subtitle = isSale
        ? 'ثبت و مدیریت فایل‌های فروش ملک'
        : 'ثبت و مدیریت فایل‌های رهن و اجاره';

    final imageUrl = isSale
        ? 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=900'
        : 'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=900';

    return Material(
      color: AppColors.appBar,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openForm(context, isSale),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: imageHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return Container(
                          color: color.withValues(alpha: 0.12),
                          child: Icon(
                            isSale
                                ? Icons.apartment_rounded
                                : Icons.key_rounded,
                            size: 60,
                            color: color,
                          ),
                        );
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.55),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: 14,
                      bottom: 12,
                      child: Icon(
                        isSale ? Icons.sell_outlined : Icons.key_outlined,
                        color: Colors.white,
                        size: 27,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: color,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'ادامه',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Icon(Icons.arrow_back_rounded, color: color, size: 19),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
