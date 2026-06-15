import '../models/subscriber_model.dart';
import 'local_db.dart';

class SubscriberDao {
  Future<int> insertSubscriber(Subscriber subscriber) async {
    final db = await LocalDatabase.database;
    return await db.insert('subscribers', subscriber.toMap());
  }

  Future<List<Subscriber>> getSubscribers() async {
    final db = await LocalDatabase.database;
    final maps = await db.query('subscribers', orderBy: 'id DESC');

    return maps.map((map) => Subscriber.fromMap(map)).toList();
  }

  Future<int> updateSubscriber(Subscriber subscriber) async {
    final db = await LocalDatabase.database;
    return await db.update(
      'subscribers',
      subscriber.toMap(),
      where: 'id = ?',
      whereArgs: [subscriber.id],
    );
  }

  Future<int> deleteSubscriber(int id) async {
    final db = await LocalDatabase.database;
    return await db.delete(
      'subscribers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}