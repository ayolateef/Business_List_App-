// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_bookings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PendingBookingAdapter extends TypeAdapter<PendingBooking> {
  @override
  final int typeId = 2;

  @override
  PendingBooking read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PendingBooking(
      id: fields[0] as String,
      slotId: fields[1] as String,
      userId: fields[2] as String,
      businessId: fields[3] as String,
      locationId: fields[4] as String,
      createdAt: fields[5] as DateTime,
      status: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PendingBooking obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.slotId)
      ..writeByte(2)
      ..write(obj.userId)
      ..writeByte(3)
      ..write(obj.businessId)
      ..writeByte(4)
      ..write(obj.locationId)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.status);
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
