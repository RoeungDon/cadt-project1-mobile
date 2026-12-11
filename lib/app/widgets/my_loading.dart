import 'package:material_ui/material_ui.dart';

class MyLoading extends StatelessWidget {
  const MyLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: CircularProgressIndicator(),
    ),
  );
}

/// Grey cover with a spinner while something is being sent (no double taps)
class MyLoadingCover extends StatelessWidget {
  const MyLoadingCover({super.key});

  @override
  Widget build(BuildContext context) => const Positioned.fill(
    child: Material(
      color: Colors.black38,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
}
