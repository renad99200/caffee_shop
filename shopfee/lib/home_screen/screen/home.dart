import 'package:flutter/material.dart';
import 'package:shopfee/home_screen/models/home_data.dart';
import 'package:shopfee/home_screen/screen/account.dart';
import 'package:shopfee/home_screen/screen/history.dart';
import 'package:shopfee/home_screen/screen/item_detail.dart';
import 'package:shopfee/home_screen/widget/cart_bar.dart';
import 'package:shopfee/home_screen/widget/filter_chip.dart';
import 'package:shopfee/home_screen/widget/notification.dart';
import 'package:shopfee/home_screen/models/cart_state.dart';


class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentBanner = 0;
  int _selectedTab = 0;
  int _selectedNav = 0;
  bool _isSearching = false;
  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  List<MenuItem> _searchResults = [];

  final List<MenuItem> _allItems = [
    ...coffeeItems,
    ...nonCoffeeItems,
    ...pastryItems,
  ];

  final List<String> tabs = ['Coffee', 'Non Coffee', 'Pastry'];

  // Raw items per tab (source of truth)
  List<MenuItem> get _rawItems {
    switch (_selectedTab) {
      case 0: return coffeeItems;
      case 1: return nonCoffeeItems;
      case 2: return pastryItems;
      default: return coffeeItems;
    }
  }

  // Filtered/sorted items (updated by FilterChipsWidget)
  List<MenuItem> _displayedItems = [];

  @override
  void initState() {
    super.initState();
    _displayedItems = List.from(coffeeItems);
    CartState().addListener(_onCartChanged);

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return false;
      if (_isSearching) return true; // skip animation when searching
      if (!_pageController.hasClients) return true; // not attached yet
      final next = (_currentBanner + 1) % banners.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      return true;
    });
  }

  void _onCartChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    CartState().removeListener(_onCartChanged);
    _pageController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() {
      _searchResults = _allItems
          .where((item) =>
              item.name.toLowerCase().contains(query.toLowerCase()) ||
              item.description.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _openSearch() {
    setState(() {
      _isSearching = true;
      _searchResults = [];
    });
    Future.delayed(const Duration(milliseconds: 50), () {
      _searchFocus.requestFocus();
    });
  }

  void _closeSearch() {
    _searchController.clear();
    _searchFocus.unfocus();
    setState(() {
      _isSearching = false;
      _searchResults = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFEFEFE),
      body: IndexedStack(
        index: _selectedNav,
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: _isSearching
                      ? _buildSearchResults()
                      : SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 30),
                              _buildCarousel(),
                              const SizedBox(height: 8),
                              _buildDots(),
                              const SizedBox(height: 16),
                              _buildTabs(),
                              const SizedBox(height: 12),
                              FilterChipsWidget(
                                items: _rawItems,
                                onFiltered: (filtered) =>
                                    setState(() => _displayedItems = filtered),
                              ),
                              const SizedBox(height: 12),
                              _buildMenuList(),
                              const SizedBox(height: 80),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          const History(reviewText: '', rating: 0),          const Account(),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CartBarWidget(),
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _isSearching ? null : _openSearch,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _isSearching
                        ? const Color(0xFF5D4037)
                        : const Color(0xffD7CCC8),
                    width: _isSearching ? 1.5 : 1,
                  ),
                  color: const Color(0xFFFEFEFE),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Icon(
                      Icons.search,
                      color: _isSearching
                          ? const Color(0xFF5D4037)
                          : const Color(0xFFCACACA),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _isSearching
                          ? TextField(
                              controller: _searchController,
                              focusNode: _searchFocus,
                              onChanged: _onSearch,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'What would you like to drink today?',
                                hintStyle: TextStyle(
                                    color: Color(0xFFCACACA), fontSize: 12),
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              style: const TextStyle(
                                  fontSize: 13, color: Color(0xFF3C3C3C)),
                            )
                          : const Text(
                              'What would you like to drink today?',
                              style: TextStyle(
                                  color: Color(0xFFCACACA), fontSize: 12),
                            ),
                    ),
                    if (_isSearching && _searchController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          _onSearch('');
                        },
                        child: const Padding(
                          padding: EdgeInsets.only(right: 10),
                          child: Icon(Icons.close,
                              size: 16, color: Color(0xFFAAAAAA)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _isSearching
              ? GestureDetector(
                  onTap: _closeSearch,
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF5D4037),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : const NotificationWidget(),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_searchController.text.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.coffee_outlined,
                size: 48, color: Colors.brown.shade100),
            const SizedBox(height: 12),
            const Text(
              'Search for your favorite drink',
              style: TextStyle(color: Color(0xFFAAAAAA), fontSize: 13),
            ),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 48, color: Colors.brown.shade100),
            const SizedBox(height: 12),
            Text(
              'No results for "${_searchController.text}"',
              style:
                  const TextStyle(color: Color(0xFFAAAAAA), fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _searchResults.length,
      separatorBuilder: (_, __) =>
          const Divider(color: Color(0xFFF0EAE4), height: 1),
      itemBuilder: (_, i) {
        final item = _searchResults[i];
        return GestureDetector(
          onTap: () {
            _closeSearch();
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ItemDetailScreen(item: item)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFF56483C).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.asset(
                      item.image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.coffee,
                          size: 24,
                          color: Color(0xFF8B5E3C)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF555555),
                          )),
                      const SizedBox(height: 4),
                      Text(item.description,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF999999)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star,
                              size: 12, color: Color(0xFFF5A623)),
                          const SizedBox(width: 3),
                          Text(item.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                  fontSize: 11, color: Color(0xFF777777))),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(item.price,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3C3C3C),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCarousel() {
    return SizedBox(
      height: 137,
      child: PageView.builder(
        controller: _pageController,
        itemCount: banners.length,
        onPageChanged: (i) => setState(() => _currentBanner = i),
        itemBuilder: (_, i) => _buildBannerItem(banners[i]),
      ),
    );
  }

  Widget _buildBannerItem(BannerData data) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          data.image,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFFF5ECD8),
            child: const Center(
              child: Icon(Icons.image_not_supported,
                  size: 40, color: Color(0xFF8B5E3C)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(banners.length, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == _currentBanner ? 16 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: i == _currentBanner
                ? const Color(0xFF8B6914)
                : const Color(0xFFD0C4B8),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isActive = i == _selectedTab;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedTab = i;
                _displayedItems = List.from(_rawItems);
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Column(
                children: [
                  Text(
                    tabs[i],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          isActive ? FontWeight.w700 : FontWeight.w400,
                      color: isActive
                          ? const Color(0xFF5D4037)
                          : const Color(0xFFCACACA),
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 2,
                    width: isActive ? 100 : 0,
                    decoration: BoxDecoration(
                      color: const Color(0xFF5D4037),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMenuList() {
    if (_displayedItems.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.coffee_outlined, size: 44, color: Color(0xFFDDD5CC)),
              SizedBox(height: 10),
              Text(
                'No items match your filter',
                style: TextStyle(color: Color(0xFFAAAAAA), fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _displayedItems.length,
      separatorBuilder: (_, __) => const SizedBox.shrink(),
      itemBuilder: (_, i) => _buildMenuItem(_displayedItems[i]),
    );
  }

  Widget _buildMenuItem(MenuItem item) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ItemDetailScreen(item: item),
        ),
      ),
      child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 66,
            height: 69,
            decoration: BoxDecoration(
              color: const Color(0xFF56483C).withOpacity(0.05),
              borderRadius: BorderRadius.circular(50),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: Image.asset(
                item.image,
                width: 66,
                height: 69,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.coffee,
                  size: 28,
                  color: Color(0xFF8B5E3C),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF555555),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star,
                        size: 13, color: Color(0xFFF5A623)),
                    const SizedBox(width: 3),
                    Text(
                      item.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF777777),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            item.price,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF3C3C3C),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.home_outlined, 'activeIcon': Icons.home, 'label': 'Home'},
      {
        'icon': Icons.receipt_long_outlined,
        'activeIcon': Icons.receipt_long,
        'label': 'History',
      },
      {
        'icon': Icons.person_outline,
        'activeIcon': Icons.person,
        'label': 'Account',
      },
    ];

    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final isActive = i == _selectedNav;
          return GestureDetector(
            onTap: () => setState(() => _selectedNav = i),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isActive
                      ? items[i]['activeIcon'] as IconData
                      : items[i]['icon'] as IconData,
                  size: 24,
                  color: isActive
                      ? const Color(0xFF5C3317)
                      : const Color(0xFFAAAAAA),
                ),
                const SizedBox(height: 2),
                Text(
                  items[i]['label'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    color: isActive
                        ? const Color(0xFF5C3317)
                        : const Color(0xFFAAAAAA),
                    fontWeight:
                        isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}