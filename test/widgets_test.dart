import 'package:escrow_app/theme.dart';
import 'package:escrow_app/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pump(WidgetTester t, Widget w) =>
    t.pumpWidget(MaterialApp(home: Scaffold(body: w)));

void main() {
  testWidgets('PrimaryButton enabled and disabled', (t) async {
    var taps = 0;
    await pump(t, PrimaryButton(label: 'Pay', onPressed: () => taps++));
    await t.tap(find.text('Pay'));
    await pump(t,
        PrimaryButton(label: 'Pay', enabled: false, onPressed: () => taps++));
    await t.tap(find.text('Pay'));
    expect(taps, 1);
  });

  testWidgets('SecondaryButton enabled and disabled', (t) async {
    var taps = 0;
    await pump(t, SecondaryButton(label: 'Join', onPressed: () => taps++));
    await t.tap(find.text('Join'));
    expect(taps, 1);
    await pump(t, const SecondaryButton(label: 'Join'));
    expect(t.widget<FilledButton>(find.byType(FilledButton)).enabled, isFalse);
  });

  testWidgets('GhostLink enabled and disabled', (t) async {
    var taps = 0;
    await pump(t, GhostLink('Resend', onPressed: () => taps++));
    await t.tap(find.text('Resend'));
    expect(taps, 1);
    await pump(t, const GhostLink('Resend'));
    expect(t.widget<TextButton>(find.byType(TextButton)).enabled, isFalse);
  });

  testWidgets('BackBar shows title and calls onBack', (t) async {
    var back = false;
    await pump(t, BackBar(title: 'Record', onBack: () => back = true));
    expect(find.text('Record'), findsOneWidget);
    await t.tap(find.byType(IconButton));
    expect(back, isTrue);
  });

  testWidgets('StatusChip renders all four tones', (t) async {
    await pump(
        t,
        Column(children: [
          for (final tone in StatusTone.values)
            StatusChip(tone.name, tone: tone),
        ]));
    for (final tone in StatusTone.values) {
      expect(find.text(tone.name), findsOneWidget);
    }
  });

  testWidgets('StepRail fills only completed steps', (t) async {
    await pump(t, const StepRail(activeStep: 2));
    Color color(int i) =>
        t.widget<Container>(find.byKey(ValueKey('step-$i'))).color!;
    expect([for (var i = 0; i < 5; i++) color(i)], [
      AppColors.ink,
      AppColors.ink,
      AppColors.chipLight,
      AppColors.chipLight,
      AppColors.chipLight,
    ]);
  });

  testWidgets('InfoCard and InfoLine show their text', (t) async {
    await pump(t, const InfoCard(title: 'Item', child: InfoLine('Shoes')));
    expect(find.text('Item'), findsOneWidget);
    expect(find.text('Shoes'), findsOneWidget);
  });

  testWidgets('ImageSlot tappable and not', (t) async {
    var taps = 0;
    await pump(t, ImageSlot(onTap: () => taps++));
    await t.tap(find.byType(ImageSlot));
    await pump(t, const ImageSlot());
    await t.tap(find.byType(ImageSlot));
    expect(taps, 1);
  });

  testWidgets('UploadSlot empty and attached', (t) async {
    var added = false, removed = false;
    Widget slot(bool attached, {bool removable = true}) => UploadSlot(
          attached: attached,
          imageUrl: '',
          onAttach: () => added = true,
          onRemove: removable ? () => removed = true : null,
        );
    await pump(t, slot(false));
    await t.tap(find.text('Tap to attach a photo'));
    expect(added, isTrue);
    await pump(t, slot(true));
    await t.tap(find.byIcon(Icons.close));
    expect(removed, isTrue);
    await pump(t, slot(true, removable: false));
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('TabPills reports the tapped tab', (t) async {
    int? picked;
    await pump(
        t,
        TabPills(
            active: 0,
            labels: const ['Buying', 'Selling'],
            onChanged: (i) => picked = i));
    await t.tap(find.text('Selling'));
    expect(picked, 1);
  });

  testWidgets('AvatarDot tappable and not', (t) async {
    var taps = 0;
    await pump(t, AvatarDot(onTap: () => taps++));
    await t.tap(find.byType(AvatarDot));
    await pump(t, const AvatarDot());
    await t.tap(find.byType(AvatarDot));
    expect(taps, 1);
  });

  testWidgets('LabelledField enabled and disabled', (t) async {
    for (final on in [true, false]) {
      await pump(
          t, LabelledField(label: 'Price', hint: 'ETB', enabled: on));
      expect(t.widget<TextField>(find.byType(TextField)).enabled, on);
    }
  });

  testWidgets('BottomActionBar note is optional', (t) async {
    await pump(t, const BottomActionBar(note: 'Test mode', child: Text('Go')));
    expect(find.text('Test mode'), findsOneWidget);
    await pump(t, const BottomActionBar(child: Text('Go')));
    expect(find.text('Test mode'), findsNothing);
  });

  testWidgets('MediaViewer closes', (t) async {
    await pump(
        t,
        Builder(
            builder: (c) => TextButton(
                onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(
                    builder: (_) => const MediaViewer(url: ''))),
                child: const Text('open'))));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('Evidence'), findsOneWidget);
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
    expect(find.byType(MediaViewer), findsNothing);
  });

  testWidgets('showAppSnack shows the message', (t) async {
    await pump(
        t,
        Builder(
            builder: (c) => TextButton(
                onPressed: () => showAppSnack(c, 'Saved'),
                child: const Text('go'))));
    await t.tap(find.text('go'));
    await t.pump();
    expect(find.text('Saved'), findsOneWidget);
  });
}
