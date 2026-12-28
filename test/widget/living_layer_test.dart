import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/environment/environment_quality.dart';
import 'package:lexicon_realms/core/environment/living_layer.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/environment/scenery_renderer.dart';

void main() {
  test('quality changes adjust the repaint budget without retiming the world', () {
    final clock = SceneClock();
    var paints = 0;
    clock.addListener(() => paints++);
    clock.advance(Duration.zero);
    var now = Duration.zero;
    for (final preset in [EnvironmentQuality.low, EnvironmentQuality.medium,
        EnvironmentQuality.high, EnvironmentQuality.ultra]) {
      clock.quality = preset;
      clock.refreshRate = 120;
      final start = clock.seconds;
      paints = 0;
      for (var i = 0; i < 120; i++) {
        now += const Duration(microseconds: 8333);
        clock.advance(now);
      }
      expect(clock.seconds - start, closeTo(1, .001));
      expect(paints, closeTo(preset.rate(1, 120), 1));
    }
    clock.dispose();
  });

  test('frame pressure fades optional effects and recovers without phase resets', () {
    final clock = SceneClock();
    var now = Duration.zero;
    void run(int n, int ms) {
      for (var i = 0; i < n; i++) {
        now += Duration(milliseconds: ms);
        clock.advance(now);
      }
    }

    run(80, 36);
    expect(clock.density, closeTo(.45, .001));
    final phase = clock.seconds;
    clock.suspend();
    run(1, 15000);
    expect(clock.seconds, phase);
    run(600, 16);
    expect(clock.density, closeTo(1, .001));
    run(150, 20);
    expect(clock.density, lessThan(.6));
    run(600, 16);
    clock.refreshRate = 120;
    run(300, 8);
    expect(clock.density, 1);
    clock.dispose();
  });

  test('panels keep the two banks intact at every channel width', () {
    for (final width in [492.0, 900.0, 1812.0]) {
      expect(SceneryRenderer.panelX(.5, width), closeTo(width / 2, .001));
      expect(SceneryRenderer.panelX(80 / 492, width), closeTo(80, .001));
      expect(SceneryRenderer.panelX(420 / 492, width), closeTo(width - 72, .001));
    }
  });

  LivingPainter? painter(WidgetTester tester, Finder layer) => tester
      .widget<CustomPaint>(find.descendant(of: layer, matching: find.byType(CustomPaint)))
      .painter as LivingPainter?;

  testWidgets('resize, scene changes, pause, hidden tabs and reduced motion', (tester) async {
    Future<void> mount({bool visible = true, bool still = false, bool active = true,
        Scenery profile = nightSky, double width = 300}) => tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: TickerMode(
          enabled: visible,
          child: Center(child: SizedBox(
            width: width,
            height: 300,
            child: LivingLayer(profile: profile, enabled: active),
          )),
        ),
      ),
    );
    final layer = find.byType(LivingLayer);
    await mount();
    final initial = painter(tester, layer)!;
    final clock = initial.clock;
    const frame = Duration(milliseconds: 16);
    await tester.pump(frame);
    await tester.pump(frame);
    expect(clock.seconds, greaterThan(0));
    await mount(width: 580);
    expect(painter(tester, layer)!.renderer, same(initial.renderer));
    await mount(profile: daySky);
    expect(painter(tester, layer)!.clock, same(clock));
    expect(painter(tester, layer)!.renderer.profile, same(daySky));
    await mount(visible: false);
    final phase = clock.seconds;
    await tester.pump(const Duration(seconds: 5));
    await mount(active: false);
    await tester.pump(frame);
    await mount(still: true);
    expect(painter(tester, layer), isNull);
    expect(clock.seconds, phase);
    await mount();
    await tester.pump(frame);
    await tester.pump(frame);
    expect(clock.seconds, closeTo(phase + .016, .0001));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    final inactive = clock.seconds;
    await tester.pump(const Duration(seconds: 30));
    expect(clock.seconds, inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(frame);
    await tester.pump(frame);
    expect(clock.seconds, closeTo(inactive + .016, .0001));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('only visible scroll panels spend animation frames', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: SingleChildScrollView(
        controller: controller,
        child: const Column(children: [
          SizedBox(height: 700, child: LivingLayer(profile: daySky)),
          SizedBox(height: 700, child: LivingLayer(profile: nightSky)),
        ]),
      ),
    ));
    final layers = find.byType(LivingLayer);
    final a = painter(tester, layers.first)!.clock;
    final b = painter(tester, layers.last)!.clock;
    const frame = Duration(milliseconds: 16);
    await tester.pump(frame);
    await tester.pump(frame);
    expect(a.seconds, greaterThan(0));
    expect(b.seconds, 0);
    controller.jumpTo(750);
    await tester.pump(frame);
    final phase = a.seconds;
    await tester.pump(frame);
    await tester.pump(frame);
    expect(a.seconds, phase);
    expect(b.seconds, greaterThan(0));
  });
}
