
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Green Shop'),
        actions: [
          IconButton(
            onPressed: () {
              provider.loadProducts();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),

            child: TextField(
              onChanged: provider.searchProducts,

              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),

            child: Row(
              children: [
                const Text(
                  'Products',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Spacer(),

                DropdownButton<String>(
                  value: provider.sortType,

                  items: const [
                    DropdownMenuItem(
                      value: 'Default',
                      child: Text('Default'),
                    ),
                    DropdownMenuItem(
                      value: 'Price Low to High',
                      child: Text('Price: Low to High'),
                    ),
                    DropdownMenuItem(
                      value: 'Price High to Low',
                      child: Text('Price: High to Low'),
                    ),
                    DropdownMenuItem(
                      value: 'Rating',
                      child: Text('Rating'),
                    ),
                    DropdownMenuItem(
                      value: 'Alphabetical',
                      child: Text('A - Z'),
                    ),
                  ],

                  onChanged: (value) {
                    if (value != null) {
                      provider.changeSort(value);
                    }
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: provider.isLoading &&
                provider.products.isEmpty
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : RefreshIndicator(
              onRefresh: provider.loadProducts,

              child: provider.products.isEmpty
                  ? ListView(
                children: [
                  const SizedBox(height: 150),
                  Center(
                    child: Text(
                      provider.errorMessage.isEmpty
                          ? 'No products found'
                          : provider.errorMessage,
                    ),
                  ),
                ],
              )
                  : GridView.builder(
                padding: const EdgeInsets.all(10),

                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.67,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),

                itemCount: provider.products.length,

                itemBuilder: (context, index) {
                  return ProductCard(
                    product: provider.products[index],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
