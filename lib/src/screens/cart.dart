// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/main.dart';
import 'package:popseat/menu.dart';
import 'package:popseat/order_server.dart';
import 'package:popseat/settings.dart';
import 'package:popseat/src/shared/message.dart';
import 'package:popseat/src/shared/product_card.dart';
import 'package:popseat/src/shared/quantity_picker.dart';
import 'package:popseat/src/shared/styles.dart';

/// Lists the chosen products and places the order.
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool _sending = false;

  Future<void> _checkout() async {
    if (settings.server.isEmpty) {
      showMessage(context, 'Add an order server in Settings first.');
      return;
    }
    setState(() => _sending = true);
    final total = await OrderServer(settings.server)
        .placeOrder(seatNumber, cart.items, key: cart.orderKey(seatNumber));
    // Before the mounted check: the order counts even if this page was closed
    if (total != null) cart.clear();
    if (!mounted) return;
    setState(() => _sending = false);
    if (total == null) {
      // The order may have arrived even though the reply did not
      showMessage(
        context,
        'Your order was not confirmed. Try again: it will not be placed twice.',
      );
      return;
    }
    showMessage(context, 'Order placed: ${menu.value.formatPrice(total)}');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart', style: titleStyle)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: cart,
          builder: (context, child) => cart.isEmpty
              ? const Center(child: Text('Your cart is empty.', style: h6))
              : Column(
                  children: <Widget>[
                    Expanded(
                      child: ListView.separated(
                        itemCount: cart.items.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) =>
                            _CartRow(cart.items[index]),
                      ),
                    ),
                    _checkoutBar(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _checkoutBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      // Puts the button on a separate line when the text is large
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 8,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Total', style: h6),
              Text(menu.value.formatPrice(cart.total), style: h3),
            ],
          ),
          FilledButton(
            onPressed: _sending ? null : _checkout,
            child: Text(_sending ? 'Sending…' : 'Checkout'),
          ),
        ],
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow(this.item);

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: <Widget>[
          ProductImage(product, size: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: foodNameText),
                Text(menu.value.formatPrice(item.subtotal), style: priceText),
                QuantityPicker(
                  quantity: item.quantity,
                  onChanged: (quantity) => cart.setQuantity(product, quantity),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove ${product.name}',
            onPressed: () => cart.setQuantity(product, 0),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
