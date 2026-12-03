import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart'; // Para ByteData si es necesario

class FakeAssetBundle extends AssetBundle {
  new(this.data);

  final Map<String, String> data;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (data.containsKey(key)) {
      return data[key]!;
    }
    throw FlutterError('Asset not found: $key');
  }

  @override
  Future<ByteData> load(String key) async {
    // No lo necesitamos para JSONs, pero es requerido por la interfaz
    throw UnimplementedError();
  }
}
