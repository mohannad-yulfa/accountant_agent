import 'package:get/get.dart';

class CustomerEntity {
  final String guid;
  final int number;
  final String customerName;
  final String mobile;
  final String phone1;
  final String phone2;
  final double currentBalance;

  const CustomerEntity({
    required this.guid,
    required this.number,
    required this.customerName,
    required this.mobile,
    required this.phone1,
    required this.phone2,
    required this.currentBalance,
  });

  String get primaryPhone {
    if (mobile.isNotEmpty) return mobile;
    if (phone1.isNotEmpty) return phone1;
    if (phone2.isNotEmpty) return phone2;
    return 'no_phone'.tr;
  }
}

class CustomerStatementLineEntity {
  final String entryLineGuid;
  final int entryNumber;
  final String entryType;
  final String? entryDate;
  final double debit;
  final double credit;
  final String notes;
  final int isPosted;

  const CustomerStatementLineEntity({
    required this.entryLineGuid,
    required this.entryNumber,
    required this.entryType,
    required this.entryDate,
    required this.debit,
    required this.credit,
    required this.notes,
    required this.isPosted,
  });
}
