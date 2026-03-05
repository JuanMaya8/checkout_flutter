import '../database/database_helper.dart';
import '../models/card_model.dart';

class CardService {
  final dbHelper = DatabaseHelper.instance;

  Future<void> insertCard(CardModel card) async {
    final db = await dbHelper.database;
    await db.insert('card', card.toMap());
  }

  Future<CardModel?> getCard() async {
    final db = await dbHelper.database;
    final result = await db.query(
      'card',
      orderBy: 'id DESC',
      limit: 1,
    );

    if (result.isNotEmpty) {
      return CardModel.fromMap(result.first);
    }
    return null;
  }

  Future<List<CardModel>> getCards() async {
    final db = await dbHelper.database;
    final result = await db.query(
      'card',
      orderBy: 'id DESC',
    );
    return result.map(CardModel.fromMap).toList();
  }

  Future<void> deleteCardById(int id) async {
    final db = await dbHelper.database;
    await db.delete(
      'card',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
