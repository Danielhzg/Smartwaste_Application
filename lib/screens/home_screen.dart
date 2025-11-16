import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/news_article.dart';
import '../widgets/news_card.dart';
import '../widgets/section_title.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onTabChange;
  const HomeScreen({super.key, this.onTabChange});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  bool _showTitle = false;
  late Animation<double> _bgAnim;
  bool _isRefreshing = false;
  List<NewsArticle> _articles = <NewsArticle>[];
  final List<ArticleCategory?> _categories = <ArticleCategory?>[
    null,
    ArticleCategory.waste,
    ArticleCategory.recycling,
    ArticleCategory.innovation,
    ArticleCategory.environment,
    ArticleCategory.education,
  ];
  ArticleCategory? _selectedCategory;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _bgController;
  late final AnimationController _fabController;
  late final Animation<double> _fabScale;
  Timer? _debounce;

  
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _bgController =
        AnimationController(duration: const Duration(seconds: 8), vsync: this);
    _fabController = AnimationController(
        duration: const Duration(milliseconds: 350), vsync: this);

    _bgAnim = CurvedAnimation(parent: _bgController, curve: Curves.linear);
    _fabScale =
        CurvedAnimation(parent: _fabController, curve: Curves.elasticOut);

    _bgController.repeat();
    _fabController.forward();

    _articles = List<NewsArticle>.from(dummyNewsArticles);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _bgController.dispose();
    _fabController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    final bool shouldShow =
        _scrollController.hasClients && _scrollController.offset > 120;
    if (_showTitle != shouldShow) {
      setState(() => _showTitle = shouldShow);
      if (shouldShow) HapticFeedback.lightImpact();
    }
  }

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _articles = List<NewsArticle>.from(dummyNewsArticles)..shuffle();
      _isRefreshing = false;
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _query = value.trim();
      });
    });
  }

  Future<void> _scrollToTop() async {
    if (!_scrollController.hasClients) return;
    await _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppTheme.backgroundColor,
      floatingActionButton: _showTitle
          ? FloatingActionButton(
              onPressed: _scrollToTop,
              backgroundColor: AppTheme.cardColor,
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Icon(Icons.arrow_upward_rounded, color: AppTheme.primaryColor, size: 28),
              tooltip: 'Scroll ke atas',
            )
          : null,
      body: Stack(
        children: [
          // Gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor, AppTheme.backgroundColor],
                  stops: [0, 0.3, 1],
                ),
              ),
            ),
          ),
          // Main content
          RefreshIndicator(
            onRefresh: _refresh,
            backgroundColor: AppTheme.cardColor,
            color: AppTheme.primaryColor,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: SizedBox(height: topPadding > 0 ? topPadding - 8 : 0),
                ),
                SliverToBoxAdapter(child: _buildAppBarModern(context)),
                SliverToBoxAdapter(child: _buildHeaderCardModern(context)),
                SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverToBoxAdapter(child: _buildSearchBarModern(context)),
                SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverToBoxAdapter(child: _buildQuickActionsModern(context)),
                SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverToBoxAdapter(child: _buildCategoryChipsModern(context)),
                SliverToBoxAdapter(child: SizedBox(height: 16)),
                _buildLatestArticlesEnhancedModern(context),
                SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Modern Search Bar
  Widget _buildSearchBarModern(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari artikel, topik, atau tag...',
                border: InputBorder.none,
                prefixIcon: Icon(Icons.search_rounded, color: AppTheme.textLight),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: Icon(Icons.close_rounded, color: AppTheme.textLight),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  // Modern Quick Actions
  Widget _buildQuickActionsModern(BuildContext context) {
    // Responsive width for quick actions
    final double actionWidth = (MediaQuery.of(context).size.width - 46) / 2;
    final actions = [
      {
        'icon': Icons.qr_code_scanner_rounded,
        'title': 'Scan Sampah',
        'subtitle': 'Identifikasi',
        'gradient': [AppTheme.primaryColor, AppTheme.secondaryColor],
        'onTap': () => widget.onTabChange?.call(1),
      },
      {
        'icon': Icons.chat_bubble_rounded,
        'title': 'FAQ',
        'subtitle': 'Konsultasi',
        'gradient': [AppTheme.primaryColor, AppTheme.secondaryColor],
        'onTap': () => widget.onTabChange?.call(2),
      },
    ];
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 18),
        itemBuilder: (context, i) {
          final a = actions[i];
          return GestureDetector(
            onTap: a['onTap'] as void Function()?,
            child: Container(
              width: actionWidth,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  colors: (a['gradient'] as List<Color>),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.09),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(a['icon'] as IconData, color: AppTheme.cardColor, size: 28),
                  const SizedBox(height: 10),
                  Text(
                    a['title'] as String,
                    style: const TextStyle(
                      color: AppTheme.cardColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      a['subtitle'] as String,
                      style: const TextStyle(
                        color: AppTheme.textLight,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Modern Featured Article
  Widget _buildFeaturedArticleModern(BuildContext context) {
    // Responsive height, min 170 max 220
    final double featuredHeight = MediaQuery.of(context).size.width > 400 ? 210 : 170;
    if (_isRefreshing || _articles.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 18),
        height: 190,
        decoration: BoxDecoration(
          color: AppTheme.dividerColor,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        ),
      );
    }
    final NewsArticle featured = _articles.first;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.09),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.network(
              featured.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppTheme.dividerColor,
                child: Icon(Icons.image, size: 54, color: AppTheme.textLight),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.38), Colors.transparent],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
          ),
          Positioned(
            top: 18,
            left: 18,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.92),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _categoryLabel(featured.category),
                style: const TextStyle(
                  color: AppTheme.cardColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 28,
            right: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  featured.title,
                  style: const TextStyle(
                    color: AppTheme.cardColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 0.1,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.access_time, color: AppTheme.textLight, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM d, yyyy').format(featured.publishDate),
                      style: const TextStyle(color: AppTheme.textLight, fontSize: 12),
                    ),
                    const Spacer(),
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.16),
                      child: Icon(Icons.person, size: 16, color: Colors.white),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      featured.author,
                      style: const TextStyle(color: AppTheme.cardColor, fontSize: 12.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Modern Category Chips
  Widget _buildCategoryChipsModern(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final ArticleCategory? cat = _categories[index];
            final bool isSelected = _selectedCategory == cat;
            final label = cat == null ? 'Semua' : _categoryLabel(cat);
            return AnimatedContainer(
              duration: const Duration(milliseconds: 270),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : AppTheme.cardColor,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.17),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() => _selectedCategory = isSelected ? null : cat);
                    _scrollToTop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Modern Article List
  Widget _buildLatestArticlesEnhancedModern(BuildContext context) {
    // Avoid overflow by ensuring summary/text maxLines and ellipsis everywhere
    if (_isRefreshing) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
        ),
      );
    }
    List<NewsArticle> list = _selectedCategory == null
        ? _articles
        : _articles.where((a) => a.category == _selectedCategory).toList();
    if (list.isEmpty) {
      return SliverToBoxAdapter(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 36),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppTheme.backgroundColor,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Icon(Icons.article_outlined, size: 54, color: AppTheme.textLight),
              const SizedBox(height: 16),
              Text(
                'Belum ada artikel.',
                style: TextStyle(fontSize: 17, color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final NewsArticle article = list[index];
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 400 + index * 60),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * 40),
                  child: child,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 18,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {},
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                            child: Image.network(
                              article.imageUrl,
                              height: MediaQuery.of(context).size.width > 400 ? 170 : 130,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                height: MediaQuery.of(context).size.width > 400 ? 170 : 130,
                                color: AppTheme.dividerColor,
                                child: Icon(Icons.image, size: 54, color: AppTheme.textLight),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 16,
                            left: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.85),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                _categoryLabel(article.category),
                                style: TextStyle(
                                  color: AppTheme.cardColor,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
                        child: Text(
                          article.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('MMM d, yyyy').format(article.publishDate),
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            const Spacer(),
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: Colors.grey.shade100,
                              child: Icon(Icons.person, size: 16, color: AppTheme.textSecondary),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                article.author,
                                style: TextStyle(fontSize: 12.5, color: Colors.black54),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                        child: Text(
                          article.summary,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13.5, color: AppTheme.textPrimary),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 18, bottom: 16),
                        child: GestureDetector(
                          onTapDown: (d) => {},
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Text(
                              'Read more',
                              style: TextStyle(
                                color: Colors.blue.shade600,
                                fontWeight: FontWeight.w500,
                                fontSize: 13.5,
                                decoration: TextDecoration.underline,
                              ),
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
        },
        childCount: list.length,
      ),
    );
  }

  // Modern AppBar
  Widget _buildAppBarModern(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            AnimatedOpacity(
              opacity: _showTitle ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: Text(
                'SmartWaste',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                  color: Colors.white.withOpacity(0.98),
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Modern Header Card
  Widget _buildHeaderCardModern(BuildContext context) {
    final hour = DateTime.now().hour;
    String greet;
    if (hour < 11) {
      greet = 'Selamat pagi!';
    } else if (hour < 16) {
      greet = 'Selamat siang!';
    } else if (hour < 19) {
      greet = 'Selamat sore!';
    } else {
      greet = 'Selamat malam!';
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/icon_apk.png',
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.smart_toy_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greet,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ayo Jaga Lingkunganmu!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(ArticleCategory category) {
    switch (category) {
      case ArticleCategory.waste:
        return 'Pengelolaan Sampah';
      case ArticleCategory.recycling:
        return 'Daur Ulang';
      case ArticleCategory.environment:
        return 'Lingkungan';
      case ArticleCategory.innovation:
        return 'Inovasi';
      case ArticleCategory.education:
        return 'Edukasi';
    }
  }

  // Modern article SliverList as a method

}
