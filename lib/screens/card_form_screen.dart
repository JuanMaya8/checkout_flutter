import 'package:flutter/material.dart';

import '../models/card_model.dart';
import '../services/card_service.dart';
import '../theme/app_colors.dart';
import '../widgets/credit_card_preview.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import 'payment_screen.dart';

class CardFormScreen extends StatefulWidget {
  final double total;

  const CardFormScreen({super.key, required this.total});

  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final cardService = CardService();

  final numberController = TextEditingController();
  final expiryController = TextEditingController();
  final cvvController = TextEditingController();
  final holderController = TextEditingController();
  bool saveCard = true;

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

  Future<void> loadCard() async {
    final card = await cardService.getCard();
    if (!mounted || card == null) return;
    numberController.text = card.cardNumber;
    expiryController.text = card.expiryDate;
    cvvController.text = card.cvv;
    holderController.text = card.cardHolder;
  }

  Future<void> saveAndContinue() async {
    if (numberController.text.isEmpty ||
        expiryController.text.isEmpty ||
        cvvController.text.isEmpty ||
        holderController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Complete all card fields")));
      return;
    }

    final card = CardModel(
      cardNumber: numberController.text,
      expiryDate: expiryController.text,
      cvv: cvvController.text,
      cardHolder: holderController.text,
    );

    if (saveCard) {
      await cardService.insertCard(card);
    } else {
      await cardService.deleteCard();
    }

    if (!mounted) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaymentScreen(total: widget.total)),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment data")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Total price",
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "\$${widget.total.toStringAsFixed(2)}",
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        "Payment Method",
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const _PaymentMethods(),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: "Card number",
                        hintText: "**** **** **** ****",
                        controller: numberController,
                        keyboardType: TextInputType.number,
                        prefix: const MastercardLogo(size: 18),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: "Valid until",
                              hintText: "Month / Year",
                              controller: expiryController,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomTextField(
                              label: "CVV",
                              hintText: "***",
                              controller: cvvController,
                              obscureText: true,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: "Card holder",
                        hintText: "Your name and surname",
                        controller: holderController,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              "Save card data for future payments",
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Switch(
                            value: saveCard,
                            onChanged: (value) {
                              setState(() => saveCard = value);
                            },
                            activeThumbColor: AppColors.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              CustomButton(
                text: "Proceed to confirm",
                onPressed: saveAndContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentMethods extends StatelessWidget {
  const _PaymentMethods();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        _PaymentChip(text: "PayPal"),
        SizedBox(width: 8),
        _PaymentChip(text: "Credit", selected: true),
        SizedBox(width: 8),
        _PaymentChip(text: "Wallet"),
      ],
    );
  }
}

class _PaymentChip extends StatelessWidget {
  final String text;
  final bool selected;

  const _PaymentChip({required this.text, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.chipBackground,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF8DA0E3),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? Colors.white : const Color(0xFF9CB0EE),
                ),
              ),
              child: const Icon(Icons.check, size: 12, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
