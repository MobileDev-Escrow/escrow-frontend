class AppUser {
  final int id;
  final String phone;
  final String username;
  final String role;
  final String avatarUrl;
  final bool notificationEnabled;

  AppUser({
    required this.id,
    required this.phone,
    required this.username,
    required this.role,
    this.avatarUrl = '',
    this.notificationEnabled = true,
  });

  bool get isSeller => role == 'seller' || role == 'both';
  bool get isBuyer => role == 'buyer' || role == 'both';

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] ?? 0,
        phone: j['phone'] ?? '',
        username: j['username'] ?? '',
        role: j['role'] ?? 'both',
        avatarUrl: j['avatar_url'] ?? '',
        notificationEnabled: j['notification_enabled'] ?? true,
      );
}

class Deal {
  static const String STATUS_CREATED = 'created';
  static const String STATUS_PAYMENT_FAILED = 'payment_failed';
  static const String STATUS_PAID = 'paid';
  static const String STATUS_SHIPPED = 'shipped';
  static const String STATUS_RECEIVED = 'received';
  static const String STATUS_INSPECTING = 'inspecting';
  static const String STATUS_REPORTED = 'reported';
  static const String STATUS_RELEASED = 'released';
  static const String STATUS_EXPIRED = 'expired';
  static const String STATUS_CANCELLED = 'cancelled';

  final int id;
  final String title;
  final String description;
  final double amount;
  final String currency;
  final String imageUrl;
  final String status;
  final String statusView;
  final int step;
  final String stepLabel;
  final int? sellerId;
  final int? buyerId;
  final String sellerPhone;
  final String buyerPhone;
  final String createdAt;
  final String? paidAt;
  final String? shippedAt;
  final String? releasedAt;
  final String? expiresAt;
  final String shippingTracking;
  final String shippingNote;
  final String shippingProofUrl;
  final String parcelProofUrl;
  final String reportReason;
  final bool autoReleased;
  final bool hasShippingProof;
  final bool hasParcelProof;
  final String? viewerRole;
  final bool canPay;
  final bool canShip;
  final bool canReceive;
  final bool canInspect;
  final bool canRelease;
  final List<EvidenceItem> evidence;
  final List<DealEvent> events;

  Deal({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.currency,
    required this.imageUrl,
    required this.status,
    required this.statusView,
    required this.step,
    required this.stepLabel,
    this.sellerId,
    this.buyerId,
    this.sellerPhone = '',
    this.buyerPhone = '',
    required this.createdAt,
    this.paidAt,
    this.shippedAt,
    this.releasedAt,
    this.expiresAt,
    this.shippingTracking = '',
    this.shippingNote = '',
    this.shippingProofUrl = '',
    this.parcelProofUrl = '',
    this.reportReason = '',
    this.autoReleased = false,
    this.hasShippingProof = false,
    this.hasParcelProof = false,
    this.viewerRole,
    required this.canPay,
    required this.canShip,
    required this.canReceive,
    required this.canInspect,
    required this.canRelease,
    this.evidence = const [],
    this.events = const [],
  });

  bool get isBuyer => viewerRole == 'buyer';
  bool get isSeller => viewerRole == 'seller';

  String get amountLabel =>
      '${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2)} $currency';

  factory Deal.fromJson(Map<String, dynamic> j) => Deal(
        id: j['id'] ?? 0,
        title: j['title'] ?? '',
        description: j['description'] ?? '',
        amount: double.tryParse('${j['amount']}') ?? 0,
        currency: j['currency'] ?? 'ETB',
        imageUrl: j['image_url'] ?? '',
        status: j['status'] ?? 'created',
        statusView: j['status_view'] ?? 'created',
        step: j['step'] ?? 1,
        stepLabel: j['step_label'] ?? 'Created',
        sellerId: j['seller'],
        buyerId: j['buyer'],
        sellerPhone: j['seller_summary']?['phone'] ?? '',
        buyerPhone: j['buyer_summary']?['phone'] ?? '',
        createdAt: j['created_at'] ?? '',
        paidAt: j['paid_at'],
        shippedAt: j['shipped_at'],
        releasedAt: j['released_at'],
        expiresAt: j['expires_at'],
        shippingTracking: j['shipping_tracking'] ?? '',
        shippingNote: j['shipping_note'] ?? '',
        shippingProofUrl: j['shipping_proof_url'] ?? '',
        parcelProofUrl: j['parcel_proof_url'] ?? '',
        reportReason: j['report_reason'] ?? '',
        autoReleased: j['auto_released'] ?? false,
        hasShippingProof: j['has_shipping_proof'] ?? false,
        hasParcelProof: j['has_parcel_proof'] ?? false,
        viewerRole: j['viewer_role'],
        canPay: j['can_pay'] ?? false,
        canShip: j['can_ship'] ?? false,
        canReceive: j['can_receive'] ?? false,
        canInspect: j['can_inspect'] ?? false,
        canRelease: j['can_release'] ?? false,
        evidence: [
          if (j['evidence'] is List)
            ...(j['evidence'] as List)
                .map((e) => EvidenceItem.fromJson(e))
        ],
        events: [
          if (j['events'] is List)
            ...(j['events'] as List).map((e) => DealEvent.fromJson(e))
        ],
      );
}

class EvidenceItem {
  final int id;
  final String kind;
  final String url;
  final String note;
  final String uploadedByName;
  final String createdAt;

  EvidenceItem({
    required this.id,
    required this.kind,
    required this.url,
    this.note = '',
    this.uploadedByName = '',
    required this.createdAt,
  });

  factory EvidenceItem.fromJson(Map<String, dynamic> j) => EvidenceItem(
        id: j['id'] ?? 0,
        kind: j['kind'] ?? '',
        url: j['url'] ?? '',
        note: j['note'] ?? '',
        uploadedByName: j['uploaded_by']?['phone'] ?? '',
        createdAt: j['created_at'] ?? '',
      );
}

class DealEvent {
  final String kind;
  final String message;
  final String createdAt;

  DealEvent({required this.kind, required this.message, required this.createdAt});

  factory DealEvent.fromJson(Map<String, dynamic> j) => DealEvent(
        kind: j['kind'] ?? '',
        message: j['message'] ?? '',
        createdAt: j['created_at'] ?? '',
      );
}

class AppNotification {
  final int id;
  final int? dealId;
  final String title;
  final String body;
  final bool isRead;
  final String createdAt;

  AppNotification({
    required this.id,
    this.dealId,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] ?? 0,
        dealId: j['deal'],
        title: j['title'] ?? '',
        body: j['body'] ?? '',
        isRead: j['is_read'] ?? false,
        createdAt: j['created_at'] ?? '',
      );
}

class PaymentRecord {
  final int id;
  final String txRef;
  final double amount;
  final String currency;
  final String status;
  final String checkoutUrl;

  PaymentRecord({
    required this.id,
    required this.txRef,
    required this.amount,
    required this.currency,
    required this.status,
    this.checkoutUrl = '',
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> j) => PaymentRecord(
        id: j['id'] ?? 0,
        txRef: j['tx_ref'] ?? '',
        amount: double.tryParse('${j['amount']}') ?? 0,
        currency: j['currency'] ?? 'ETB',
        status: j['status'] ?? 'pending',
        checkoutUrl: j['checkout_url'] ?? '',
      );
}
