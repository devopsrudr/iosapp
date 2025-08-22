// Pagination Helper Class
// Handles pagination logic for lists and API calls

class PaginationHelper<T> {
  final int itemsPerPage;
  final Future<List<T>> Function(int page, int limit) fetchData;
  
  List<T> _items = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  String _error = '';

  PaginationHelper({
    this.itemsPerPage = 10,
    required this.fetchData,
  });

  // Getters
  List<T> get items => _items;
  int get currentPage => _currentPage;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String get error => _error;
  bool get isEmpty => _items.isEmpty && !_isLoading;

  // Load first page
  Future<void> loadFirstPage() async {
    _currentPage = 1;
    _items.clear();
    _hasMore = true;
    _error = '';
    await _loadPage();
  }

  // Load next page
  Future<void> loadNextPage() async {
    if (_isLoading || !_hasMore) return;
    _currentPage++;
    await _loadPage();
  }

  // Refresh data
  Future<void> refresh() async {
    await loadFirstPage();
  }

  // Private method to load a page
  Future<void> _loadPage() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = '';

    try {
      final newItems = await fetchData(_currentPage, itemsPerPage);
      
      if (newItems.isEmpty) {
        _hasMore = false;
      } else {
        if (_currentPage == 1) {
          _items = newItems;
        } else {
          _items.addAll(newItems);
        }
        
        // If we received fewer items than requested, we've reached the end
        if (newItems.length < itemsPerPage) {
          _hasMore = false;
        }
      }
    } catch (e) {
      _error = e.toString();
      if (_currentPage > 1) {
        _currentPage--; // Revert page if it failed
      }
    } finally {
      _isLoading = false;
    }
  }

  // Reset pagination
  void reset() {
    _items.clear();
    _currentPage = 1;
    _hasMore = true;
    _isLoading = false;
    _error = '';
  }
}
