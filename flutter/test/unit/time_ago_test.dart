import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/utils/time_ago.dart';

void main() {
  final now = DateTime(2026, 12, 22, 12);

  test('relative buckets', () {
    String ago(Duration d) => timeAgo(now.subtract(d), now: now);
    expect(ago(const Duration(seconds: 20)), 'just now');
    expect(ago(const Duration(minutes: 5)), '5 min ago');
    expect(ago(const Duration(hours: 3)), '3 h ago');
    expect(ago(const Duration(days: 1)), 'yesterday');
    expect(ago(const Duration(days: 4)), '4 days ago');
    expect(timeAgo(DateTime(2026, 3, 3), now: now), 'Mar 3, 2026');
  });
}
