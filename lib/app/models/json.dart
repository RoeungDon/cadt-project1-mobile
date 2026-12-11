// Null-safe readers: the API may leave a field out or send a number as a string
int asInt(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
double asDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
double? asDoubleOrNull(dynamic v) => v == null ? null : asDouble(v);
String? asStr(dynamic v) => v == null ? null : '$v';
bool asBool(dynamic v) => v == true || v == 1 || v == '1';
Map<String, dynamic> asMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
List<Map<String, dynamic>> asMapList(dynamic v) => v is List
    ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : [];
