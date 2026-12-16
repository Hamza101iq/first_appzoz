import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/widgets/product_card.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class ProductListScreen extends StatefulWidget {
  final int? categoryId;
  final String? categoryName;
  final String? initialSearch;

  const ProductListScreen({
    super.key,
    this.categoryId,
    this.categoryName,
    this.initialSearch,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  final List<Product> _products = [];
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;
  String? _search;
  String _sortBy = 'CreatedAt';
  String _sortOrder = 'Desc';

  @override
  void initState() {
    super.initState();
    _search = widget.initialSearch;
    _searchController.text = widget.initialSearch ?? '';
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _page = 1;
      _hasMore = true;
      _products.clear();
      _error = null;
    });
    await _loadPage(1);
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    await _loadPage(_page + 1);
  }

  Future<void> _loadPage(int page) async {
    setState(() => _loading = true);
    try {
      final result = await ProductService.fetchProducts(
        search: _search,
        categoryId: widget.categoryId,
        pageNumber: page,
        limit: 20,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
      );
      if (!mounted) return;
      setState(() {
        _page = page;
        _products.addAll(result.items);
        _hasMore = result.hasMore;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _applySort(String sortBy, String sortOrder) {
    setState(() {
      _sortBy = sortBy;
      _sortOrder = sortOrder;
    });
    _loadFirstPage();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.categoryName ?? 'Products';
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              final parts = value.split('|');
              _applySort(parts[0], parts[1]);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'CreatedAt|Desc', child: Text('Newest first')),
              PopupMenuItem(value: 'Price|Asc', child: Text('Price: low to high')),
              PopupMenuItem(value: 'Price|Desc', child: Text('Price: high to low')),
              PopupMenuItem(value: 'Name|Asc', child: Text('Name: A to Z')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = null);
                          _loadFirstPage();
                        },
                      ),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (value) {
                setState(() => _search = value.trim().isEmpty ? null : value.trim());
                _loadFirstPage();
              },
            ),
          ),
          if (_loading && _products.isNotEmpty)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 40, color: AppColors.textSecondary),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _loadFirstPage,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_products.isEmpty) {
      return const Center(child: Text('No products found'));
    }

    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(12),
        physics: const AlwaysScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.68,
        ),
        itemCount: _products.length,
        itemBuilder: (context, index) => ProductCard(product: _products[index]),
      ),
    );
  }
}
