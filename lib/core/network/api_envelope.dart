/// The backend wraps responses in a common envelope:
///   { "success": true, "data": <payload>, "timestamp": "<ISO>" }
class ApiEnvelope {
  final bool success;
  final dynamic data;
  final Map<String, dynamic> raw;

  const ApiEnvelope({required this.success, required this.data, required this.raw});

  factory ApiEnvelope.fromJson(Map<String, dynamic> json) =>
      ApiEnvelope(success: json['success'] == true, data: json['data'], raw: json);

  /// `data` as an object map (or empty map when null or not a map).
  Map<String, dynamic> get dataMap =>
      data is Map ? Map<String, dynamic>.from(data as Map) : <String, dynamic>{};

  /// `data` as a list (or empty list when null or not a list).
  List<dynamic> get dataList => data is List ? data as List<dynamic> : const [];
}
