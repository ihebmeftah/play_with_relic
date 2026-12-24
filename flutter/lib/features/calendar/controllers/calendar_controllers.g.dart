// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(calendarRepository)
final calendarRepositoryProvider = CalendarRepositoryProvider._();

final class CalendarRepositoryProvider
    extends
        $FunctionalProvider<
          CalendarRepository,
          CalendarRepository,
          CalendarRepository
        >
    with $Provider<CalendarRepository> {
  CalendarRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calendarRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calendarRepositoryHash();

  @$internal
  @override
  $ProviderElement<CalendarRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CalendarRepository create(Ref ref) {
    return calendarRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalendarRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalendarRepository>(value),
    );
  }
}

String _$calendarRepositoryHash() =>
    r'54d57201b114c6bd607f22dbd01848c4bb9a9e0f';

/// The six weeks around [month] (its first day). Invalidate after a change
/// to a task or project made from the calendar.

@ProviderFor(calendarMonth)
final calendarMonthProvider = CalendarMonthFamily._();

/// The six weeks around [month] (its first day). Invalidate after a change
/// to a task or project made from the calendar.

final class CalendarMonthProvider
    extends
        $FunctionalProvider<
          AsyncValue<CalendarData>,
          CalendarData,
          FutureOr<CalendarData>
        >
    with $FutureModifier<CalendarData>, $FutureProvider<CalendarData> {
  /// The six weeks around [month] (its first day). Invalidate after a change
  /// to a task or project made from the calendar.
  CalendarMonthProvider._({
    required CalendarMonthFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'calendarMonthProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$calendarMonthHash();

  @override
  String toString() {
    return r'calendarMonthProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<CalendarData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CalendarData> create(Ref ref) {
    final argument = this.argument as DateTime;
    return calendarMonth(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CalendarMonthProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calendarMonthHash() => r'1254e5a061618cf73af236ff24f64592d661b089';

/// The six weeks around [month] (its first day). Invalidate after a change
/// to a task or project made from the calendar.

final class CalendarMonthFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<CalendarData>, DateTime> {
  CalendarMonthFamily._()
    : super(
        retry: null,
        name: r'calendarMonthProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The six weeks around [month] (its first day). Invalidate after a change
  /// to a task or project made from the calendar.

  CalendarMonthProvider call(DateTime month) =>
      CalendarMonthProvider._(argument: month, from: this);

  @override
  String toString() => r'calendarMonthProvider';
}

/// Who can be invited to a meeting.

@ProviderFor(meetingPeople)
final meetingPeopleProvider = MeetingPeopleProvider._();

/// Who can be invited to a meeting.

final class MeetingPeopleProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Person>>,
          List<Person>,
          FutureOr<List<Person>>
        >
    with $FutureModifier<List<Person>>, $FutureProvider<List<Person>> {
  /// Who can be invited to a meeting.
  MeetingPeopleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'meetingPeopleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$meetingPeopleHash();

  @$internal
  @override
  $FutureProviderElement<List<Person>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Person>> create(Ref ref) {
    return meetingPeople(ref);
  }
}

String _$meetingPeopleHash() => r'e2bd793df7acc900d7d78ec21bf8c8998cbcee27';

/// Saves and deletes meetings, then refreshes the calendar. Each returns
/// `null` on success, or the error to show. Views must `ref.watch` it.

@ProviderFor(MeetingController)
final meetingControllerProvider = MeetingControllerProvider._();

/// Saves and deletes meetings, then refreshes the calendar. Each returns
/// `null` on success, or the error to show. Views must `ref.watch` it.
final class MeetingControllerProvider
    extends $AsyncNotifierProvider<MeetingController, void> {
  /// Saves and deletes meetings, then refreshes the calendar. Each returns
  /// `null` on success, or the error to show. Views must `ref.watch` it.
  MeetingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'meetingControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$meetingControllerHash();

  @$internal
  @override
  MeetingController create() => MeetingController();
}

String _$meetingControllerHash() => r'921eee3ce26b5d3f6d56bdcc68cb9a254667a7d3';

/// Saves and deletes meetings, then refreshes the calendar. Each returns
/// `null` on success, or the error to show. Views must `ref.watch` it.

abstract class _$MeetingController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
