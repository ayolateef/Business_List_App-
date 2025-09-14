// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_bookings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PendingBookingAdapter extends TypeAdapter<PendingBooking> {
  @override
  final int typeId = 3;

  @override
  PendingBooking read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PendingBooking(
      slotId: fields[0] as String,
      userId: fields[1] as String,
      businessId: fields[2] as String,
      locationId: fields[3] as String,
      timestamp: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PendingBooking obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.slotId)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.businessId)
      ..writeByte(3)
      ..write(obj.locationId)
      ..writeByte(4)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingBookingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
