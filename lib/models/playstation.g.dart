// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playstation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Playstation _$PlaystationFromJson(Map<String, dynamic> json) => Playstation(
  id: (json['id'] as num).toInt(),
  nomor_tv: json['nomor_tv'] as String,
  jenis_ps: json['jenis_ps'] as String,
  harga_per_jam: const StringToDoubleConverter().fromJson(
    json['harga_per_jam'],
  ),
  status: json['status'] as String,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  rentals: (json['rentals'] as List<dynamic>?)
      ?.map((e) => Rental.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PlaystationToJson(Playstation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nomor_tv': instance.nomor_tv,
      'jenis_ps': instance.jenis_ps,
      'harga_per_jam': const StringToDoubleConverter().toJson(
        instance.harga_per_jam,
      ),
      'status': instance.status,
      'created_at': instance.created_at?.toIso8601String(),
      'updated_at': instance.updated_at?.toIso8601String(),
      'rentals': instance.rentals,
    };

PlaystationResponse _$PlaystationResponseFromJson(Map<String, dynamic> json) =>
    PlaystationResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: (json['data'] as List<dynamic>)
          .map((e) => Playstation.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PlaystationResponseToJson(
  PlaystationResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
};

PlaystationDetailResponse _$PlaystationDetailResponseFromJson(
  Map<String, dynamic> json,
) => PlaystationDetailResponse(
  success: json['success'] as bool,
  message: json['message'] as String,
  data: Playstation.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PlaystationDetailResponseToJson(
  PlaystationDetailResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
};

Rental _$RentalFromJson(Map<String, dynamic> json) => Rental(
  id: (json['id'] as num).toInt(),
  playstation_id: (json['playstation_id'] as num).toInt(),
  nama_penyewa: json['nama_penyewa'] as String,
  durasi_jam: (json['durasi_jam'] as num).toInt(),
  total_bayar: const StringToDoubleConverter().fromJson(json['total_bayar']),
  waktu_mulai: json['waktu_mulai'] == null
      ? null
      : DateTime.parse(json['waktu_mulai'] as String),
  waktu_selesai: json['waktu_selesai'] == null
      ? null
      : DateTime.parse(json['waktu_selesai'] as String),
  status: json['status'] as String,
  catatan: json['catatan'] as String?,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$RentalToJson(Rental instance) => <String, dynamic>{
  'id': instance.id,
  'playstation_id': instance.playstation_id,
  'nama_penyewa': instance.nama_penyewa,
  'durasi_jam': instance.durasi_jam,
  'total_bayar': const StringToDoubleConverter().toJson(instance.total_bayar),
  'waktu_mulai': instance.waktu_mulai?.toIso8601String(),
  'waktu_selesai': instance.waktu_selesai?.toIso8601String(),
  'status': instance.status,
  'catatan': instance.catatan,
  'created_at': instance.created_at?.toIso8601String(),
  'updated_at': instance.updated_at?.toIso8601String(),
};
