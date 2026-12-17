import 'package:material_ui/material_ui.dart';

import '../services/purchase_service.dart';
import '../theme/metro_theme.dart';

/// Go Premium: the two ways to unlock Premium, in plain words.
///
/// - Monthly: $0.99 a month, first 7 days free. (The free trial is set up
///   on the subscription in Google Play Console, not in this code.)
/// - Lifetime: $10 once, yours forever.
///
/// Until the products exist in Play Console, the screen says "Premium is
/// coming soon" and shows no buy buttons — the free app keeps working.
class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key, required this.purchaseService});

  final PurchaseService purchaseService;

  static void open(BuildContext context, PurchaseService service) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaywallScreen(purchaseService: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = purchaseService;
    final palette = context.metro;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.foreground),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'premium',
          style: TextStyle(
            color: palette.foreground,
            fontSize: 34,
            fontWeight: FontWeight.w300,
          ),
        ),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: service.isPremium,
          builder: (context, isPremium, _) {
            if (isPremium) return _buildPremiumState(context);
            return _buildOffer(context, service);
          },
        ),
      ),
    );
  }

  Widget _buildPremiumState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            color: context.metro.accent,
            child: Icon(Icons.star, color: context.metro.onAccent, size: 44),
          ),
          const SizedBox(height: 20),
          Text(
            "You're Premium!",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w300,
              color: context.metro.foreground,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Thank you! You have unlimited cities, the full 10-day forecast, '
            'the live radar, snarky weather dialogue, and severe weather '
            'alerts.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: context.metro.muted),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text('Done', style: TextStyle(fontSize: 17)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOffer(BuildContext context, PurchaseService service) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Get the most out of your weather.',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w300,
              color: context.metro.foreground,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Premium unlocks unlimited saved cities, the full 10-day forecast, '
            'the live radar, snarky weather dialogue, and severe weather '
            'alerts. '
            'Current weather and the hourly forecast stay free.',
            style: TextStyle(fontSize: 16, color: context.metro.muted),
          ),
          const SizedBox(height: 20),
          ValueListenableBuilder<bool>(
            valueListenable: service.productsReady,
            builder: (context, productsReady, _) {
              if (!productsReady) return _buildComingSoon(context);
              return Column(
                children: [
                  _buildOptionCard(
                    context: context,
                    service: service,
                    title: 'Monthly',
                    price: service.monthlyPrice ?? '\$0.99',
                    priceSuffix: '/month',
                    points: const [
                      'First 7 days free',
                      'Then \$0.99 a month',
                      'Cancel anytime',
                    ],
                    buttonLabel: 'Start free trial',
                    onBuy: () => _buy(context, service, true),
                  ),
                  const SizedBox(height: 14),
                  _buildOptionCard(
                    context: context,
                    service: service,
                    title: 'Lifetime',
                    price: service.lifetimePrice ?? '\$10',
                    priceSuffix: 'once',
                    points: const [
                      'Pay once, yours forever',
                      'No monthly payments',
                      'Same Premium as monthly',
                    ],
                    buttonLabel: 'Buy lifetime',
                    onBuy: () => _buy(context, service, false),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder<bool>(
            valueListenable: service.purchaseInProgress,
            builder: (context, inProgress, _) {
              if (!inProgress) return const SizedBox.shrink();
              return Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Working with the store…',
                      style: TextStyle(color: context.metro.foreground),
                    ),
                  ],
                ),
              );
            },
          ),
          ValueListenableBuilder<String?>(
            valueListenable: service.lastError,
            builder: (context, error, _) {
              if (error == null || error.isEmpty) {
                return const SizedBox.shrink();
              }
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.metro.tile,
                  border: const Border(
                    left: BorderSide(color: Color(0xFFD32F2F), width: 5),
                  ),
                ),
                child: Text(
                  error,
                  style: TextStyle(
                    fontSize: 15,
                    color: context.metro.foreground,
                  ),
                ),
              );
            },
          ),
          Center(
            child: TextButton(
              onPressed: () => _restore(context, service),
              child: const Text('Restore purchases'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Payments go through Google Play. No ads in this app, ever.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: context.metro.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildComingSoon(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: context.metro.tile),
      child: Column(
        children: [
          Icon(Icons.hourglass_top, size: 36, color: context.metro.accent),
          const SizedBox(height: 10),
          Text(
            'Premium is coming soon',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: context.metro.foreground,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Premium is not in the store yet. Everything free keeps working — '
            'check back soon.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: context.metro.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required BuildContext context,
    required PurchaseService service,
    required String title,
    required String price,
    required String priceSuffix,
    required List<String> points,
    required String buttonLabel,
    required VoidCallback onBuy,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.metro.tile,
        border: Border(
          top: BorderSide(color: context.metro.accent, width: 5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: context.metro.foreground,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                price,
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w200,
                  color: context.metro.foreground,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                priceSuffix,
                style: TextStyle(fontSize: 16, color: context.metro.muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final point in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(Icons.check, size: 18, color: context.metro.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      point,
                      style: TextStyle(
                        fontSize: 16,
                        color: context.metro.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          ValueListenableBuilder<bool>(
            valueListenable: service.purchaseInProgress,
            builder: (context, inProgress, _) {
              return SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: inProgress ? null : onBuy,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child:
                        Text(buttonLabel, style: const TextStyle(fontSize: 16)),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _buy(
      BuildContext context, PurchaseService service, bool monthly) async {
    final ok =
        monthly ? await service.buyMonthly() : await service.buyLifetime();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Premium isn't available right now. Try again later."),
        ),
      );
    }
  }

  Future<void> _restore(BuildContext context, PurchaseService service) async {
    final found = await service.restorePurchases();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(found
            ? "Welcome back — you're Premium!"
            : 'Nothing to restore on this account.'),
      ),
    );
  }
}
