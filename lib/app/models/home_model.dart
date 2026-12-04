import 'json.dart';

class AnnouncementModel {
  final String title;
  final String? body;
  const AnnouncementModel({required this.title, this.body});

  factory AnnouncementModel.fromJson(Map<String, dynamic> j) =>
      AnnouncementModel(title: asStr(j['title']) ?? '', body: asStr(j['body']));
}

class NoticeModel {
  final String givenOn;
  final String plannedMoveOutDate;
  final int daysOfNotice;
  final bool enoughNotice;
  final String? reason;

  const NoticeModel({required this.givenOn, required this.plannedMoveOutDate, required this.daysOfNotice, required this.enoughNotice, this.reason});

  factory NoticeModel.fromJson(Map<String, dynamic> j) => NoticeModel(
        givenOn: asStr(j['given_on']) ?? '',
        plannedMoveOutDate: asStr(j['planned_move_out_date']) ?? '',
        daysOfNotice: asInt(j['days_of_notice']),
        enoughNotice: asBool(j['enough_notice']),
        reason: asStr(j['reason']),
      );
}

class PaymentInfo {
  final String? qrUrl;
  final String? account;
  const PaymentInfo({this.qrUrl, this.account});

  factory PaymentInfo.fromJson(Map<String, dynamic> j) => PaymentInfo(qrUrl: asStr(j['qr_url']), account: asStr(j['account']));
}

class HomeModel {
  final String tenantName;
  final String? roomNumber;
  final String status;
  final String? moveInDate;
  final double rentUsd;
  final int exchangeRate;
  final int balanceRiel;
  final int openCount;
  final double depositUsd;
  final NoticeModel? notice;
  final int noticeDays;
  final List<AnnouncementModel> announcements;
  final PaymentInfo payment;

  const HomeModel({
    required this.tenantName,
    this.roomNumber,
    required this.status,
    this.moveInDate,
    required this.rentUsd,
    required this.exchangeRate,
    required this.balanceRiel,
    required this.openCount,
    required this.depositUsd,
    this.notice,
    required this.noticeDays,
    required this.announcements,
    required this.payment,
  });

  bool get isActive => status == 'active';
  double get balanceUsd => exchangeRate > 0 ? balanceRiel / exchangeRate : 0;

  factory HomeModel.fromJson(Map<String, dynamic> j) => HomeModel(
        tenantName: asStr(j['tenant_name']) ?? '',
        roomNumber: asStr(j['room_number']),
        status: asStr(j['status']) ?? 'active',
        moveInDate: asStr(j['move_in_date']),
        rentUsd: asDouble(j['rent_usd']),
        exchangeRate: asInt(j['exchange_rate']),
        balanceRiel: asInt(j['balance_riel']),
        openCount: asInt(j['open_count']),
        depositUsd: asDouble(j['deposit_usd']),
        notice: j['notice'] is Map ? NoticeModel.fromJson(asMap(j['notice'])) : null,
        noticeDays: j['notice_days'] == null ? 30 : asInt(j['notice_days']),
        announcements: asMapList(j['announcements']).map(AnnouncementModel.fromJson).toList(),
        payment: PaymentInfo.fromJson(asMap(j['payment'])),
      );
}
