abstract class Entity {
  String get id;
}

abstract class CrudRepository<T extends Entity> {
  Future<List<T>> getAll();
  Future<void> save(T item);
  Future<void> delete(String id);
}

// Use cases
class GetAll<T extends Entity> {
  GetAll(this._r);
  final CrudRepository<T> _r;
  Future<List<T>> call() => _r.getAll();
}

class SaveItem<T extends Entity> {
  SaveItem(this._r);
  final CrudRepository<T> _r;
  Future<void> call(T item) => _r.save(item);
}

class DeleteItem<T extends Entity> {
  DeleteItem(this._r);
  final CrudRepository<T> _r;
  Future<void> call(String id) => _r.delete(id);
}

String newId() => DateTime.now().microsecondsSinceEpoch.toString();
