import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/di/injection.dart';
import '../data/search_repository.dart';
import '../models/search_results.dart';

part 'search_controllers.g.dart';

@Riverpod(keepAlive: true)
SearchRepository searchRepository(Ref ref) => getIt<SearchRepository>();

/// What [query] finds (already trimmed, not blank).
@riverpod
Future<SearchResults> searchResults(Ref ref, String query) =>
    ref.watch(searchRepositoryProvider).search(query);
