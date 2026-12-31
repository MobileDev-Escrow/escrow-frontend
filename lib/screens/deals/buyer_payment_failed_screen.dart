import 'package:flutter/material.dart';

import '../../models.dart';
import '../../theme.dart';
import '../../widgets.dart';

/// Buyer · Payment unsuccessful — step 1 error state with a retry into Chapa.
class BuyerPaymentFailedScreen extends StatefulWidget {
  final Deal deal;
  final Future<void> Function() onRefresh;

  const BuyerPaymentFailedScreen({
    super.key,
    required this.deal,
    required this.onRefresh,
  });

  @override
  State<BuyerPaymentFailedScreen> createState() =>
      _BuyerPaymentFailedScreenState();
}

class _BuyerPaymentFailedScreenState extends State<BuyerPaymentFailedScreen> {
  Deal get deal => widget.deal;

  String get _reason {
    for (final e in deal.events.reversed) {
      if (e.kind == 'payment_failed' && e.message.isNotEmpty) {
        return e.message;
      }
    }
    return 'The payment did not go through. Nothing was charged and no funds are held in escrow.';
  }

  // #12 is not merged yet, so retry cannot open Chapa.
  void _retry() => showAppSnack(context, 'Retry is not connected yet.');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BackBar(title: 'Deal details'),
            const StepRail(activeStep: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      border: Border.all(color: AppColors.danger, width: 1.4),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.error_outline,
                                size: 22, color: AppColors.danger),
                            const SizedBox(width: 10),
                            const Text(
                              'Payment unsuccessful',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _reason,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: AppColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Record #${deal.id} · ${deal.statusView}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.placeholder,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  InfoCard(
                    title: 'PAY ${deal.amountLabel} AGAIN',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const InfoLine(
                          'Your last Chapa attempt did not settle, so nothing is held in escrow. Your deal stays open and ready to pay.',
                        ),
                        const InfoLine(
                          'You can retry as many times as you need — Telebirr, CBE Birr and bank cards are all accepted.',
                        ),
                        InfoLine('Created ${deal.createdAt.split('T').first}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            BottomActionBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryButton(
                    label: 'Retry payment',
                    onPressed: _retry,
                  ),
                  GhostLink('Back to list', onPressed: () => Navigator.of(context).pop()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
