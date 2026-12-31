// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/menu.dart';
import 'package:popseat/src/shared/product_card.dart';
import 'package:popseat/src/shared/styles.dart';

/// Finds products by name in every tab of the menu.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = menu.value.search(_query);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (query) => setState(() => _query = query),
          decoration: const InputDecoration(
            hintText: 'Search the menu',
            border: InputBorder.none,
          ),
        ),
      ),
      body: _query.trim().isNotEmpty && results.isEmpty
          ? const Center(child: Text('Nothing found.', style: h6))
          : ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, index) {
                final product = results[index];
                return ListTile(
                  leading: ProductImage(product, size: 40),
                  title: Text(product.name),
                  trailing: Text(menu.value.formatPrice(product.price)),
                  onTap: () => openProduct(context, product),
                );
              },
            ),
    );
  }
}
