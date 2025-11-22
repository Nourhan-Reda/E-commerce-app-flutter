import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/cart_cubit.dart';
import '../models/product_model.dart';
import '../l10n/app_localizations.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localize = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF1E1E1E) // Dark background
          : const Color(0xFFE8DCC8), // Light background

      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.translate('cart'),
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: isDark ? Colors.black : const Color(0xFF517371),
        foregroundColor: Colors.white,
      ),

      body: BlocBuilder<CartCubit, List<ProductModel>>(
        builder: (context, cartItems) {
          if (cartItems.isEmpty) {
            return Builder(
              builder: (context) {
                return Center(
                  child: Text(
                    AppLocalizations.of(context)!.translate('cart_empty'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  // child: Text(localize.translate(''),
                  ),
                );
              },
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              final item = cartItems[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2C2C2C) // Dark card
                      : Colors.white, // Light card
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    if (!isDark)
                      BoxShadow(
                        blurRadius: 6,
                        color: Colors.black.withOpacity(0.05),
                      )
                  ],
                ),

                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.image,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 70,
                          height: 70,
                          color: isDark
                              ? Colors.grey.shade800
                              : Colors.grey.shade300,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "\$${item.price}",
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.tealAccent : Colors.teal,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        context.read<CartCubit>().removeFromCart(item);
                      },
                      icon: Icon(
                        Icons.delete,
                        color: isDark ? Colors.red.shade300 : Colors.red,
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
