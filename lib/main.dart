import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:dice_bear/dice_bear.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tuon Ta! Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFBA8548),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        cardTheme: CardThemeData(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      home: const CategoryListScreen(),
    );
  }
}

// Data Models
class VideoCategory {
  final String name;
  final String displayName;
  final String translation;
  final String icon;
  final List<VideoItem> videos;

  VideoCategory({
    required this.name,
    required this.displayName,
    required this.translation,
    required this.icon,
    required this.videos,
  });

  factory VideoCategory.fromJson(Map<String, dynamic> json) {
    return VideoCategory(
      name: json['name'] ?? '',
      displayName: json['displayName'] ?? '',
      translation: json['translation'] ?? '',
      icon: json['icon'] ?? '',
      videos:
          (json['videos'] as List?)
              ?.map((v) => VideoItem.fromJson(v))
              .toList() ??
          [],
    );
  }

  // Assuming 1 star per video for now
  int get totalStars => videos.length;
  // Mock collected stars - later this should come from user progress storage
  // For demo: default to 0, or could be random
  int get collectedStars => 0; // Placeholder

  String get thumbnailPath {
    const thumbnailMap = {
      'hands': 'assets/images/thumbnails/hands-thumb.png',
      'legends': 'assets/images/thumbnails/legends-thumb.png',
      'letters': 'assets/images/thumbnails/letnum-thumb.png',
      'myths': 'assets/images/thumbnails/myths-thumb.png',
      'numbers': 'assets/images/thumbnails/letnum-thumb.png',
      'poems': 'assets/images/thumbnails/poems-thumb.png',
      'songs': 'assets/images/thumbnails/songs-thumb.png',
      'stories': 'assets/images/thumbnails/stories-thumb.png',
    };
    return thumbnailMap[name] ?? 'assets/images/thumbnails/default-thumb.png';
  }

  Color get cardColor {
    const colorMap = {
      'hands': Color(0xFFFFE066),
      'legends': Color(0xFF9B59B6),
      'letters': Color(0xFF3498DB),
      'myths': Color(0xFFE74C3C),
      'numbers': Color(0xFF2ECC71),
      'poems': Color(0xFFFF6B9D),
      'songs': Color(0xFFFF9F43),
      'stories': Color(0xFF00D2D3),
    };
    return colorMap[name] ?? const Color(0xFF95A5A6);
  }

  IconData get iconData {
    switch (icon) {
      case 'pan_tool':
        return Icons.pan_tool;
      case 'auto_stories':
        return Icons.auto_stories;
      case 'abc':
        return Icons.abc;
      case 'castle':
        return Icons.castle;
      case 'pin':
        return Icons.pin;
      case 'menu_book':
        return Icons.menu_book;
      case 'music_note':
        return Icons.music_note;
      case 'movie':
        return Icons.movie;
      default:
        return Icons.folder;
    }
  }
}

class VideoItem {
  final String file;
  final String title;

  VideoItem({required this.file, required this.title});

  factory VideoItem.fromJson(Map<String, dynamic> json) {
    return VideoItem(file: json['file'] ?? '', title: json['title'] ?? '');
  }
}

// Avatar Data Model
class AvatarData {
  final String seed;
  final String name;
  final Color color;
  final int cost; // Cost in stars (0 for free)

  const AvatarData({
    required this.seed,
    required this.name,
    required this.color,
    this.cost = 0,
  });

  static const AvatarData defaultAvatar = AvatarData(
    seed: 'Happy',
    name: 'Happy Kid',
    color: Color(0xFFFFB74D),
    cost: 0,
  );

  static const List<AvatarData> avatars = [
    defaultAvatar,
    AvatarData(
      seed: 'Cool',
      name: 'Cool Cat',
      color: Color(0xFF64B5F6),
      cost: 0,
    ),
    AvatarData(
      seed: 'Giggle',
      name: 'Giggles',
      color: Color(0xFFE57373),
      cost: 0,
    ),
    AvatarData(
      seed: 'Buddy',
      name: 'Best Buddy',
      color: Color(0xFF81C784),
      cost: 0,
    ),
    AvatarData(
      seed: 'Lucky',
      name: 'Lucky Charm',
      color: Color(0xFFFFD54F),
      cost: 0,
    ),
    // Locked Avatars
    AvatarData(
      seed: 'Sunny',
      name: 'Sunny Day',
      color: Color(0xFFFFCA28),
      cost: 5,
    ),
    AvatarData(
      seed: 'Magic',
      name: 'Magician',
      color: Color(0xFFBA68C8),
      cost: 5,
    ),
    AvatarData(
      seed: 'Princess',
      name: 'Royal',
      color: Color(0xFFF06292),
      cost: 5,
    ),
    AvatarData(
      seed: 'Champ',
      name: 'Champion',
      color: Color(0xFFFF8A65),
      cost: 5,
    ),
    AvatarData(
      seed: 'Artist',
      name: 'Artist',
      color: Color(0xFF4DB6AC),
      cost: 10,
    ),
    AvatarData(
      seed: 'Genius',
      name: 'Genius',
      color: Color(0xFF9575CD),
      cost: 10,
    ),
    AvatarData(
      seed: 'Explorer',
      name: 'Explorer',
      color: Color(0xFF7986CB),
      cost: 10,
    ),
  ];
}

// Star Manager for handling simple economy state
class StarManager {
  static final StarManager _instance = StarManager._internal();
  factory StarManager() => _instance;
  StarManager._internal();

  int balance = 10; // Start with 10 stars for testing
  final Set<String> _unlockedAvatars = {
    'Happy Kid',
    'Cute Pet',
    'Shining Star',
  };

  bool isUnlocked(String avatarName) => _unlockedAvatars.contains(avatarName);

  bool hasEnough(int cost) => balance >= cost;

  bool unlock(String avatarName, int cost) {
    if (balance >= cost) {
      balance -= cost;
      _unlockedAvatars.add(avatarName);
      return true;
    }
    return false;
  }

  void earnStar(int amount) {
    balance += amount;
  }
}

// Animated Item Widget for List Animations
class AnimatedItem extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration delay;

  const AnimatedItem({
    super.key,
    required this.child,
    required this.index,
    this.delay = const Duration(milliseconds: 100),
  });

  @override
  State<AnimatedItem> createState() => _AnimatedItemState();
}

class _AnimatedItemState extends State<AnimatedItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutQuad));

    // Staggered delay based on index
    Future.delayed(widget.delay * widget.index, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(scale: _scaleAnimation, child: widget.child),
      ),
    );
  }
}

// Category List Screen
class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  List<VideoCategory> categories = [];
  bool isLoading = true;
  AvatarData selectedAvatar = AvatarData.defaultAvatar;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final jsonString = await rootBundle.loadString('assets/videos.json');
      final jsonData = json.decode(jsonString);
      final categoryList = (jsonData['categories'] as List)
          .map((c) => VideoCategory.fromJson(c))
          .toList();
      // Debug: Print category names to verify data
      for (var cat in categoryList) {
        debugPrint(
          'Category: ${cat.name} | Display: ${cat.displayName} | Translation: ${cat.translation}',
        );
      }
      setState(() {
        categories = categoryList;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      debugPrint('Error loading categories: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF281913),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFBA8548),
                  strokeWidth: 4,
                ),
              )
            : categories.isEmpty
            ? const Center(
                child: Text(
                  'Wala sang kategorya 😢',
                  style: TextStyle(fontSize: 18, color: Color(0xFFBA8548)),
                ),
              )
            : CustomScrollView(
                slivers: [
                  // Collapsible App Bar with title
                  SliverAppBar(
                    backgroundColor: const Color(0xFF281913),
                    expandedHeight: 220,
                    floating: false,
                    pinned: true,
                    leading: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GestureDetector(
                        onTap: () async {
                          final result = await Navigator.push<AvatarData>(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AvatarScreen(currentAvatar: selectedAvatar),
                            ),
                          );
                          if (result != null) {
                            selectedAvatar = result;
                          }
                          // Always refresh to show potential star balance changes
                          setState(() {});
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: selectedAvatar.color.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(4),
                          child: ClipOval(
                            child: DiceBearBuilder(
                              sprite: DiceBearSprite.funEmoji,
                              seed: selectedAvatar.seed,
                            ).build().toImage(),
                          ),
                        ),
                      ),
                    ),
                    actions: [
                      // Star Counter
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFFFD700),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFFD700),
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            // Show global balance from StarManager
                            Text(
                              '${StarManager().balance}',
                              style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFBA8548).withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.settings,
                              color: Color(0xFFBA8548),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      collapseMode: CollapseMode.parallax,
                      background: Container(
                        color: const Color(0xFF281913),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Mascot head image
                            Image.asset(
                              'assets/images/title.png',
                              width: 250,
                              height: 100,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.pets,
                                  color: Color(0xFFBA8548),
                                  size: 84,
                                );
                              },
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                children: [
                                  SizedBox(height: 8),
                                  Text(
                                    'Let us learn Hiligaynon, read, and do more!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.normal,
                                      color: Color.fromARGB(255, 255, 190, 116),
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Grid content
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.75,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        // First item is Mini Games card
                        if (index == 0) {
                          return AnimatedItem(
                            index: index,
                            child: _MiniGamesCard(),
                          );
                        }
                        final category = categories[index - 1];
                        return AnimatedItem(
                          index: index,
                          child: _CategoryCard(
                            category: category,
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      VideoListScreen(category: category),
                                ),
                              );
                              // Refresh state to update star counter
                              if (mounted) setState(() {});
                            },
                          ),
                        );
                      }, childCount: categories.length + 1),
                    ),
                  ),
                  // Footer
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
                        horizontal: 16,
                      ),
                      child: Column(
                        children: [
                          const Divider(
                            color: Color(0xFFBA8548),
                            thickness: 0.5,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/mascot-head.png',
                                width: 32,
                                height: 32,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.pets,
                                    color: Color(0xFFBA8548),
                                    size: 32,
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Tuon Ta! Hub',
                                style: TextStyle(
                                  color: Color(0xFFBA8548),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'West Visayas State University in partnership with SMART and PLDT',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color.fromARGB(255, 255, 190, 116),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final VideoCategory category;
  final VoidCallback onTap;

  const _CategoryCard({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title at top - Hiligaynon with English translation
            Container(
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: category.cardColor.withOpacity(0.25),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    category.displayName.isEmpty
                        ? category.name
                        : category.displayName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF1F2937),
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (category.translation.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        category.translation,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[700],
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
            // Thumbnail
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    category.thumbnailPath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              category.cardColor.withOpacity(0.3),
                              category.cardColor.withOpacity(0.6),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            category.iconData,
                            size: 56,
                            color: category.cardColor,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Stars Progress Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: category.totalStars > 0
                          ? category.collectedStars / category.totalStars
                          : 0,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFFFD700),
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${category.collectedStars}/${category.totalStars} Stars Collected',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Video List Screen
class VideoListScreen extends StatelessWidget {
  final VideoCategory category;

  const VideoListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF281913),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(category.iconData, color: category.cardColor),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                category.displayName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: Color(0xFFBA8548),
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF281913),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFBA8548)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: category.videos.length,
        itemBuilder: (context, index) {
          final video = category.videos[index];
          return AnimatedItem(
            index: index,
            child: _VideoCard(video: video, category: category, index: index),
          );
        },
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final VideoItem video;
  final VideoCategory category;
  final int index;

  const _VideoCard({
    required this.video,
    required this.category,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        borderRadius: BorderRadius.circular(24),
        elevation: 6,
        shadowColor: category.cardColor.withOpacity(0.25),
        color: Colors.white,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VideoPlayerScreen(
                  videoPath: 'assets/videos/${category.name}/${video.file}',
                  videoTitle: video.title,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: category.cardColor.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Play Button - Circular
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        category.cardColor,
                        category.cardColor.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: category.cardColor.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Video Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Episode Chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: category.cardColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'EPISODE ${index + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: category.cardColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        video.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFF2D3436),
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Arrow Icon
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.grey[400],
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Slider Thumb Shape for Mascot Head
class MascotSliderThumbShape extends SliderComponentShape {
  final ui.Image? image;

  MascotSliderThumbShape({this.image});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(40, 40);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    if (image != null) {
      final double imageSize = 40.0;
      final Offset imageOffset = Offset(
        center.dx - (imageSize / 2),
        center.dy - (imageSize / 2),
      );

      // Draw shadow
      final Path shadowPath = Path()
        ..addOval(
          Rect.fromCenter(
            center: center + const Offset(0, 2),
            width: imageSize,
            height: imageSize,
          ),
        );
      canvas.drawShadow(shadowPath, Colors.black, 4.0, true);

      // Draw Image
      paintImage(
        canvas: canvas,
        rect: Rect.fromLTWH(
          imageOffset.dx,
          imageOffset.dy,
          imageSize,
          imageSize,
        ),
        image: image!,
        fit: BoxFit.contain,
      );
    } else {
      // Fallback if image not loaded
      canvas.drawCircle(center, 12, Paint()..color = const Color(0xFFBA8548));
      canvas.drawCircle(center, 10, Paint()..color = Colors.white);
    }
  }
}

class CustomVideoControls extends StatefulWidget {
  final VideoPlayerController controller;
  final String videoTitle;

  const CustomVideoControls({
    super.key,
    required this.controller,
    required this.videoTitle,
  });

  @override
  State<CustomVideoControls> createState() => _CustomVideoControlsState();
}

class _CustomVideoControlsState extends State<CustomVideoControls> {
  bool _showControls = true;
  bool _isFullScreen = false;
  bool _hasRewarded = false;
  ui.Image? _mascotImage;

  @override
  void initState() {
    super.initState();
    _loadMascotImage();
    // Auto-hide controls initially
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && widget.controller.value.isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });

    // Listen to video state for UI updates and rewards
    widget.controller.addListener(_videoListener);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_videoListener);
    // Reset orientation when exiting
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  void _videoListener() {
    if (mounted) setState(() {});

    // Check for reward
    if (widget.controller.value.position >= widget.controller.value.duration &&
        !_hasRewarded) {
      _hasRewarded = true;
      _giveReward();
    }
  }

  void _giveReward() {
    final startManager = StarManager();
    startManager.earnStar(1);

    // Show reward dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF281913),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.star_rounded, color: Color(0xFFFFD700), size: 32),
            SizedBox(width: 8),
            Text('Great Job!', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'You finished the video and earned 1 Star! ⭐',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to video list
            },
            child: const Text(
              'Yay!',
              style: TextStyle(
                color: Color(0xFFBA8548),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleFullScreen() {
    setState(() {
      _isFullScreen = !_isFullScreen;
    });

    if (_isFullScreen) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  Future<void> _loadMascotImage() async {
    final ByteData data = await rootBundle.load(
      'assets/images/mascot-head.png',
    );
    final ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
    );
    final ui.FrameInfo fi = await codec.getNextFrame();
    if (mounted) {
      setState(() {
        _mascotImage = fi.image;
      });
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showControls = !_showControls;
        });
      },
      child: Container(
        color: _showControls
            ? Colors.black.withOpacity(0.4)
            : Colors.transparent,
        child: _showControls
            ? Stack(
                children: [
                  // Top Bar (Back Button & Title)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.transparent,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: AppBar(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        leading: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        title: Text(
                          widget.videoTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  // Center Play/Pause Button and Full Screen
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Replay 10s
                        IconButton(
                          icon: const Icon(
                            Icons.replay_10_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                          onPressed: () {
                            final newPos =
                                widget.controller.value.position -
                                const Duration(seconds: 10);
                            widget.controller.seekTo(newPos);
                          },
                        ),
                        const SizedBox(width: 32),
                        // Play/Pause
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFBA8548).withOpacity(0.8),
                          ),
                          child: IconButton(
                            iconSize: 64,
                            icon: Icon(
                              widget.controller.value.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              if (widget.controller.value.isPlaying) {
                                widget.controller.pause();
                              } else {
                                widget.controller.play();
                                // Auto-hide after playing
                                Future.delayed(const Duration(seconds: 2), () {
                                  if (mounted &&
                                      widget.controller.value.isPlaying) {
                                    setState(() {
                                      _showControls = false;
                                    });
                                  }
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 32),
                        // Forward 10s
                        IconButton(
                          icon: const Icon(
                            Icons.forward_10_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                          onPressed: () {
                            final newPos =
                                widget.controller.value.position +
                                const Duration(seconds: 10);
                            widget.controller.seekTo(newPos);
                          },
                        ),
                      ],
                    ),
                  ),
                  // Full Screen Button (Bottom Right above bar)
                  Positioned(
                    bottom: 80,
                    right: 16,
                    child: IconButton(
                      icon: Icon(
                        _isFullScreen
                            ? Icons.fullscreen_exit_rounded
                            : Icons.fullscreen_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                      onPressed: _toggleFullScreen,
                    ),
                  ),
                  // Bottom Controls (Seeker)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.8),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            _formatDuration(widget.controller.value.position),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: const Color(0xFFBA8548),
                                inactiveTrackColor: Colors.white.withOpacity(
                                  0.3,
                                ),
                                thumbShape: MascotSliderThumbShape(
                                  image: _mascotImage,
                                ),
                                overlayColor: const Color(
                                  0xFFBA8548,
                                ).withOpacity(0.2),
                                trackHeight: 6,
                              ),
                              child: Slider(
                                value: widget
                                    .controller
                                    .value
                                    .position
                                    .inSeconds
                                    .toDouble()
                                    .clamp(
                                      0.0,
                                      widget.controller.value.duration.inSeconds
                                          .toDouble(),
                                    ),
                                min: 0.0,
                                max: widget.controller.value.duration.inSeconds
                                    .toDouble(),
                                onChanged: (value) {
                                  final newPos = Duration(
                                    seconds: value.toInt(),
                                  );
                                  widget.controller.seekTo(newPos);

                                  // Reset reward check if scrobbled back
                                  if (_hasRewarded &&
                                      newPos <
                                          widget.controller.value.duration -
                                              const Duration(seconds: 1)) {
                                    setState(() {
                                      _hasRewarded = false;
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                          Text(
                            _formatDuration(widget.controller.value.duration),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Container(), // Invisible touch target to show controls
      ),
    );
  }
}

// Video Player Screen
class VideoPlayerScreen extends StatefulWidget {
  final String videoPath;
  final String videoTitle;

  const VideoPlayerScreen({
    super.key,
    required this.videoPath,
    required this.videoTitle,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.videoPath)
      ..initialize()
          .then((_) {
            setState(() {
              _isInitialized = true;
            });
            _controller.play();
          })
          .catchError((error) {
            setState(() {
              _hasError = true;
            });
            debugPrint('Error initializing video: $error');
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF281913),
      appBar: AppBar(
        title: Text(
          widget.videoTitle,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16),
        ),
        backgroundColor: const Color(0xFF281913),
        foregroundColor: const Color(0xFFBA8548),
      ),
      body: Center(
        child: _hasError
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 64),
                  const SizedBox(height: 16),
                  const Text(
                    'Failed to load video',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.videoPath,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              )
            : _isInitialized
            ? Stack(
                alignment: Alignment.center,
                children: [
                  AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  ),
                  CustomVideoControls(
                    controller: _controller,
                    videoTitle: widget.videoTitle,
                  ),
                ],
              )
            : const CircularProgressIndicator(color: Color(0xFFBA8548)),
      ),
    );
  }
}

// Avatar Selection Screen
class AvatarScreen extends StatefulWidget {
  final AvatarData currentAvatar;

  const AvatarScreen({super.key, required this.currentAvatar});

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen> {
  final StarManager _starManager = StarManager();

  void _handleAvatarTap(AvatarData avatar) {
    final isUnlocked = _starManager.isUnlocked(avatar.name);

    if (isUnlocked) {
      // Select unlocked avatar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You chose ${avatar.name}! 🎊'),
          backgroundColor: avatar.color,
          duration: const Duration(seconds: 1),
        ),
      );
      Navigator.pop(context, avatar);
    } else {
      // Try to unlock
      if (_starManager.hasEnough(avatar.cost)) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Unlock Avatar?'),
            content: Text(
              'Unlock ${avatar.name} for ${avatar.cost} stars? You have ${_starManager.balance} stars.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    if (_starManager.unlock(avatar.name, avatar.cost)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Avatar Unlocked! 🎉'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  });
                },
                child: const Text(
                  'Unlock',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Not enough stars! Need ${avatar.cost} stars. ⭐️'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF281913),
      appBar: AppBar(
        title: const Text(
          'Choose Your Avatar',
          style: TextStyle(
            color: Color(0xFFBA8548),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            child: Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFFFD700),
                  size: 24,
                ),
                const SizedBox(width: 4),
                Text(
                  '${_starManager.balance}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
        backgroundColor: const Color(0xFF281913),
        iconTheme: const IconThemeData(color: Color(0xFFBA8548)),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pick a friend to represent you! 🎉',
              style: TextStyle(
                color: Color.fromARGB(255, 255, 190, 116),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: AvatarData.avatars.length,
                itemBuilder: (context, index) {
                  final avatar = AvatarData.avatars[index];
                  final isSelected = avatar.name == widget.currentAvatar.name;
                  final isUnlocked = _starManager.isUnlocked(avatar.name);

                  return GestureDetector(
                    onTap: () => _handleAvatarTap(avatar),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: avatar.color.withOpacity(
                              isUnlocked ? (isSelected ? 0.4 : 0.2) : 0.1,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isUnlocked ? avatar.color : Colors.grey,
                              width: isSelected ? 4 : 2,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 80,
                                      height: 80,
                                      child: ClipOval(
                                        child: DiceBearBuilder(
                                          sprite: DiceBearSprite.funEmoji,
                                          seed: avatar.seed,
                                        ).build().toImage(),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      avatar.name,
                                      style: TextStyle(
                                        color: isUnlocked
                                            ? Colors.white
                                            : Colors.grey,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!isUnlocked)
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.lock,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.star_rounded,
                                          color: Color(0xFFFFD700),
                                          size: 16,
                                        ),
                                        Text(
                                          '${avatar.cost}',
                                          style: const TextStyle(
                                            color: Colors.white,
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
                      ],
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
}

// Settings Screen
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = true;
  bool _autoPlay = false;
  bool _parentalControls = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF281913),
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Color(0xFFBA8548),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF281913),
        iconTheme: const IconThemeData(color: Color(0xFFBA8548)),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Sound Settings
          _buildSettingsTile(
            icon: Icons.volume_up,
            title: 'Sound Effects',
            subtitle: 'Play sounds when tapping buttons',
            trailing: Switch(
              value: _soundEnabled,
              onChanged: (value) => setState(() => _soundEnabled = value),
              activeColor: const Color(0xFFBA8548),
            ),
          ),
          const SizedBox(height: 12),
          // Auto-play Settings
          _buildSettingsTile(
            icon: Icons.play_circle_outline,
            title: 'Auto-play Videos',
            subtitle: 'Automatically play next video',
            trailing: Switch(
              value: _autoPlay,
              onChanged: (value) => setState(() => _autoPlay = value),
              activeColor: const Color(0xFFBA8548),
            ),
          ),
          const SizedBox(height: 12),
          // Parental Controls
          _buildSettingsTile(
            icon: Icons.lock,
            title: 'Parental Controls',
            subtitle: 'Restrict access to settings',
            trailing: Switch(
              value: _parentalControls,
              onChanged: (value) => setState(() => _parentalControls = value),
              activeColor: const Color(0xFFBA8548),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(color: Color(0xFFBA8548), thickness: 0.5),
          const SizedBox(height: 24),
          // About Section
          _buildSettingsTile(
            icon: Icons.info_outline,
            title: 'About Tuon Ta! Hub',
            subtitle: 'Version 1.0.0',
            trailing: const Icon(Icons.chevron_right, color: Color(0xFFBA8548)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFBA8548).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFBA8548).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFFBA8548), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color.fromARGB(255, 255, 190, 116),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

// Mini Games Card Widget
class _MiniGamesCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MiniGamesScreen()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title at top
            Container(
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFFFD54F), // Yellow/Gold for Games
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Text(
                  'Mini Games',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF1F2937),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            // Thumbnail
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/thumbnails/games-thumb.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFBA8548), Color(0xFF8B5A2B)],
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.sports_esports,
                            size: 72,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Mini Games Screen
class MiniGamesScreen extends StatelessWidget {
  const MiniGamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF281913),
      appBar: AppBar(
        title: const Text(
          'Mini Games',
          style: TextStyle(
            color: Color(0xFFBA8548),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF281913),
        iconTheme: const IconThemeData(color: Color(0xFFBA8548)),
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFBA8548).withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.sports_esports,
                size: 80,
                color: Color(0xFFBA8548),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Coming Soon!',
              style: TextStyle(
                color: Color(0xFFBA8548),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Fun mini games will be added here.\nStay tuned! 🎮',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color.fromARGB(255, 255, 190, 116),
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
