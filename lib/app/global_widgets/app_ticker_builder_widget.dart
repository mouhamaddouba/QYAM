import 'dart:async';

import 'package:flutter/material.dart';

/// Rebuilds its child every [interval], for things that depend on the clock
/// (the class happening now, minutes left...).
class AppTickerBuilderWidget extends StatefulWidget {
  final Duration interval;
  final Widget Function(BuildContext context, DateTime now) builder;

  const AppTickerBuilderWidget({
    Key? key,
    required this.builder,
    this.interval = const Duration(seconds: 30),
  }) : super(
          key: key,
        );

  @override
  State<AppTickerBuilderWidget> createState() => _AppTickerBuilderWidgetState();
}

class _AppTickerBuilderWidgetState extends State<AppTickerBuilderWidget> {
  late final Timer _timer = Timer.periodic(
    widget.interval,
    (_) {
      if (mounted) {
        setState(() {});
      }
    },
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      context,
      DateTime.now(),
    );
  }
}
