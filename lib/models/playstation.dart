import 'package:json_annotation/json_annotation.dart';

part 'playstation.g.dart';

// Custom converter untuk handle string ke double conversion
class StringToDoubleConverter implements JsonConverter<double, dynamic> {
  const StringToDoubleConverter();

  @override
  double fromJson(dynamic json) {
    if (json is double) return json;
    if (json is int) return json.toDouble();
    if (json is String) return double.parse(json);
    throw Exception('Cannot convert $json to double');
  }

  @override
  dynamic toJson(double object) => object;
}

@JsonSerializable()
class Playstation {
  final int id;
  final String nomor_tv;
  final String jenis_ps;
  @StringToDoubleConverter()
  final double harga_per_jam;
  final String status; // 'tersedia' atau 'sedang_dimainkan'
  final DateTime? created_at;
  final DateTime? updated_at;
  final List<Rental>? rentals; // Optional, hanya jika di-load dari GET /{id}

  Playstation({
    required this.id,
    required this.nomor_tv,
    required this.jenis_ps,
    required this.harga_per_jam,
    required this.status,
    this.created_at,
    this.updated_at,
    this.rentals,
  });

  factory Playstation.fromJson(Map<String, dynamic> json) =>
      _$PlaystationFromJson(json);

  Map<String, dynamic> toJson() => _$PlaystationToJson(this);

  // Helper: Check apakah PS tersedia
  bool get isAvailable => status == 'tersedia';

  // Helper: Check apakah PS sedang dimainkan
  bool get isInUse => status == 'sedang_dimainkan';

  // Helper: Format display
  String get displayName => '$nomor_tv ($jenis_ps)';

  // Helper: Format price
  String get formattedPrice => 'Rp${(harga_per_jam).toStringAsFixed(0)}';
}

@JsonSerializable()
class PlaystationResponse {
  final bool success;
  final String message;
  final List<Playstation> data;

  PlaystationResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PlaystationResponse.fromJson(Map<String, dynamic> json) =>
      _$PlaystationResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PlaystationResponseToJson(this);
}

@JsonSerializable()
class PlaystationDetailResponse {
  final bool success;
  final String message;
  final Playstation data;

  PlaystationDetailResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PlaystationDetailResponse.fromJson(Map<String, dynamic> json) =>
      _$PlaystationDetailResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PlaystationDetailResponseToJson(this);
}

// Rental model (included dalam detail Playstation)
@JsonSerializable()
class Rental {
  final int id;
  final int playstation_id;
  final String nama_penyewa;
  final int durasi_jam;
  @StringToDoubleConverter()
  final double total_bayar;
  final DateTime? waktu_mulai;
  final DateTime? waktu_selesai;
  final String status; // 'aktif', 'selesai', 'dibatalkan'
  final String? catatan;
  final DateTime? created_at;
  final DateTime? updated_at;

  Rental({
    required this.id,
    required this.playstation_id,
    required this.nama_penyewa,
    required this.durasi_jam,
    required this.total_bayar,
    this.waktu_mulai,
    this.waktu_selesai,
    required this.status,
    this.catatan,
    this.created_at,
    this.updated_at,
  });

  factory Rental.fromJson(Map<String, dynamic> json) =>
      _$RentalFromJson(json);

  Map<String, dynamic> toJson() => _$RentalToJson(this);

  // Helper: Check apakah rental aktif
  bool get isActive => status == 'aktif';

  // Helper: Check apakah rental selesai
  bool get isCompleted => status == 'selesai';

  // Helper: Format price
  String get formattedTotal =>
      'Rp${(total_bayar).toStringAsFixed(0)}';
}
