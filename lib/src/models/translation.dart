import 'package:hive/hive.dart';

@HiveType(typeId: 1) //box / table
class Translation extends HiveObject {
  @HiveField(0) //col1
  final String query;

  @HiveField(1)
  final String fromLang;

  @HiveField(2)
  final String toLang;

  @HiveField(3)
  final String translatedText;

  @HiveField(4)
  final List<String> matches;

  Translation({
    required this.query,
    required this.fromLang,
    required this.toLang,
    required this.translatedText,
    required this.matches,
  });
}

class TranslationAdapter extends TypeAdapter<Translation> {
  @override
  final int typeId = 1;

  @override
  Translation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }
    return Translation(
      query: fields[0] as String,
      fromLang: fields[1] as String,
      toLang: fields[2] as String,
      translatedText: fields[3] as String,
      matches: (fields[4] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, Translation obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.query)
      ..writeByte(1)
      ..write(obj.fromLang)
      ..writeByte(2)
      ..write(obj.toLang)
      ..writeByte(3)
      ..write(obj.translatedText)
      ..writeByte(4)
      ..write(obj.matches);
  }
}

