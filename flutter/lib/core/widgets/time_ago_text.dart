import 'dart:async';

import 'package:flutter/widgets.dart';

import '../utils/time_ago.dart';

/// [timeAgo] text that keeps itself current (re-renders every 30 s).
/// [builder] wraps the relative string, e.g. `(ago) => 'Last seen $ago'`.
class TimeAgoText extends StatefulWidget {
  const TimeAgoText(
    this.at, {
    super.key,
    this.builder,
    this.style,
    this.overflow = TextOverflow.ellipsis,
  });

  final DateTime at;
  final String Function(String ago)? builder;
  final TextStyle? style;
  final TextOverflow overflow;

  @override
  State<TimeAgoText> createState() => _TimeAgoTextState();
}

class _TimeAgoTextState extends State<TimeAgoText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ago = timeAgo(widget.at);
    return Text(
      widget.builder?.call(ago) ?? ago,
      style: widget.style,
      overflow: widget.overflow,
      maxLines: 1,
    );
  }
}
