import 'dart:async';

import 'package:flutter/widgets.dart';

class Countdown extends StatefulWidget {
  const new({
    required this.seconds,
    required this.builder,
    this.onElapsed,
    super.key,
  });

  final int seconds;
  final VoidCallback? onElapsed;
  final Widget Function(BuildContext context, int secondsLeft) builder;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  late final Timer _timer;
  late int _secondsLeft = widget.seconds;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) {
        timer.cancel();
        widget.onElapsed?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _secondsLeft);
}
