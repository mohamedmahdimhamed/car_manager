import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/crud.dart';

class LocalCrudRepository<T extends Entity> implements CrudRepository<T> {
  LocalCrudRepository(this._p, this._key, this._from, this._to);
  final SharedPreferences _p;
  final String _key;
  final T Function(Map<String, dynamic>) _from;
  final Map<String, dynamic> Function(T) _to;

  List<T> _read() => (jsonDecode(_p.getString(_key) ?? '[]') as List)
      .map((e) => _from(Map<String, dynamic>.from(e as Map)))
      .toList();

  Future<void> _write(List<T> l) =>
      _p.setString(_key, jsonEncode(l.map(_to).toList()));

  @override
  Future<List<T>> getAll() async => _read();

  @override
  Future<void> save(T item) async {
    final l = _read();
    final i = l.indexWhere((e) => e.id == item.id);
    i >= 0 ? l[i] = item : l.add(item);
    await _write(l);
  }

  @override
  Future<void> delete(String id) async =>
      _write(_read()..removeWhere((e) => e.id == id));
}
