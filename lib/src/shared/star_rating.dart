// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:material_ui/material_ui.dart';

/// A row of tappable stars showing a rating from 1 to [starCount].
class StarRating extends StatelessWidget {
  const StarRating({
    required this.rating,
    required this.onChanged,
    super.key,
    this.starCount = 5,
  });

  final int rating;
  final int starCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= starCount; star++)
          IconButton(
            onPressed: () => onChanged(star),
            tooltip: 'Rate $star out of $starCount',
            icon: Icon(
              star <= rating ? Icons.star : Icons.star_border,
              color: Colors.orange,
              size: 27,
            ),
          ),
      ],
    );
  }
}
