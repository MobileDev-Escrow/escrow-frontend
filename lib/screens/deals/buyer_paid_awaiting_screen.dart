import 'package:flutter/material.dart';

import '../../main.dart' show goHome;
import '../../models.dart';
import '../../theme.dart';
import '../../widgets.dart';

/// Buyer · Paid / Awaiting shipment — step 2: funds held, seller must ship.
class BuyerPaidAwaitingScreen extends StatelessWidget {
  final Deal deal;
  final Future<void> Function() onRefresh;

  const BuyerPaidAwaitingScreen({
    super.key,
    required this.deal,
    required this.onRefresh,
  });

  String? get _paidAt {
    for (final e in deal.events.reversed) {
      if (e.kind == 'paid' && e.createdAt.isNotEmpty) return e.createdAt;
    }
    return null;
  }

  String get _countdown {
    final raw = deal.expiresAt;
    if (raw == null || raw.isEmpty) return '';
    final end = DateTime.tryParse(raw);
    if (end == null) return '';
    final diff = end.difference(DateTime.now());
    if (diff.isNegative) return 'Auto-release due now.';
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return 'Auto-release in ${h}h ${m}m';
  }

  void _receipt(BuildContext context) {
    final paid = _paidAt;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Payment receipt'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              deal.title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Paid ${deal.amountLabel}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Via Chapa · Record #${deal.id}',
              style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
            ),
            if (paid != null) ...[
              const SizedBox(height: 4),
              Text(
                'Received ${paid.replaceAll('T', ' ').split('.').first}',
                style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paid = _paidAt;
    final countdown = _countdown;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BackBar(
              title: 'Deal details',
              actions: [
                IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh),
                  onPressed: onRefresh,
                ),
              ],
            ),
            const StepRail(activeStep: 2),
            Expanded(
              child: RefreshIndicator(
                onRefresh: onRefresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    InfoCard(
                      title: 'PAYMENT RECEIVED',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Paid ${deal.amountLabel}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InfoLine(
                            paid != null
                                ? 'Received ${paid.split('T').first} · funds held in escrow'
                                : 'Funds held in escrow until you confirm inspection',
                          ),
                          InfoLine(
                            'Seller: ${deal.sellerPhone.isNotEmpty
                                ? deal.sellerPhone
                                : deal.sellerId != null
                                ? '#${deal.sellerId}'
                                : 'Unavailable'}',
                          ),
                          InfoLine('Record #${deal.id} · ${deal.title}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const InfoCard(
                      title: 'WAITING FOR SHIPMENT',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InfoLine(
                            'The seller now has to pack your item and ship it, attaching a photo of the parcel as shipping proof.',
                          ),
                          InfoLine(
                            'Once tracking is added you will be asked to inspect the parcel and confirm delivery.',
                          ),
                          InfoLine(
                            'Funds stay locked in escrow until inspection is done.',
                          ),
                        ],
                      ),
                    ),
                    if (countdown.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 16,
                            color: AppColors.placeholder,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            countdown,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SecondaryButton(
                      label: 'Back to list',
                      dark: true,
                      onPressed: () => goHome(context),
                    ),
                  ),
                  GhostLink('View receipt', onPressed: () => _receipt(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
