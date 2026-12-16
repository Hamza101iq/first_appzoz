import '../core/utils/parsers.dart';

class Shipment {
  final int shipmentId;
  final int? orderId;
  final String status;
  final String? carrier;
  final String? trackingNumber;
  final String? estimatedDeliveryDate;

  const Shipment({
    required this.shipmentId,
    required this.orderId,
    required this.status,
    required this.carrier,
    required this.trackingNumber,
    required this.estimatedDeliveryDate,
  });

  factory Shipment.fromJson(Map<String, dynamic> json) {
    return Shipment(
      shipmentId: asInt(json['shipmentId'] ?? json['id']),
      orderId: asIntOrNull(json['orderId']),
      status: asString(json['status'], 'Pending'),
      carrier: asStringOrNull(json['carrier']),
      trackingNumber: asStringOrNull(json['trackingNumber']),
      estimatedDeliveryDate: asStringOrNull(json['estimatedDeliveryDate']),
    );
  }
}
