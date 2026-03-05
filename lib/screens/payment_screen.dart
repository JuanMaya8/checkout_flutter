import 'package:flutter/material.dart';
import '../services/card_service.dart';
import '../models/card_model.dart';

class PaymentScreen extends StatefulWidget {
  final double total;

  PaymentScreen({required this.total});

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final cardService = CardService();
  CardModel? card;

  @override
  void initState() {
    super.initState();
    loadCard();
  }

  void loadCard() async {
    card = await cardService.getCard();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Payment")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Total: \$${widget.total}"),

            SizedBox(height: 20),

            if (card != null)
              Text("Card: **** **** **** ${card!.cardNumber.substring(card!.cardNumber.length - 4)}"),

            SizedBox(height: 20),

            ElevatedButton(
              child: Text("Pagar"),
              onPressed: () {
                Navigator.pop(context, true); // Indica que el pago fue exitoso
              },
            )
          ],
        ),
      ),
    );
  }
}