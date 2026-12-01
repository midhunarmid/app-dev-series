import 'package:json_annotation/json_annotation.dart';

import '../model/order.dart';

part 'order_dto.g.dart';

typedef Json = Map<String, dynamic>;

/// Every server enum gets an `unknown`, and unknown values map to it (session 24, "Tolerance").
@JsonEnum(fieldRename: FieldRename.snake)
enum OrderStatusDto { placed, shipped, delivered, cancelled, unknown }

/// A DTO mirrors the JSON. Optional on the server means nullable here: the session 24
/// warm-up crash was a hand-written `json['note'] as String` on an order with no note.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class OrderDto {
  OrderDto({
    required this.id,
    required this.orderNumber,
    required this.totalMinor,
    required this.currency,
    required this.placedAt,
    this.title = '',
    this.status = OrderStatusDto.unknown,
    this.note,
    this.trackingUrl,
    this.isFavourite = false,
  });

  final String id;
  final String orderNumber;
  final String title;
  @JsonKey(unknownEnumValue: OrderStatusDto.unknown)
  final OrderStatusDto status;
  final int totalMinor;
  final String currency;
  final String placedAt;
  final String? note;
  final String? trackingUrl;
  final bool isFavourite;

  factory OrderDto.fromJson(Json json) => _$OrderDtoFromJson(json);
  static OrderDto fromJsonObj(Object? json) => OrderDto.fromJson(json as Json);

  /// DTOs stop at the repository. Unusable orders become null and are dropped.
  Order? toDomain() {
    final placed = DateTime.tryParse(placedAt);
    if (placed == null || totalMinor < 0) return null;
    return Order(
      id: id,
      number: orderNumber,
      title: title.isEmpty ? orderNumber : title,
      status: switch (status) {
        OrderStatusDto.placed => OrderStatus.placed,
        OrderStatusDto.shipped => OrderStatus.shipped,
        OrderStatusDto.delivered => OrderStatus.delivered,
        OrderStatusDto.cancelled => OrderStatus.cancelled,
        OrderStatusDto.unknown => OrderStatus.processing, // "on_hold" lands here
      },
      total: Money(totalMinor, currency),
      placedOn: placed,
      note: note,
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class PageDto {
  PageDto({this.page = 1, this.hasMore = false, this.items = const []});
  final int page;
  final bool hasMore;
  final List<OrderDto> items;

  factory PageDto.fromJson(Json json) => _$PageDtoFromJson(json);
}
