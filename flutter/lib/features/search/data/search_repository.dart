import '../../../core/network/api_exception.dart';
import '../models/search_results.dart';
import 'search_api.dart';

/// The search bar over [SearchApi]. Throws only [ApiException].
class SearchRepository {
  SearchRepository(this._api);

  final SearchApi _api;

  Future<SearchResults> search(String query) async {
    try {
      return (await _api.search(query)).data;
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
