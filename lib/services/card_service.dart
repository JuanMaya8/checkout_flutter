import '../database/database_helper.dart';
import '../models/card_model.dart';

class CardService {
  final dbHelper = DatabaseHelper.instance;

  Future<void> insertCard(CardModel card) async {
    final db = await dbHelper.database;

    await db.delete('card'); // Solo guardamos una tarjeta
    await db.insert('card', card.toMap());
  }

  Future<CardModel?> getCard() async {
    final db = await dbHelper.database;
    final result = await db.query('card');

    if (result.isNotEmpty) {
      return CardModel.fromMap(result.first);
    }
    return null;
  }

  Future<void> deleteCard() async {
    final db = await dbHelper.database;
    await db.delete('card');
  }
}
