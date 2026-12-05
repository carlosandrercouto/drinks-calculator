import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

part 'hive_cache_service_keys.dart';

/// Serviço de cache local de alta performance baseado em `hive_ce`.
///
/// Armazena payloads JSON serializados (como o catálogo SDUI da calculadora)
/// em uma [Box] dedicada usando chaves tipadas em [HiveCacheServiceKeys].
class HiveCacheService {
  static const String _boxName = 'sdui_cache_box';

  late final Box<String> _box;

  /// Inicializa o [Hive] e abre a box de cache local.
  ///
  /// Permite injetar [storagePath] em testes unitários sem depender de canais nativos.
  Future<void> init({String? storagePath}) async {
    final resolvedPath = storagePath ?? (await getApplicationDocumentsDirectory()).path;
    Hive.init(resolvedPath);
    _box = await Hive.openBox<String>(_boxName);
  }

  String _resolveKey(HiveCacheServiceKeys key, String? suffix) {
    if (suffix == null || suffix.isEmpty) {
      return key.keyName;
    }
    return '${key.keyName}_$suffix';
  }

  /// Lê o valor armazenado para [key] (com [suffix] opcional), retornando `null` se ausente.
  String? getValue({
    required HiveCacheServiceKeys key,
    String? suffix,
  }) => _box.get(_resolveKey(key, suffix));

  /// Grava [value] associado a [key] (com [suffix] opcional) no armazenamento Hive.
  Future<void> saveValue({
    required HiveCacheServiceKeys key,
    required String value,
    String? suffix,
  }) async {
    await _box.put(_resolveKey(key, suffix), value);
  }

  /// Remove a entrada associada a [key] (com [suffix] opcional).
  Future<void> deleteValue({
    required HiveCacheServiceKeys key,
    String? suffix,
  }) async {
    await _box.delete(_resolveKey(key, suffix));
  }

  /// Limpa todas as entradas armazenadas na box de cache.
  Future<void> clear() async {
    await _box.clear();
  }
}
