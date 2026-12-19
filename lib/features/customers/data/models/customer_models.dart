import '../../domain/entities/customer_entities.dart';

class CustomerModel extends CustomerEntity {
  const CustomerModel({
    required super.guid,
    required super.number,
    required super.customerName,
    required super.mobile,
    required super.phone1,
    required super.phone2,
    required super.currentBalance,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) => CustomerModel(
        guid: json['guid']?.toString() ?? '',
        number: (json['number'] as num?)?.toInt() ?? 0,
        customerName: json['customerName']?.toString() ?? '',
        mobile: json['mobile']?.toString() ?? '',
        phone1: json['phone1']?.toString() ?? '',
        phone2: json['phone2']?.toString() ?? '',
        currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0.0,
      );
}

class CustomerStatementLineModel extends CustomerStatementLineEntity {
  const CustomerStatementLineModel({
    required super.entryLineGuid,
    required super.entryNumber,
    required super.entryType,
    required super.entryDate,
    required super.debit,
    required super.credit,
    required super.notes,
    required super.isPosted,
  });

  factory CustomerStatementLineModel.fromJson(Map<String, dynamic> json) =>
      CustomerStatementLineModel(
        entryLineGuid: json['entryLineGuid']?.toString() ?? '',
        entryNumber: (json['entryNumber'] as num?)?.toInt() ?? 0,
        entryType: json['entryType']?.toString() ?? 'قيد',
        entryDate: json['entryDate']?.toString(),
        debit: (json['debit'] as num?)?.toDouble() ?? 0.0,
        credit: (json['credit'] as num?)?.toDouble() ?? 0.0,
        notes: json['notes']?.toString() ?? '',
        isPosted: (json['isPosted'] as num?)?.toInt() ?? 0,
      );
}
