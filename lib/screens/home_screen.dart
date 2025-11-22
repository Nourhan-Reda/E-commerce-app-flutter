import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/favorite_cubit.dart';
import '../cubits/home_cubit.dart';
import '../models/product_model.dart';
import 'product_detailes_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../main.dart';
import '../l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _popularScrollController = ScrollController();
  final ScrollController _catScrollController = ScrollController();

  int _selectedCategoryIndex = 0;

  final List<Map<String, String>> _categories = [
    {"name": "facecare", "image": "assets/images/cat_facecare.png"},
    {"name": "bodycare", "image": "assets/images/cat_bodycare.webp"},
    {"name": "nailcare", "image": "assets/images/cat_nail.jpg"},
    {"name": "handcare", "image": "assets/images/cat_hand.png"},
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _popularScrollController.dispose();
    _catScrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() => setState(() {});

  void _scrollPopular(double offset) {
    final max = _popularScrollController.hasClients
        ? _popularScrollController.position.maxScrollExtent
        : 0.0;
    final newOffset = (_popularScrollController.offset + offset).clamp(0.0, max);
    _popularScrollController.animateTo(newOffset,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _scrollCategories(double offset) {
    final max = _catScrollController.hasClients
        ? _catScrollController.position.maxScrollExtent
        : 0.0;
    final newOffset = (_catScrollController.offset + offset).clamp(0.0, max);
    _catScrollController.animateTo(newOffset,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _openDetails(ProductModel product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetails(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localize = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.grey[300],
                      child: const Icon(Icons.person, color: Colors.grey),
                    ),
                    IconButton(
                      onPressed: () {
                        MyApp.of(context)?.toggleTheme();
                      },
                      icon: Icon(
                        MyApp.of(context)?.isDark ?? false
                            ? Icons.dark_mode
                            : Icons.light_mode,
                      ),
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButton<String>(
                  value: Localizations.localeOf(context).languageCode,
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('En')),
                    DropdownMenuItem(value: 'ar', child: Text('Ar')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      MyApp.of(context)?.changeLanguage(value);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                      color: const Color(0xFFC8D5CF),
                      borderRadius: BorderRadius.circular(14)),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      icon: const Icon(Icons.search, color: Color(0xFF517371)),
                      hintText: localize.translate('home_search_products'),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Categories
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(localize.translate('home_categories'),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3B4A42))),
                    Row(
                      children: [
                        IconButton(
                            onPressed: () => _scrollCategories(-150),
                            icon: const Icon(Icons.arrow_back_ios)),
                        IconButton(
                            onPressed: () => _scrollCategories(150),
                            icon: const Icon(Icons.arrow_forward_ios)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 8),

                // Category List
                SizedBox(
                  height: 110,
                  child: ListView.builder(
                    controller: _catScrollController,
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, idx) {
                      final cat = _categories[idx];
                      final isSelected = idx == _selectedCategoryIndex;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategoryIndex = idx;
                          });
                        },
                        child: Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF5F8176)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 6)
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 48,
                                width: 48,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(
                                    cat["image"]!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                localize.translate('category_${cat["name"]}'),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF3B4A42),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Products Section
                BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, state) {
                    if (state is HomeLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is HomeError) {
                      return Center(
                          child: Text(
                              '${localize.translate('home_error')}: ${state.message}'));
                    } else if (state is HomeLoaded) {
                      final allProducts = state.products;

                      // Category Filter
                      final visibleCategoryProducts = allProducts
                          .where((p) =>
                      p.category ==
                          _categories[_selectedCategoryIndex]['name'])
                          .toList();

                      // Search Filter
                      final query = _searchController.text.toLowerCase();
                      final filtered = visibleCategoryProducts
                          .where((p) => p.name.toLowerCase().contains(query))
                          .toList();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Popular Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(localize.translate('home_popular_products'),
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF3B4A42))),
                              Row(
                                children: [
                                  IconButton(
                                      onPressed: () => _scrollPopular(-150),
                                      icon: const Icon(Icons.arrow_back_ios)),
                                  IconButton(
                                      onPressed: () => _scrollPopular(150),
                                      icon: const Icon(Icons.arrow_forward_ios)),
                                ],
                              )
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Popular Products Scroll

                          SizedBox(
                            height: 240,
                            child: ListView.builder(
                              controller: _popularScrollController,
                              scrollDirection: Axis.horizontal,
                              itemCount: allProducts.length,
                              itemBuilder: (context, index) {
                                final p = allProducts[index];
                                final isDark = MyApp.of(context)?.isDark ?? false;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: GestureDetector(
                                    onTap: () => _openDetails(p),
                                    child: Stack(
                                      children: [
                                        Container(
                                          width: 170,
                                          decoration: BoxDecoration(
                                            color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                  color: Colors.black.withOpacity(0.03),
                                                  blurRadius: 6)
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              ClipRRect(
                                                borderRadius: const BorderRadius.vertical(
                                                    top: Radius.circular(16)),
                                                child: CachedNetworkImage(
                                                  imageUrl: p.image,
                                                  height: 140,
                                                  width: 170,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                                child: Text(
                                                  p.name,
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                    color: isDark ? Colors.white : const Color(0xFF3B4A42),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                                child: Text(
                                                  "\$${p.price}",
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: isDark ? Colors.white : const Color(0xFF517371),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: BlocBuilder<FavoriteCubit, List<ProductModel>>(
                                            builder: (context, favorites) {
                                              final isFav = favorites.any((item) => item.id == p.id);
                                              return InkWell(
                                                onTap: () {
                                                  context.read<FavoriteCubit>().toggleFavorite(p);
                                                },
                                                child: CircleAvatar(
                                                  radius: 16,
                                                  backgroundColor: Colors.white,
                                                  child: Icon(
                                                    isFav ? Icons.favorite : Icons.favorite_border,
                                                    color: isFav ? Colors.red : Colors.black54,
                                                    size: 18,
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
                              },
                            ),
                          ),


                          const SizedBox(height: 20),

                          // Selected Category Title
                          Text(
                              localize.translate(
                                  'category_${_categories[_selectedCategoryIndex]['name']}'),
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF3B4A42))),
                          const SizedBox(height: 12),

                          // Vertical Product List (Filtered)
                          Column(
                            children: filtered.map((p) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: GestureDetector(
                                  onTap: () => _openDetails(p),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                            color:
                                            Colors.black.withOpacity(0.02),
                                            blurRadius: 6)
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 70,
                                          height: 70,
                                          child: ClipRRect(
                                            borderRadius:
                                            BorderRadius.circular(8),
                                            child: CachedNetworkImage(
                                              imageUrl: p.image,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Text(p.name,
                                                  style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                      FontWeight.w600,
                                                      color:
                                                      Color(0xFF517371))),
                                              const SizedBox(height: 6),
                                              Text(p.description,
                                                  style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.black54)),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                          children: [
                                            Text("\$${p.price}",
                                                style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF517371))),
                                            const SizedBox(height: 8),
                                            BlocBuilder<FavoriteCubit,
                                                List<ProductModel>>(
                                              builder: (context, favorites) {
                                                final isFav = favorites
                                                    .any((item) => item.id == p.id);
                                                return InkWell(
                                                  onTap: () {
                                                    context
                                                        .read<FavoriteCubit>()
                                                        .toggleFavorite(p);
                                                  },
                                                  child: Icon(
                                                    isFav
                                                        ? Icons.favorite
                                                        : Icons.favorite_border,
                                                    color: isFav
                                                        ? Colors.red
                                                        : Colors.black45,
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    }
                    return const SizedBox();
                  },
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
