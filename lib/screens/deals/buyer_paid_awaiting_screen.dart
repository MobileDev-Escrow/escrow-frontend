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

  Widget _detail(String label, String value) => Row(
    children: [
      Text(label, style: const TextStyle(color: AppColors.inkSoft)),
      const SizedBox(width: 16),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );

  void _receipt(BuildContext context) {
    final paid = DateTime.tryParse(_paidAt ?? '')?.toLocal();
    final format = MaterialLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: Color(0xff147468),
                size: 32,
              ),
              const SizedBox(height: 12),
              const Text(
                'Payment receipt',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                deal.amountLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff123943),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                deal.title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.inkSoft),
              ),
              const Divider(height: 40),
              _detail('Record', '#${deal.id}'),
              const SizedBox(height: 14),
              _detail('Method', 'Chapa'),
              if (paid != null) ...[
                const SizedBox(height: 14),
                _detail(
                  'Paid on',
                  '${format.formatMediumDate(paid)} · ${format.formatTimeOfDay(TimeOfDay.fromDateTime(paid))}',
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: SecondaryButton(
                  label: 'Close',
                  dark: true,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paid = DateTime.tryParse(_paidAt ?? '')?.toLocal();
    return Scaffold(
      backgroundColor: Colors.white,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  for (final step in StepRail.defaultLabels.indexed)
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: step.$1 < 2
                                  ? const Color(0xff147468)
                                  : AppColors.line,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            step.$2,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: step.$1 == 1
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: step.$1 < 2
                                  ? const Color(0xff125c54)
                                  : AppColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: onRefresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    const Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Color(0xffe4f5f0),
                          foregroundColor: Color(0xff147468),
                          child: Icon(Icons.local_shipping_outlined),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Awaiting shipment',
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xff123943),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.lock_outline,
                                size: 16,
                                color: Color(0xff98ead7),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Held in escrow',
                                style: TextStyle(
                                  color: Color(0xff98ead7),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            deal.amountLabel,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Divider(height: 28, color: Color(0xff396069)),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  deal.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '#${deal.id}',
                                style: const TextStyle(
                                  color: Color(0xffc6dcdc),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (paid != null) ...[
                      _detail(
                        'Paid on',
                        MaterialLocalizations.of(context)
                            .formatMediumDate(paid),
                      ),
                      const SizedBox(height: 16),
                    ],
                    _detail(
                      'Seller',
                      deal.sellerPhone.isNotEmpty
                          ? deal.sellerPhone
                          : deal.sellerId != null
                          ? '#${deal.sellerId}'
                          : 'Unavailable',
                    ),

                    const Divider(height: 40),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 20,
                          color: AppColors.inkSoft,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '24h to inspect after you confirm delivery.',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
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
