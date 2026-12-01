// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderDto _$OrderDtoFromJson(Map<String, dynamic> json) => OrderDto(
  id: json['id'] as String,
  orderNumber: json['order_number'] as String,
  totalMinor: (json['total_minor'] as num).toInt(),
  currency: json['currency'] as String,
  placedAt: json['placed_at'] as String,
  title: json['title'] as String? ?? '',
  status:
      $enumDecodeNullable(
        _$OrderStatusDtoEnumMap,
        json['status'],
        unknownValue: OrderStatusDto.unknown,
      ) ??
      OrderStatusDto.unknown,
  note: json['note'] as String?,
  trackingUrl: json['tracking_url'] as String?,
  isFavourite: json['is_favourite'] as bool? ?? false,
);

const _$OrderStatusDtoEnumMap = {
  OrderStatusDto.placed: 'placed',
  OrderStatusDto.shipped: 'shipped',
  OrderStatusDto.delivered: 'delivered',
  OrderStatusDto.cancelled: 'cancelled',
  OrderStatusDto.unknown: 'unknown',
};

PageDto _$PageDtoFromJson(Map<String, dynamic> json) => PageDto(
  page: (json['page'] as num?)?.toInt() ?? 1,
  hasMore: json['has_more'] as bool? ?? false,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => OrderDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);
