import 'package:flutter/material.dart';

/// 简单的游戏数据模型和本地假数据，用于 Demo 展示。
class Game {
  final String id;
  final String name;
  final String cover; // 本地图片路径
  final String genre; // 类型 / 标签
  final double rating; // 评分
  final int playerCount; // 当前玩家数
  final List<String> platforms; // 支持平台

  const Game({
    required this.id,
    required this.name,
    required this.cover,
    required this.genre,
    required this.rating,
    required this.playerCount,
    required this.platforms,
  });
}

/// 本地假数据：后续接入后端时，可以替换为接口返回的数据。
const List<Game> mockGames = <Game>[
  Game(
    id: '1',
    name: 'Apex Legends',
    cover: 'assets/fitness_app/fitness_app.png',
    genre: 'FPS / Battle Royale',
    rating: 4.6,
    playerCount: 1200000,
    platforms: <String>['PC', 'PS', 'Xbox'],
  ),
  Game(
    id: '2',
    name: 'Genshin Impact',
    cover: 'assets/design_course/design_course.png',
    genre: '开放世界 / RPG',
    rating: 4.7,
    playerCount: 2500000,
    platforms: <String>['PC', 'PS', 'Mobile'],
  ),
  Game(
    id: '3',
    name: 'Valorant',
    cover: 'assets/hotel/hotel_booking.png',
    genre: '战术射击',
    rating: 4.5,
    playerCount: 900000,
    platforms: <String>['PC'],
  ),
];
