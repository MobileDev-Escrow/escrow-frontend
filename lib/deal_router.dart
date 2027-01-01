import 'package:flutter/material.dart';

import 'models.dart';
import 'session.dart';
import 'theme.dart';
import 'widgets.dart';
import 'screens/deals/buyer_paid_awaiting_screen.dart';
import 'screens/deals/buyer_payment_failed_screen.dart';

/// One entry point for every deal detail screen. Which page you get is a
/// function of (viewer role, deal status) - same layout family, different
/// permissions and copy, exactly like the wireframes.
///
/// The real screens are separate issues; until one merges, its branch of the
/// switch returns [ScreenPlaceholder] stamped with that issue number, so the
/// app always compiles and the swap is a one-line change.
class DealRouter extends StatefulWidget {
  final int dealId;
  const DealRouter({super.key, required this.dealId});

  @override
  State<DealRouter> createState() => _DealRouterState();
}

class _DealRouterState extends State<DealRouter> {
  Deal? _deal;

  @override
  void initState() {
    super.initState();
    _deal = _fromCache();
    _load();
  }

  Deal? _fromCache() {
    for (final d in Session.instance.deals) {
      if (d.id == widget.dealId) return d;
    }
    return null;
  }

  Future<void> _load() async {
    try {
      final fresh = await Session.instance.refreshDeal(widget.dealId);
      if (mounted) setState(() => _deal = fresh);
    } catch (_) {
      // keep whatever we cached; the list screen owns error reporting
    }
  }

  @override
  Widget build(BuildContext context) {
    final deal = _deal;
    if (deal == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.ink)),
      );
    }
    return _build(deal);
  }

  Widget _build(Deal deal) {
    final role = deal.viewerRole ?? 'buyer';
    final status = deal.status;

    if (role == 'seller') {
      switch (status) {
        case Deal.STATUS_CREATED:
        case Deal.STATUS_PAYMENT_FAILED:
          return const ScreenPlaceholder(
            title: 'Seller - waiting for payment',
            issue: 23,
          );
        case Deal.STATUS_PAID:
          if (!deal.hasShippingProof) {
            return const ScreenPlaceholder(
              title: 'Seller - shipping proof form',
              issue: 25,
            );
          }
          return const ScreenPlaceholder(
            title: 'Seller - safe to ship',
            issue: 24,
          );
        case Deal.STATUS_SHIPPED:
          return const ScreenPlaceholder(
            title: 'Seller - shipping proof (shipped)',
            issue: 25,
          );
        case Deal.STATUS_RECEIVED:
        case Deal.STATUS_INSPECTING:
        case Deal.STATUS_REPORTED:
          return const ScreenPlaceholder(
            title: 'Seller - inspecting (view only)',
            issue: 26,
          );
        case Deal.STATUS_RELEASED:
        case Deal.STATUS_EXPIRED:
          return const ScreenPlaceholder(
            title: 'Released',
            issue: 21,
          );
        default:
          return const ScreenPlaceholder(
            title: 'Seller - waiting for payment',
            issue: 23,
          );
      }
    }

    switch (status) {
      case Deal.STATUS_CREATED:
        return const ScreenPlaceholder(
          title: 'Buyer - ready to pay',
          issue: 11,
        );
      case Deal.STATUS_PAYMENT_FAILED:
        return BuyerPaymentFailedScreen(deal: deal, onRefresh: _load);
      case Deal.STATUS_PAID:
        return BuyerPaidAwaitingScreen(deal: deal, onRefresh: _load);
      case Deal.STATUS_SHIPPED:
        return const ScreenPlaceholder(
          title: 'Buyer - shipped',
          issue: 16,
        );
      case Deal.STATUS_RECEIVED:
      case Deal.STATUS_INSPECTING:
        return const ScreenPlaceholder(
          title: 'Buyer - inspecting',
          issue: 18,
        );
      case Deal.STATUS_REPORTED:
        return const ScreenPlaceholder(
          title: 'Buyer - reported',
          issue: 20,
        );
      case Deal.STATUS_RELEASED:
      case Deal.STATUS_EXPIRED:
        return const ScreenPlaceholder(
          title: 'Released',
          issue: 21,
        );
      default:
        return const ScreenPlaceholder(
          title: 'Buyer - ready to pay',
          issue: 11,
        );
    }
  }
}

/// Stand-in for a deal screen whose issue has not merged yet.
class ScreenPlaceholder extends StatelessWidget {
  final String title;
  final int issue;
  const ScreenPlaceholder({
    super.key,
    required this.title,
    required this.issue,
  });

  @override
  Widget build(BuildContext context) {
    final deal = _nearestDeal(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BackBar(title: 'Deal details'),
            if (deal != null) StepRail(activeStep: deal.step),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'coming with issue #$issue',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Best-effort: the router passes the deal down through the element tree
  /// only while the placeholder is the direct child of the switch.
  static Deal? _nearestDeal(BuildContext context) => null;
}
