// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resume.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ResumeAdapter extends TypeAdapter<Resume> {
  @override
  final int typeId = 0;

  @override
  Resume read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Resume(
      id: fields[0] as String,
      title: fields[1] as String,
      fullName: fields[2] as String,
      email: fields[3] as String,
      phone: fields[4] as String,
      summary: fields[5] as String?,
      linkedIn: fields[6] as String?,
      education: (fields[7] as List?)?.cast<Education>(),
      skills: (fields[8] as List?)?.cast<Skill>(),
      experience: (fields[9] as List?)?.cast<Experience>(),
      projects: (fields[10] as List?)?.cast<Project>(),
      version: fields[11] as int,
      createdAt: fields[12] as DateTime?,
      updatedAt: fields[13] as DateTime?,
      isSynced: fields[14] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Resume obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.fullName)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.phone)
      ..writeByte(5)
      ..write(obj.summary)
      ..writeByte(6)
      ..write(obj.linkedIn)
      ..writeByte(7)
      ..write(obj.education)
      ..writeByte(8)
      ..write(obj.skills)
      ..writeByte(9)
      ..write(obj.experience)
      ..writeByte(10)
      ..write(obj.projects)
      ..writeByte(11)
      ..write(obj.version)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResumeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
