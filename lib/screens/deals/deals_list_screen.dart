import 'package:flutter/material.dart';

import '../../main.dart';
import '../../models.dart';
import '../../session.dart';
import '../../theme.dart';
import '../../widgets.dart';

/// List screen for both roles. Tabs switch Buying / Selling, header has the
/// bell (notifications) and avatar (profile). Empty state matches the
/// seller empty-list frame: search + create row, card, CTA.
class DealsListScreen extends StatefulWidget {
  final int initialTab;
  const DealsListScreen({super.key, this.initialTab = 0});

  @override
  State<DealsListScreen> createState() => _DealsListScreenState();
}

class _DealsListScreenState extends State<DealsListScreen> {
  int _tab = 0;
  final _search = TextEditingController();
  String _query = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await Session.instance.loadDeals(
        role: _tab == 0 ? 'buying' : 'selling',
        q: _query,
      );
      await Session.instance.loadNotifications();
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Deal> get _visible => Session.instance.deals;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = Session.instance;
    final empty = !_loading && _error == null && _visible.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Text(
                    _tab == 0 ? 'My buying deals' : 'My selling deals',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/notifications'),
                    icon: Badge(
                      isLabelVisible: session.unreadCount > 0,
                      label: Text('${session.unreadCount}'),
                      child: const Icon(Icons.notifications_none,
                          color: AppColors.ink),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AvatarDot(
                    url: session.user?.avatarUrl ?? '',
                    onTap: () => Navigator.of(context).pushNamed('/profile'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.ink),
                      decoration: InputDecoration(
                        hintText: 'Search deals',
                        prefixIcon: const Icon(Icons.search,
                            size: 18, color: AppColors.placeholder),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onSubmitted: (v) {
                        _query = v;
                        _load();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SecondaryButton(
                    label: 'Create',
                    dark: true,
                    onPressed: () async {
                      await Navigator.of(context).pushNamed('/deals/new');
                      _load();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TabPills(
                active: _tab,
                labels: const ['Buying', 'Selling'],
                onChanged: (i) {
                  setState(() => _tab = i);
                  _load();
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.ink))
                  : _error != null
                      ? _ErrorBox(message: _error!, onRetry: _load)
                      : empty
                          ? _EmptyState(
                              role: _tab == 0 ? 'buying' : 'selling',
                              onCreate: () async {
                                await Navigator.of(context)
                                    .pushNamed('/deals/new');
                                _load();
                              },
                            )
                          : RefreshIndicator(
                              color: AppColors.ink,
                              onRefresh: _load,
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                    20, 4, 20, 24),
                                itemCount: _visible.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, i) =>
                                    DealCard(deal: _visible[i]),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card in the list: white, hairline border, status chip top-right,
/// title and meta lines underneath — one component, both tabs.
class DealCard extends StatelessWidget {
  final Deal deal;
  const DealCard({super.key, required this.deal});

  StatusTone get _tone => switch (deal.status) {
        Deal.STATUS_CREATED => StatusTone.dark,
        Deal.STATUS_PAYMENT_FAILED => StatusTone.dark,
        Deal.STATUS_PAID => StatusTone.dark,
        Deal.STATUS_SHIPPED => StatusTone.mid,
        Deal.STATUS_RECEIVED => StatusTone.mid,
        Deal.STATUS_INSPECTING => StatusTone.mid,
        Deal.STATUS_REPORTED => StatusTone.outline,
        Deal.STATUS_RELEASED => StatusTone.light,
        Deal.STATUS_EXPIRED => StatusTone.light,
        _ => StatusTone.outline,
      };

  String get _chipLabel => switch (deal.status) {
        Deal.STATUS_CREATED => 'Created',
        Deal.STATUS_PAYMENT_FAILED => 'Payment failed',
        Deal.STATUS_PAID => deal.isSeller ? 'Safe to ship' : 'Paid',
        Deal.STATUS_SHIPPED => 'Shipped',
        Deal.STATUS_RECEIVED => 'Inspecting',
        Deal.STATUS_INSPECTING => 'Inspecting',
        Deal.STATUS_REPORTED => 'Reported',
        Deal.STATUS_RELEASED => 'Released',
        Deal.STATUS_EXPIRED => 'Expired',
        _ => deal.stepLabel,
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openDeal(context, deal.id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    deal.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                StatusChip(_chipLabel, tone: _tone),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  deal.amountLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '·  escrow held by SafeShip',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.placeholder),
                  ),
                ),
                const Icon(Icons.chevron_right,
                    size: 18, color: AppColors.placeholder),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String role;
  final VoidCallback onCreate;
  const _EmptyState({required this.role, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          children: [
            const Icon(Icons.inbox_outlined,
                size: 44, color: AppColors.chipMid),
            const SizedBox(height: 14),
            Text(
              role == 'selling'
                  ? 'No selling records yet'
                  : 'No buying deals yet',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              role == 'selling'
                  ? 'Create a record and wait for a buyer to pay into escrow.'
                  : 'Deals you claim and pay for will show up here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.inkSoft, height: 1.5),
            ),
            const SizedBox(height: 18),
            if (role == 'selling')
              PrimaryButton(label: 'Create a record', onPressed: onCreate)
            else
              SecondaryButton(label: 'Browse records', dark: true),
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorBox({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined,
                size: 40, color: AppColors.chipMid),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 14),
            SecondaryButton(label: 'Retry', dark: true, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
