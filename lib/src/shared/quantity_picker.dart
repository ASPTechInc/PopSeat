// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/src/shared/styles.dart';

/// Minus and plus buttons around a quantity.
///
/// Stops at 1: the cart has a separate button to remove a product.
class QuantityPicker extends StatelessWidget {
  const QuantityPicker({
    required this.quantity,
    required this.onChanged,
    super.key,
  });

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: 'Decrease',
          onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 44,
          child: Text('$quantity', style: h4, textAlign: TextAlign.center),
        ),
        IconButton.outlined(
          tooltip: 'Increase',
          onPressed: quantity < maxQuantity
              ? () => onChanged(quantity + 1)
              : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
