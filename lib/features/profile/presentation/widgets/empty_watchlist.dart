import 'package:flutter/material.dart';
import 'package:movies/core/theme/app_colors.dart';

class EmptyWatchlist extends StatelessWidget {
  final String? label;

  const EmptyWatchlist({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: label,
        child: const Icon(
          Icons.movie_filter,
          size: 76,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
