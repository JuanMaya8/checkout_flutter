import 'package:flutter/material.dart';
import '../models/product.dart';
import 'card_form_screen.dart';

class ProductsScreen extends StatefulWidget {
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {

  final List<Product> products = [
    Product(name: "Zapatos Nike", price: 150),
    Product(name: "Camiseta Adidas", price: 80),
    Product(name: "Gorra Puma", price: 50),
  ];

  final List<Product> cart = [];

  double get total =>
      cart.fold(0, (sum, item) => sum + item.price);

  void goToCardForm() async {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Agrega productos primero")),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CardFormScreen(total: total),
      ),
    );

    // Si el pago fue exitoso, limpiar carrito
    if (result == true) {
      setState(() {
        cart.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Productos")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];

                return ListTile(
                  title: Text(product.name),
                  subtitle: Text("\$${product.price.toStringAsFixed(2)}"),
                  trailing: IconButton(
                    icon: Icon(Icons.add_shopping_cart),
                    onPressed: () {
                      setState(() {
                        cart.add(product);
                      });
                    },
                  ),
                );
              },
            ),
          ),

          Divider(),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  "Total: \$${total.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),

                ElevatedButton(
                  onPressed: goToCardForm,
                  child: Text("Continuar al Pago"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}