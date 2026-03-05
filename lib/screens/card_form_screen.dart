import 'package:flutter/material.dart';
import '../services/card_service.dart';
import '../models/card_model.dart';
import 'payment_screen.dart';

class CardFormScreen extends StatefulWidget {
  final double total;

  const CardFormScreen({Key? key, required this.total}) : super(key: key);

  @override
  _CardFormScreenState createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final cardService = CardService();

  final numberController = TextEditingController();
  final expiryController = TextEditingController();
  final cvvController = TextEditingController();
  final holderController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadCard();
  }

  @override
  void dispose() {
    numberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    holderController.dispose();
    super.dispose();
  }

  void loadCard() async {
    final card = await cardService.getCard();
    if (card != null) {
      numberController.text = card.cardNumber;
      expiryController.text = card.expiryDate;
      cvvController.text = card.cvv;
      holderController.text = card.cardHolder;
    }
  }

  Future<void> saveAndContinue() async {

    if (numberController.text.isEmpty ||
        expiryController.text.isEmpty ||
        cvvController.text.isEmpty ||
        holderController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    final card = CardModel(
      cardNumber: numberController.text,
      expiryDate: expiryController.text,
      cvv: cvvController.text,
      cardHolder: holderController.text,
    );

    await cardService.insertCard(card);

    // 👇 ESPERAMOS resultado del Payment
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(total: widget.total),
      ),
    );

    // 👇 Si el pago fue exitoso, regresamos true a Products
    if (result == true) {
      Navigator.pop(context, true);
    }
  }

  void deleteCard() async {
    await cardService.deleteCard();

    numberController.clear();
    expiryController.clear();
    cvvController.clear();
    holderController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Tarjeta eliminada")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Card Form")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [

              TextField(
                controller: numberController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Card Number"),
              ),

              TextField(
                controller: expiryController,
                decoration: const InputDecoration(labelText: "Expiry Date"),
              ),

              TextField(
                controller: cvvController,
                keyboardType: TextInputType.number,
                obscureText: true,
                decoration: const InputDecoration(labelText: "CVV"),
              ),

              TextField(
                controller: holderController,
                decoration: const InputDecoration(labelText: "Card Holder"),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: saveAndContinue,
                child: const Text("Guardar y continuar"),
              ),

              TextButton(
                onPressed: deleteCard,
                child: const Text("Borrar tarjeta"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}