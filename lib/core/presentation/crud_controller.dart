import 'package:flutter/foundation.dart';
import '../domain/crud.dart';

class CrudController<T extends Entity> extends ChangeNotifier {
  CrudController(this._getAll, this._save, this._delete);
  final GetAll<T> _getAll;
  final SaveItem<T> _save;
  final DeleteItem<T> _delete;

  List<T> items = [];
  bool loading = true;

  Future<void> load() async {
    items = await _getAll();
    loading = false;
    notifyListeners();
  }

  Future<void> save(T item) async {
    await _save(item);
    await load();
  }

  Future<void> remove(String id) async {
    await _delete(id);
    await load();
  }
}
