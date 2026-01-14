import 'package:flutter/material.dart';

import 'game_api.dart';

/// 替换成你自己的 RAWG API Key。推荐在运行命令里用
/// `--dart-define=RAWG_API_KEY=xxx` 注入，避免硬编码。
const String rawgApiKey = String.fromEnvironment(
  'RAWG_API_KEY',
  defaultValue: '',
);

void main() {
  runApp(const GamerClubApp());
}

class GamerClubApp extends StatelessWidget {
  const GamerClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF18C6C1); // 类似 TapTap 青色
    return MaterialApp(
      title: 'GamerClub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryTeal,
          primary: primaryTeal,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F9),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryTeal,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: const GamerClubHomePage(),
    );
  }
}

class GamerClubHomePage extends StatefulWidget {
  const GamerClubHomePage({super.key});

  @override
  State<GamerClubHomePage> createState() => _GamerClubHomePageState();
}

class _GamerClubHomePageState extends State<GamerClubHomePage> {
  int _currentIndex = 0;
  late final RawgApiClient _apiClient;

  @override
  void initState() {
    super.initState();
    _apiClient = RawgApiClient(apiKey: rawgApiKey);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomeTab(apiClient: _apiClient),
      const _CommunityTab(),
      const _ProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text(
          '集游社 · GamerClub',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: '首页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.forum_outlined),
            activeIcon: Icon(Icons.forum),
            label: '社区',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}

class _MissingApiKeyNotice extends StatelessWidget {
  const _MissingApiKeyNotice();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.key_rounded,
              size: 48,
              color: Colors.grey.withOpacity(0.8),
            ),
            const SizedBox(height: 16),
            const Text(
              '请先配置 RAWG API Key',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              '到 rawg.io 注册并获取 key，运行命令时加：\nflutter run --dart-define=RAWG_API_KEY=你的key',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('重新加载')),
        ],
      ),
    );
  }
}

class _GameImagePlaceholder extends StatelessWidget {
  const _GameImagePlaceholder({required this.imageUrl, required this.primary});

  final String? imageUrl;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null) {
      return Container(
        color: primary.withOpacity(0.16),
        child: const Center(
          child: Icon(Icons.videogame_asset_rounded, color: Colors.white),
        ),
      );
    }

    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          color: primary.withOpacity(0.16),
          child: const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: Colors.white,
            ),
          ),
        );
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: primary.withOpacity(0.1),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
    );
  }
}

class _HomeTab extends StatefulWidget {
  const _HomeTab({required this.apiClient});

  final RawgApiClient apiClient;

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  late Future<List<GameSummary>> _popularFuture;

  @override
  void initState() {
    super.initState();
    _popularFuture = widget.apiClient.fetchPopularGames();
  }

  void _reload() {
    setState(() {
      _popularFuture = widget.apiClient.fetchPopularGames();
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    if (widget.apiClient.apiKey.isEmpty) {
      return const _MissingApiKeyNotice();
    }

    return FutureBuilder<List<GameSummary>>(
      future: _popularFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _ErrorState(
            message: '加载 RAWG 数据失败，请检查网络或 API Key。',
            onRetry: _reload,
          );
        }

        final games = snapshot.data ?? [];
        if (games.isEmpty) {
          return _ErrorState(message: '暂时没有热门游戏数据，稍后再试。', onRetry: _reload);
        }

        final featured = games.take(5).toList();
        final rest = games.length > 5 ? games.sublist(5) : games;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SearchBar(primary: primary),
                    const SizedBox(height: 16),
                    const _CategoryChips(),
                    const SizedBox(height: 16),
                    const _SectionTitle(title: '热门推荐'),
                    const SizedBox(height: 8),
                    _FeaturedGameCarousel(games: featured),
                    const SizedBox(height: 16),
                    const _SectionTitle(title: '发现好游戏'),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: _GameList(games: rest),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        );
      },
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.primary});

  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.search, color: Colors.grey[600]),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              '搜索游戏 / 标签 / 社区',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '发现',
              style: TextStyle(
                color: primary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final categories = ['推荐', '新游', '高分', '社区热帖', '独立游戏'];

    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isFirst = index == 0;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isFirst ? primary : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: isFirst
                  ? null
                  : Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: Text(
              categories[index],
              style: TextStyle(
                color: isFirst ? Colors.white : Colors.black87,
                fontSize: 13,
                fontWeight: isFirst ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        Text(
          '查看更多',
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _FeaturedGameCarousel extends StatelessWidget {
  const _FeaturedGameCarousel({required this.games});

  final List<GameSummary> games;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: games.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final game = games[index];
          final genreText = game.genres.take(2).join(' · ');
          final ratingText = game.rating <= 0
              ? '--'
              : game.rating.toStringAsFixed(1);

          return Container(
            width: 260,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _GameImagePlaceholder(
                      imageUrl: game.backgroundImage,
                      primary: primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  game.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        genreText.isEmpty ? '暂无标签' : genreText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Colors.amber[400],
                        ),
                        const SizedBox(width: 2),
                        Text(
                          ratingText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GameList extends StatelessWidget {
  const _GameList({required this.games});

  final List<GameSummary> games;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return SliverList.separated(
      itemCount: games.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final game = games[index];
        final ratingText = game.rating <= 0
            ? '--'
            : game.rating.toStringAsFixed(1);
        final tags = (game.genres.isNotEmpty ? game.genres : ['暂无标签'])
            .take(3)
            .toList();

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: _GameImagePlaceholder(
                    imageUrl: game.backgroundImage,
                    primary: primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            game.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: Colors.amber[400],
                            ),
                            const SizedBox(width: 2),
                            Text(
                              ratingText,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      game.released ?? '发行时间未知',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: -4,
                      children: tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 11,
                              color: primary.withOpacity(0.9),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CommunityTab extends StatelessWidget {
  const _CommunityTab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.forum_outlined, size: 40, color: Colors.grey),
          SizedBox(height: 12),
          Text('社区功能开发中', style: TextStyle(fontSize: 14, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.person_outline, size: 40, color: Colors.grey),
          SizedBox(height: 12),
          Text('个人中心开发中', style: TextStyle(fontSize: 14, color: Colors.grey)),
        ],
      ),
    );
  }
}
