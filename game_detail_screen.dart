import 'package:best_flutter_ui_templates/app_theme.dart';
import 'package:flutter/material.dart';

import 'game.dart';

/// 单个游戏详情页：展示封面、基础信息和占位攻略列表。
class GameDetailScreen extends StatelessWidget {
  const GameDetailScreen({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.nearlyWhite,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            backgroundColor: AppTheme.nearlyWhite,
            foregroundColor: AppTheme.darkText,
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                game.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              background: Image.asset(
                game.cover,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(game.genre, style: AppTheme.subtitle),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Icon(Icons.star, size: 20, color: Colors.amber[600]),
                      const SizedBox(width: 4),
                      Text('${game.rating.toStringAsFixed(1)} / 5.0', style: AppTheme.body2),
                      const SizedBox(width: 16),
                      const Icon(Icons.person, size: 20, color: AppTheme.grey),
                      const SizedBox(width: 4),
                      Text('${game.playerCount} 人在玩', style: AppTheme.body2),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('支持平台', style: AppTheme.title),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: game.platforms
                        .map(
                          (String p) => Chip(
                            label: Text(p),
                            backgroundColor: AppTheme.chipBackground,
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  Text('游戏简介', style: AppTheme.title),
                  const SizedBox(height: 8),
                  Text(
                    '这里是游戏简介占位文案。后续可以从后端接口拉取真实的游戏详细描述、更新日志等内容。',
                    style: AppTheme.body1,
                  ),
                  const SizedBox(height: 24),
                  Text('热门攻略（占位）', style: AppTheme.title),
                  const SizedBox(height: 8),
                  const _GuidePlaceholderList(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuidePlaceholderList extends StatelessWidget {
  const _GuidePlaceholderList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List<Widget>.generate(3, (int index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              const Icon(Icons.article_outlined, color: AppTheme.darkText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '示例攻略标题 ${index + 1}',
                  style: AppTheme.body1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
