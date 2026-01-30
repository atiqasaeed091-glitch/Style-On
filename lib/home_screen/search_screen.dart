import 'package:flutter/material.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/home_screen/widgets/barbershop_card.dart';
import 'package:myapp/home_screen/widgets/service_card.dart';

enum SearchFilter { salons, services, priceLowToHigh, priceHighToLow }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final SalonService _salonService = SalonService();
  
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  bool _hasSearched = false;
  SearchFilter _selectedFilter = SearchFilter.services; // Changed default to services

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _hasSearched = true;
    });

    try {
      List<Map<String, dynamic>> results;
      
      // Search services for Services filter, salons for others
      if (_selectedFilter == SearchFilter.services) {
        // Search for services across all salons
        results = await _salonService.searchServices(query.trim());
      } else {
        // Search for salons (for Salons filter and price filters)
        results = await _salonService.searchSalons(query.trim());
      }
      
      if (mounted) {
        setState(() {
          _searchResults = results;
          _applyFilter();
          _isSearching = false;
        });
      }
    } catch (e) {
      print('Error searching: $e');
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  void _applyFilter() {
    switch (_selectedFilter) {
      case SearchFilter.priceLowToHigh:
        _searchResults.sort((a, b) {
          // Assuming salons have a minimum price for services
          final priceA = (a['min_price'] as num?)?.toInt() ?? 0;
          final priceB = (b['min_price'] as num?)?.toInt() ?? 0;
          return priceA.compareTo(priceB);
        });
        break;
      case SearchFilter.priceHighToLow:
        _searchResults.sort((a, b) {
          final priceA = (a['min_price'] as num?)?.toInt() ?? 0;
          final priceB = (b['min_price'] as num?)?.toInt() ?? 0;
          return priceB.compareTo(priceA);
        });
        break;
      case SearchFilter.salons:
      case SearchFilter.services:
        // Keep default ordering for now
        break;
    }
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Filter Results',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildFilterOption(
                icon: Icons.business,
                title: 'Salons',
                subtitle: 'Show salons only',
                filter: SearchFilter.salons,
              ),
              _buildFilterOption(
                icon: Icons.content_cut,
                title: 'Services',
                subtitle: 'Show services only',
                filter: SearchFilter.services,
              ),
              _buildFilterOption(
                icon: Icons.arrow_upward,
                title: 'Price: Low to High',
                subtitle: 'Sort by lowest price',
                filter: SearchFilter.priceLowToHigh,
              ),
              _buildFilterOption(
                icon: Icons.arrow_downward,
                title: 'Price: High to Low',
                subtitle: 'Sort by highest price',
                filter: SearchFilter.priceHighToLow,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required SearchFilter filter,
  }) {
    final isSelected = _selectedFilter == filter;
    
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        final previousFilter = _selectedFilter;
        setState(() {
          _selectedFilter = filter;
        });
        
        // If switching between Services and Salons/Price filters, re-search
        final needsResearch = (previousFilter == SearchFilter.services && filter != SearchFilter.services) ||
                              (previousFilter != SearchFilter.services && filter == SearchFilter.services);
        
        if (needsResearch && _searchController.text.isNotEmpty) {
          _performSearch(_searchController.text);
        } else {
          setState(() {
            _applyFilter();
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        color: isSelected ? const Color(0xFFB8296D).withOpacity(0.1) : Colors.transparent,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFB8296D) : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey.shade600,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? const Color(0xFFB8296D) : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFFB8296D),
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  String _getFilterLabel() {
    switch (_selectedFilter) {
      case SearchFilter.salons:
        return 'Salons';
      case SearchFilter.services:
        return 'Services';
      case SearchFilter.priceLowToHigh:
        return 'Price: Low to High';
      case SearchFilter.priceHighToLow:
        return 'Price: High to Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search salon or service...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey),
          ),
          onChanged: (value) {
            // Debounce search - wait for user to stop typing
            Future.delayed(const Duration(milliseconds: 500), () {
              if (_searchController.text == value) {
                _performSearch(value);
              }
            });
          },
          onSubmitted: _performSearch,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.grey),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchResults = [];
                  _hasSearched = false;
                });
              },
            ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.filter_list, color: Colors.black),
                if (_selectedFilter != SearchFilter.services)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Color(0xFFB8296D),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 8,
                        minHeight: 8,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showFilterOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_hasSearched && _searchResults.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.grey.shade50,
              child: Row(
                children: [
                  Text(
                    '${_searchResults.length} results',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB8296D).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFB8296D).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.filter_list,
                          size: 14,
                          color: const Color(0xFFB8296D),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getFilterLabel(),
                          style: const TextStyle(
                            color: Color(0xFFB8296D),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isSearching) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF8B3A62),
        ),
      );
    }

    if (!_hasSearched) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Search for salons',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Search by salon name or service type',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[400],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No salons found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Try searching with different keywords',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[400],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final item = _searchResults[index];
        
        // Show ServiceCard for services, BarbershopCard for salons
        if (_selectedFilter == SearchFilter.services) {
          return ServiceCard(service: item);
        } else {
          return BarbershopCard(
            salonId: item['id'],
            name: (item['tagline'] != null && item['tagline'].toString().isNotEmpty) 
                ? item['tagline'] 
                : (item['name'] ?? 'Unknown Salon'),
            location: item['address'] ?? item['city'] ?? 'Unknown Location',
            rating: (item['average_rating'] as num?)?.toDouble() ?? 0.0,
            imagePath: item['salon_image_url'] ?? 'assets/images/saloon-logo.png',
            atHome: item['offers_home_service'] ?? false,
            salonDetails: item,
          );
        }
      },
    );
  }
}
