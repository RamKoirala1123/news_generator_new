import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/news_card_widget.dart';
import './widgets/swipe_hint_widget.dart';

class HomeScreenInitialPage extends StatefulWidget {
  const HomeScreenInitialPage({super.key});

  @override
  State<HomeScreenInitialPage> createState() => _HomeScreenInitialPageState();
}

class _HomeScreenInitialPageState extends State<HomeScreenInitialPage> {
  final CardSwiperController _cardController = CardSwiperController();
  bool _isRefreshing = false;
  final bool _isOffline = false;
  int _cachedNewsCount = 0;
  List<Map<String, dynamic>> _newsItems = [];

  @override
  void initState() {
    super.initState();
    _loadCachedNews();
  }

  void _loadCachedNews() {
    setState(() {
      _newsItems = [
        {
          "id": 1,
          "title": "Nepal's Economy Shows Strong Recovery in Q4 2025",
          "preview":
              "The Nepali economy has demonstrated remarkable resilience with a 6.2% GDP growth rate in the fourth quarter of 2025, driven by tourism and remittance sectors.",
          "fullContent":
              "Nepal's economic indicators have shown significant improvement in the final quarter of 2025, with the GDP growth rate reaching 6.2%. The tourism sector has been a major contributor, with over 1.2 million tourists visiting Nepal in 2025. Remittance inflows have also increased by 15% compared to the previous year, providing crucial support to household incomes and domestic consumption. The government's infrastructure development initiatives and improved business environment have attracted foreign investment, particularly in the hydropower and technology sectors.",
          "imageUrl":
              "https://images.unsplash.com/photo-1511578113769-29dc1119b407",
          "semanticLabel":
              "Aerial view of Kathmandu valley with modern buildings and traditional architecture against mountain backdrop",
          "source": "The Himalayan Times",
          "publishedDate": DateTime.now().subtract(Duration(hours: 2)),
        },
        {
          "id": 2,
          "title": "New Hydropower Project to Generate 500 MW in Western Nepal",
          "preview":
              "A major hydropower project in Karnali Province is set to begin operations next month, adding 500 megawatts to Nepal's national grid.",
          "fullContent":
              "The Upper Karnali Hydropower Project, one of Nepal's largest infrastructure initiatives, is scheduled to commence operations in February 2026. The 500-megawatt facility represents a significant milestone in Nepal's journey toward energy self-sufficiency. The project, developed through a public-private partnership model, has created over 3,000 jobs during construction and will provide sustainable employment for 500 people during operations. Energy experts predict this will reduce Nepal's dependence on imported electricity and potentially enable power exports to neighboring countries.",
          "imageUrl":
              "https://images.unsplash.com/photo-1729312899738-0144c1820770",
          "semanticLabel":
              "Large hydroelectric dam with water flowing through spillways surrounded by green mountains",
          "source": "Kantipur Daily",
          "publishedDate": DateTime.now().subtract(Duration(hours: 5)),
        },
        {
          "id": 3,
          "title": "Kathmandu Valley Launches Smart City Initiative",
          "preview":
              "The three municipalities of Kathmandu Valley have jointly announced a comprehensive smart city program focusing on digital infrastructure and sustainable urban development.",
          "fullContent":
              "Kathmandu, Lalitpur, and Bhaktapur municipalities have unveiled an ambitious smart city initiative aimed at transforming the valley into a digitally connected, sustainable urban center. The program includes installation of IoT sensors for traffic management, smart waste collection systems, and a unified digital payment platform for public services. The initiative also focuses on preserving cultural heritage while modernizing infrastructure. A mobile application will provide residents with real-time information about public transportation, air quality, and civic services. The project is expected to be implemented in phases over the next three years with an estimated budget of NPR 15 billion.",
          "imageUrl":
              "https://img.rocket.new/generatedImages/rocket_gen_img_13eb29c74-1767173561482.png",
          "semanticLabel":
              "Modern cityscape at dusk with illuminated buildings and digital network connections overlay",
          "source": "Nepal News",
          "publishedDate": DateTime.now().subtract(Duration(hours: 8)),
        },
        {
          "id": 4,
          "title":
              "Tourism Sector Records Historic High with 1.5 Million Visitors",
          "preview":
              "Nepal's tourism industry has achieved unprecedented success in 2025, welcoming 1.5 million international tourists and generating record revenue.",
          "fullContent":
              "The Nepal Tourism Board has announced that 2025 has been the most successful year for tourism in the country's history, with 1.5 million international arrivals. The sector generated approximately USD 2.5 billion in revenue, marking a 40% increase from the previous year. The success is attributed to improved air connectivity, enhanced tourism infrastructure, and effective digital marketing campaigns. Popular destinations like Everest Base Camp, Pokhara, and Chitwan National Park saw significant increases in visitor numbers. The government has announced plans to further develop tourism infrastructure and promote lesser-known destinations to distribute economic benefits more evenly across the country.",
          "imageUrl":
              "https://images.unsplash.com/photo-1665550683587-e28c13b923f1",
          "semanticLabel":
              "Trekkers with backpacks walking on mountain trail with snow-capped Himalayan peaks in background",
          "source": "The Kathmandu Post",
          "publishedDate": DateTime.now().subtract(Duration(hours: 12)),
        },
        {
          "id": 5,
          "title": "Digital Payment Adoption Surges 85% in Rural Nepal",
          "preview":
              "Mobile banking and digital payment platforms have seen remarkable growth in rural areas, with transaction volumes increasing by 85% in the past year.",
          "fullContent":
              "Nepal's financial inclusion efforts have yielded impressive results, with digital payment adoption in rural areas growing by 85% over the past year. The Nepal Rastra Bank reports that mobile banking transactions in rural regions reached NPR 450 billion in 2025. This growth is attributed to improved internet connectivity, smartphone penetration, and government initiatives promoting digital literacy. Local cooperatives and microfinance institutions have played a crucial role in educating rural communities about digital financial services. The trend is expected to continue as the government plans to establish digital payment infrastructure in all 753 local government units by 2027.",
          "imageUrl":
              "https://img.rocket.new/generatedImages/rocket_gen_img_159899371-1767210685952.png",
          "semanticLabel":
              "Close-up of hands holding smartphone showing mobile payment app with transaction confirmation",
          "source": "Republica",
          "publishedDate": DateTime.now().subtract(Duration(hours: 18)),
        },
      ];
      _cachedNewsCount = _newsItems.length;
    });
  }

  Future<void> _refreshNews() async {
    setState(() => _isRefreshing = true);

    await Future.delayed(Duration(seconds: 2));

    _loadCachedNews();

    setState(() => _isRefreshing = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('News feed updated with ${_newsItems.length} articles'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  bool _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    if (direction == CardSwiperDirection.left) {
      HapticFeedback.lightImpact();
      return true;
    } else if (direction == CardSwiperDirection.right) {
      HapticFeedback.mediumImpact();

      if (previousIndex < _newsItems.length) {
        final selectedNews = _newsItems[previousIndex];
        Navigator.of(
          context,
          rootNavigator: true,
        ).pushNamed('/edit-post-screen', arguments: selectedNews);
      }
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(theme),
            Expanded(
              child: _newsItems.isEmpty
                  ? EmptyStateWidget(onRefresh: _refreshNews)
                  : _buildSwipeableCards(theme),
            ),
            SwipeHintWidget(),
            SizedBox(height: 2.h),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
            rootNavigator: true,
          ).pushNamed('/settings-screen');
        },
        child: CustomIconWidget(
          iconName: 'settings',
          color: theme.colorScheme.onPrimary,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NepalNewsSwipe',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
              SizedBox(height: 0.5.h),
              Row(
                children: [
                  if (_isOffline) ...[
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.w,
                        vertical: 0.5.h,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'cloud_off',
                            color: theme.colorScheme.error,
                            size: 12,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            'Offline',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 2.w),
                  ],
                  Text(
                    '$_cachedNewsCount articles cached',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            onPressed: _isRefreshing ? null : _refreshNews,
            icon: _isRefreshing
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  )
                : CustomIconWidget(
                    iconName: 'refresh',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeableCards(ThemeData theme) {
    return Stack(
      children: [
        CardSwiper(
          controller: _cardController,
          cardsCount: _newsItems.length,
          onSwipe: _onSwipe,
          numberOfCardsDisplayed: 3,
          backCardOffset: Offset(0, 3.h),
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          duration: Duration(milliseconds: 300),
          maxAngle: 30,
          threshold: 50,
          scale: 0.9,
          isLoop: false,
          cardBuilder:
              (
                context,
                index,
                horizontalOffsetPercentage,
                verticalOffsetPercentage,
              ) {
                return NewsCardWidget(
                  newsItem: _newsItems[index],
                  horizontalOffset: horizontalOffsetPercentage.toDouble(),
                );
              },
        ),
      ],
    );
  }
}
