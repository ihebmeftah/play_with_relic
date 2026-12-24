// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reports_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(reportsRepository)
final reportsRepositoryProvider = ReportsRepositoryProvider._();

final class ReportsRepositoryProvider
    extends
        $FunctionalProvider<
          ReportsRepository,
          ReportsRepository,
          ReportsRepository
        >
    with $Provider<ReportsRepository> {
  ReportsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportsRepositoryHash();

  @$internal
  @override
  $ProviderElement<ReportsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReportsRepository create(Ref ref) {
    return reportsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReportsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReportsRepository>(value),
    );
  }
}

String _$reportsRepositoryHash() => r'4d62ec0e2d75dd1146c91e179386802488911521';

/// A report's content, for the screen.

@ProviderFor(reportPreview)
final reportPreviewProvider = ReportPreviewFamily._();

/// A report's content, for the screen.

final class ReportPreviewProvider
    extends $FunctionalProvider<AsyncValue<Report>, Report, FutureOr<Report>>
    with $FutureModifier<Report>, $FutureProvider<Report> {
  /// A report's content, for the screen.
  ReportPreviewProvider._({
    required ReportPreviewFamily super.from,
    required ReportQuery super.argument,
  }) : super(
         retry: null,
         name: r'reportPreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reportPreviewHash();

  @override
  String toString() {
    return r'reportPreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Report> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Report> create(Ref ref) {
    final argument = this.argument as ReportQuery;
    return reportPreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReportPreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reportPreviewHash() => r'3149b11b8499358faae54216a9bff6ea4c3862c1';

/// A report's content, for the screen.

final class ReportPreviewFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Report>, ReportQuery> {
  ReportPreviewFamily._()
    : super(
        retry: null,
        name: r'reportPreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A report's content, for the screen.

  ReportPreviewProvider call(ReportQuery query) =>
      ReportPreviewProvider._(argument: query, from: this);

  @override
  String toString() => r'reportPreviewProvider';
}

/// Downloads reports; state = the formats in progress.

@ProviderFor(ReportDownloads)
final reportDownloadsProvider = ReportDownloadsProvider._();

/// Downloads reports; state = the formats in progress.
final class ReportDownloadsProvider
    extends $NotifierProvider<ReportDownloads, Set<ReportFormat>> {
  /// Downloads reports; state = the formats in progress.
  ReportDownloadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportDownloadsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportDownloadsHash();

  @$internal
  @override
  ReportDownloads create() => ReportDownloads();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<ReportFormat> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<ReportFormat>>(value),
    );
  }
}

String _$reportDownloadsHash() => r'6625206025d10dec6e1b1c81fccbf5b4e9a82b85';

/// Downloads reports; state = the formats in progress.

abstract class _$ReportDownloads extends $Notifier<Set<ReportFormat>> {
  Set<ReportFormat> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<ReportFormat>, Set<ReportFormat>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<ReportFormat>, Set<ReportFormat>>,
              Set<ReportFormat>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
