class AuthUser {
  final String id;
  final String role;
  final String? companyId;
  final String? branchId;
  final String? deskId;
  final String fullName;
  final String? email;
  final String? phone;
  final String preferredLang;
  final String? selectedCompanyId;
  final String? selectedBranchId;

  AuthUser({
    required this.id,
    required this.role,
    this.companyId,
    this.branchId,
    this.deskId,
    required this.fullName,
    this.email,
    this.phone,
    this.preferredLang = 'az',
    this.selectedCompanyId,
    this.selectedBranchId,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id']?.toString() ?? '',
        role: json['role']?.toString() ?? 'customer',
        companyId: json['companyId']?.toString(),
        branchId: json['branchId']?.toString(),
        deskId: json['deskId']?.toString(),
        fullName: json['fullName']?.toString() ?? '',
        email: json['email']?.toString(),
        phone: json['phone']?.toString(),
        preferredLang: json['preferredLang']?.toString() ?? 'az',
        selectedCompanyId: json['selectedCompanyId']?.toString(),
        selectedBranchId: json['selectedBranchId']?.toString(),
      );
}

class Company {
  final String id;
  final String slug;
  final String code;
  final String name;
  final String sector;
  final String city;
  final String primaryAddress;
  final String status;

  Company({
    required this.id,
    required this.slug,
    required this.code,
    required this.name,
    required this.sector,
    this.city = '',
    this.primaryAddress = '',
    this.status = 'active',
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
        id: json['id']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
        code: json['code']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        sector: json['sector']?.toString() ?? 'other',
        city: json['city']?.toString() ?? '',
        primaryAddress: json['primaryAddress']?.toString() ?? '',
        status: json['status']?.toString() ?? 'active',
      );
}

class Branch {
  final String id;
  final String companyId;
  final String name;
  final String code;
  final String address;
  final String city;
  final String workingHours;
  final bool isActive;

  Branch({
    required this.id,
    required this.companyId,
    required this.name,
    required this.code,
    required this.address,
    this.city = '',
    this.workingHours = '09:00 - 18:00',
    this.isActive = true,
  });

  factory Branch.fromJson(Map<String, dynamic> json) => Branch(
        id: json['id']?.toString() ?? '',
        companyId: json['companyId']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        code: json['code']?.toString() ?? '',
        address: json['address']?.toString() ?? '',
        city: json['city']?.toString() ?? '',
        workingHours: json['workingHours']?.toString() ?? '09:00 - 18:00',
        isActive: json['isActive'] == true || json['isActive'] == 1,
      );
}

class QueueService {
  final String id;
  final String companyId;
  final String branchId;
  final String name;
  final String nameEn;
  final String nameRu;
  final String prefix;
  final int estimatedMinutes;
  final double feeAzn;
  final bool isActive;

  QueueService({
    required this.id,
    required this.companyId,
    required this.branchId,
    required this.name,
    this.nameEn = '',
    this.nameRu = '',
    required this.prefix,
    this.estimatedMinutes = 8,
    this.feeAzn = 0,
    this.isActive = true,
  });

  String localizedName(String lang) {
    if (lang == 'en' && nameEn.isNotEmpty) return nameEn;
    if (lang == 'ru' && nameRu.isNotEmpty) return nameRu;
    return name;
  }

  factory QueueService.fromJson(Map<String, dynamic> json) => QueueService(
        id: json['id']?.toString() ?? '',
        companyId: json['companyId']?.toString() ?? '',
        branchId: json['branchId']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        nameEn: json['nameEn']?.toString() ?? '',
        nameRu: json['nameRu']?.toString() ?? '',
        prefix: json['prefix']?.toString() ?? '',
        estimatedMinutes: int.tryParse(json['estimatedMinutes']?.toString() ?? '8') ?? 8,
        feeAzn: double.tryParse(json['feeAzn']?.toString() ?? '0') ?? 0,
        isActive: json['isActive'] == true || json['isActive'] == 1,
      );
}

class Ticket {
  final String id;
  final String ticketNumber;
  final String prefix;
  final int seq;
  final String companyId;
  final String branchId;
  final String serviceId;
  final String serviceName;
  final String deskName;
  final String customerUid;
  final String customerDisplayName;
  final String status;
  final String createdAt;

  Ticket({
    required this.id,
    required this.ticketNumber,
    required this.prefix,
    required this.seq,
    required this.companyId,
    required this.branchId,
    required this.serviceId,
    required this.serviceName,
    this.deskName = '',
    this.customerUid = '',
    this.customerDisplayName = '',
    required this.status,
    this.createdAt = '',
  });

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
        id: json['id']?.toString() ?? '',
        ticketNumber: json['ticketNumber']?.toString() ?? '',
        prefix: json['prefix']?.toString() ?? '',
        seq: int.tryParse(json['seq']?.toString() ?? '0') ?? 0,
        companyId: json['companyId']?.toString() ?? '',
        branchId: json['branchId']?.toString() ?? '',
        serviceId: json['serviceId']?.toString() ?? '',
        serviceName: json['serviceName']?.toString() ?? '',
        deskName: json['deskName']?.toString() ?? '',
        customerUid: json['customerUid']?.toString() ?? '',
        customerDisplayName: json['customerDisplayName']?.toString() ?? '',
        status: json['status']?.toString() ?? 'waiting',
        createdAt: json['createdAt']?.toString() ?? '',
      );
}

class Reservation {
  final String id;
  final String companyId;
  final String branchId;
  final String serviceId;
  final String serviceName;
  final String customerUid;
  final String date;
  final String timeSlot;
  final double amountAzn;
  final String paymentStatus;
  final String paymentRef;
  final String status;

  Reservation({
    required this.id,
    required this.companyId,
    required this.branchId,
    required this.serviceId,
    this.serviceName = '',
    required this.customerUid,
    required this.date,
    required this.timeSlot,
    this.amountAzn = 0,
    this.paymentStatus = 'free',
    this.paymentRef = '',
    this.status = 'confirmed',
  });

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
        id: json['id']?.toString() ?? '',
        companyId: json['companyId']?.toString() ?? '',
        branchId: json['branchId']?.toString() ?? '',
        serviceId: json['serviceId']?.toString() ?? '',
        serviceName: json['serviceName']?.toString() ?? '',
        customerUid: json['customerUid']?.toString() ?? '',
        date: json['date']?.toString() ?? '',
        timeSlot: json['timeSlot']?.toString() ?? '',
        amountAzn: double.tryParse(json['amountAzn']?.toString() ?? '0') ?? 0,
        paymentStatus: json['paymentStatus']?.toString() ?? 'free',
        paymentRef: json['paymentRef']?.toString() ?? '',
        status: json['status']?.toString() ?? 'confirmed',
      );
}

class NotificationItem {
  final String id;
  final String recipientUid;
  final String title;
  final String message;
  final String type;
  final bool read;
  final String createdAt;

  NotificationItem({
    required this.id,
    required this.recipientUid,
    required this.title,
    required this.message,
    this.type = 'system',
    this.read = false,
    this.createdAt = '',
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: json['id']?.toString() ?? '',
        recipientUid: json['recipientUid']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        message: json['message']?.toString() ?? '',
        type: json['type']?.toString() ?? 'system',
        read: json['read'] == true || json['read'] == 1,
        createdAt: json['createdAt']?.toString() ?? '',
      );
}

class BootstrapData {
  final List<Company> companies;
  final List<Branch> branches;
  final List<QueueService> services;
  final List<Ticket> tickets;
  final List<Reservation> reservations;
  final List<NotificationItem> notifications;

  BootstrapData({
    required this.companies,
    required this.branches,
    required this.services,
    required this.tickets,
    required this.reservations,
    required this.notifications,
  });

  factory BootstrapData.fromJson(Map<String, dynamic> json) => BootstrapData(
        companies: ((json['companies'] as List?) ?? [])
            .map((e) => Company.fromJson(e as Map<String, dynamic>))
            .toList(),
        branches: ((json['branches'] as List?) ?? [])
            .map((e) => Branch.fromJson(e as Map<String, dynamic>))
            .toList(),
        services: ((json['services'] as List?) ?? [])
            .map((e) => QueueService.fromJson(e as Map<String, dynamic>))
            .toList(),
        tickets: ((json['tickets'] as List?) ?? [])
            .map((e) => Ticket.fromJson(e as Map<String, dynamic>))
            .toList(),
        reservations: ((json['reservations'] as List?) ?? [])
            .map((e) => Reservation.fromJson(e as Map<String, dynamic>))
            .toList(),
        notifications: ((json['notifications'] as List?) ?? [])
            .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
