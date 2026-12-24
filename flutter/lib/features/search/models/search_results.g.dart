// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_results.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonHit _$PersonHitFromJson(Map<String, dynamic> json) => PersonHit(
  person: Person.fromJson(json['person'] as Map<String, dynamic>),
  canMessage: json['canMessage'] as bool,
);

SearchResults _$SearchResultsFromJson(Map<String, dynamic> json) =>
    SearchResults(
      tasks:
          (json['tasks'] as List<dynamic>?)
              ?.map((e) => Task.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      projects:
          (json['projects'] as List<dynamic>?)
              ?.map((e) => ProjectSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      people:
          (json['people'] as List<dynamic>?)
              ?.map((e) => PersonHit.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      meetings:
          (json['meetings'] as List<dynamic>?)
              ?.map((e) => Meeting.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
