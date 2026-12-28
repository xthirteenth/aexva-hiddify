import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/core/logger/ring/log_ring.dart';
import 'package:hiddify/features/home/widget/connection_log_panel.dart';
import 'package:logging/logging.dart';

void main() {
  testWidgets('shows an independent live connection feed with colored severity column', (tester) async {
    final ring = LogRing(1000);
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 220,
            child: ConnectionLogPanel(
              title: 'Logs',
              emptyLabel: 'Empty',
              onOpenLogs: () => opened = true,
              ring: ring,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Empty'), findsOneWidget);
    ring.add(LogRecord(Level.INFO, 'Dialing Mieru', 'core.singbox'));
    ring.add(LogRecord(Level.WARNING, 'TCP timeout', 'app.ConnectionNotifier', Exception('retry')));
    ring.add(LogRecord(Level.INFO, 'Unrelated', 'app.Settings'));
    await tester.pump(const Duration(milliseconds: 401));
    expect(find.text('INFO'), findsOneWidget);
    expect(find.text('WARN'), findsOneWidget);
    expect(find.textContaining('TCP timeout', findRichText: true), findsOneWidget);
    expect(find.textContaining('Exception: retry', findRichText: true), findsOneWidget);
    expect(find.textContaining('Unrelated', findRichText: true), findsNothing);
    expect(tester.widget<Text>(find.text('INFO')).style?.color, const Color(0xFF175EC4));
    expect(tester.widget<Text>(find.text('WARN')).style?.color, const Color(0xFFB91C1C));
    expect(
      tester.getTopLeft(find.text('WARN')).dx,
      lessThan(tester.getTopLeft(find.textContaining('TCP timeout', findRichText: true)).dx),
    );
    await tester.tap(find.byIcon(Icons.open_in_full_rounded));
    expect(opened, isTrue);
    ring.clear();
    await tester.pump(const Duration(milliseconds: 401));
    expect(find.text('Empty'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('fits a compact scrollable home layout without intrinsic viewport errors', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final ring = LogRing(1000)..add(LogRecord(Level.SEVERE, 'Connection failed', 'core.singbox'));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 150,
                        child: ConnectionLogPanel(
                          title: 'Logs',
                          emptyLabel: 'Empty',
                          onOpenLogs: () {},
                          ring: ring,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const SizedBox(height: 150, child: Text('Connect')),
                    const SizedBox(height: 110, child: Text('Region')),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(find.text('Connect')).dy, greaterThan(tester.getTopLeft(find.text('Logs')).dy));
    expect(tester.getTopLeft(find.text('Region')).dy, greaterThan(tester.getTopLeft(find.text('Connect')).dy));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
