import 'package:flutter_slidable/src/action_pane_motions.dart';
import 'package:flutter_slidable/src/actions.dart';
import 'package:flutter_slidable/src/controller.dart';
import 'package:flutter_slidable/src/dismissible_pane.dart';
import 'package:flutter_slidable/src/slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Slidable', () {
    testWidgets('action pane is clipped to a rectangle by default',
        (tester) async {
      const gestureDetectorKey = ValueKey('gesture_detector');
      const startActionPaneKey = ValueKey('start');
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Slidable(
            startActionPane: ActionPane(
              key: startActionPaneKey,
              motion: const BehindMotion(),
              children: [
                SlidableAction(onPressed: (_) {}, icon: Icons.share),
                SlidableAction(onPressed: (_) {}, icon: Icons.delete),
              ],
            ),
            child: Builder(builder: (context) {
              return GestureDetector(
                key: gestureDetectorKey,
                onTap: () {
                  Slidable.of(context)!.openStartActionPane();
                },
              );
            }),
          ),
        ),
      );

      await tester.tap(find.byKey(gestureDetectorKey));
      await tester.pumpAndSettle();

      // The dismissal also builds a ClipRect (with no clipper), so
      // match only the ClipRect that carries our clipper.
      expect(
        find.byWidgetPredicate(
          (w) => w is ClipRect && w.clipper != null,
        ),
        findsOneWidget,
      );
      expect(find.byType(ClipPath), findsNothing);
    });

    testWidgets('action pane is clipped by actionPaneShape when set',
        (tester) async {
      const gestureDetectorKey = ValueKey('gesture_detector');
      const startActionPaneKey = ValueKey('start');
      var tapped = false;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Slidable(
            actionPaneShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            startActionPane: ActionPane(
              key: startActionPaneKey,
              motion: const BehindMotion(),
              children: [
                SlidableAction(
                  onPressed: (_) {
                    tapped = true;
                  },
                  icon: Icons.share,
                ),
                SlidableAction(
                  onPressed: (_) {
                    tapped = true;
                  },
                  icon: Icons.delete,
                ),
              ],
            ),
            child: Builder(builder: (context) {
              return GestureDetector(
                key: gestureDetectorKey,
                onTap: () {
                  Slidable.of(context)!.openStartActionPane();
                },
              );
            }),
          ),
        ),
      );

      await tester.tap(find.byKey(gestureDetectorKey));
      await tester.pumpAndSettle();

      expect(find.byType(ClipPath), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is ClipRect && w.clipper != null,
        ),
        findsNothing,
      );

      // Control: tap inside the revealed strip (left 5% of the pane,
      // mid-height) — the pane widget is full-size but only the left
      // extent is revealed, the rest is under the slid tile.
      final paneRect = tester.getRect(find.byKey(startActionPaneKey));
      final revealedPoint = paneRect.topLeft +
          Offset(paneRect.width * 0.05, paneRect.height / 2);
      await tester.tapAt(revealedPoint);
      await tester.pump();
      expect(tapped, isTrue);

      // The top-left corner is inside the pane rect but outside the
      // 20px rounded shape, so the tap must NOT reach the action.
      tapped = false;
      await tester.tapAt(paneRect.topLeft + const Offset(1, 1));
      await tester.pump();
      expect(tapped, isFalse);
    });

    testWidgets(
      'child should be able to open the horitzontal start action pane',
      (tester) async {
        const gestureDetectorKey = ValueKey('gesture_detector');
        const startActionPaneKey = ValueKey('start');
        const endActionPaneKey = ValueKey('end');
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Slidable(
              startActionPane: ActionPane(
                key: startActionPaneKey,
                motion: const BehindMotion(),
                children: [
                  SlidableAction(onPressed: (_) {}, icon: Icons.share),
                  SlidableAction(onPressed: (_) {}, icon: Icons.delete),
                ],
              ),
              endActionPane: ActionPane(
                key: endActionPaneKey,
                motion: const ScrollMotion(),
                children: [
                  SlidableAction(onPressed: (_) {}, icon: Icons.share),
                  SlidableAction(onPressed: (_) {}, icon: Icons.delete),
                ],
              ),
              child: Builder(
                builder: (context) {
                  return GestureDetector(
                    key: gestureDetectorKey,
                    onTap: () {
                      Slidable.of(context)!.openStartActionPane();
                    },
                  );
                },
              ),
            ),
          ),
        );

        expect(find.byKey(startActionPaneKey), findsNothing);
        expect(find.byKey(endActionPaneKey), findsNothing);

        await tester.tap(find.byKey(gestureDetectorKey));
        await tester.pumpAndSettle();

        expect(find.byKey(startActionPaneKey), findsOneWidget);
        expect(find.byKey(endActionPaneKey), findsNothing);
      },
    );

    testWidgets('child should be able to open the horizontal end action pane', (
      tester,
    ) async {
      const gestureDetectorKey = ValueKey('gesture_detector');
      const startActionPaneKey = ValueKey('start');
      const endActionPaneKey = ValueKey('end');
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Slidable(
            startActionPane: ActionPane(
              key: startActionPaneKey,
              motion: const BehindMotion(),
              children: [
                SlidableAction(onPressed: (_) {}, icon: Icons.share),
                SlidableAction(onPressed: (_) {}, icon: Icons.delete),
              ],
            ),
            endActionPane: ActionPane(
              key: endActionPaneKey,
              motion: const ScrollMotion(),
              children: [
                SlidableAction(onPressed: (_) {}, icon: Icons.share),
                SlidableAction(onPressed: (_) {}, icon: Icons.delete),
              ],
            ),
            child: Builder(
              builder: (context) {
                return GestureDetector(
                  key: gestureDetectorKey,
                  onTap: () {
                    Slidable.of(context)!.openEndActionPane();
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.byKey(startActionPaneKey), findsNothing);
      expect(find.byKey(endActionPaneKey), findsNothing);

      await tester.tap(find.byKey(gestureDetectorKey));
      await tester.pumpAndSettle();

      expect(find.byKey(startActionPaneKey), findsNothing);
      expect(find.byKey(endActionPaneKey), findsOneWidget);
    });

    testWidgets('child should be able to open the vertical start action pane', (
      tester,
    ) async {
      const gestureDetectorKey = ValueKey('gesture_detector');
      const startActionPaneKey = ValueKey('start');
      const endActionPaneKey = ValueKey('end');
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Slidable(
            direction: Axis.vertical,
            startActionPane: ActionPane(
              key: startActionPaneKey,
              motion: const BehindMotion(),
              children: [
                SlidableAction(onPressed: (_) {}, icon: Icons.share),
                SlidableAction(onPressed: (_) {}, icon: Icons.delete),
              ],
            ),
            endActionPane: ActionPane(
              key: endActionPaneKey,
              motion: const ScrollMotion(),
              children: [
                SlidableAction(onPressed: (_) {}, icon: Icons.share),
                SlidableAction(onPressed: (_) {}, icon: Icons.delete),
              ],
            ),
            child: Builder(
              builder: (context) {
                return GestureDetector(
                  key: gestureDetectorKey,
                  onTap: () {
                    Slidable.of(context)!.openStartActionPane();
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.byKey(startActionPaneKey), findsNothing);
      expect(find.byKey(endActionPaneKey), findsNothing);

      await tester.tap(find.byKey(gestureDetectorKey));
      await tester.pumpAndSettle();

      expect(find.byKey(startActionPaneKey), findsOneWidget);
      expect(find.byKey(endActionPaneKey), findsNothing);
    });

    testWidgets('child should be able to open the vertical end action pane', (
      tester,
    ) async {
      const gestureDetectorKey = ValueKey('gesture_detector');
      const startActionPaneKey = ValueKey('start');
      const endActionPaneKey = ValueKey('end');
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Slidable(
            direction: Axis.vertical,
            startActionPane: ActionPane(
              key: startActionPaneKey,
              motion: const BehindMotion(),
              children: [
                SlidableAction(onPressed: (_) {}, icon: Icons.share),
                SlidableAction(onPressed: (_) {}, icon: Icons.delete),
              ],
            ),
            endActionPane: ActionPane(
              key: endActionPaneKey,
              motion: const ScrollMotion(),
              children: [
                SlidableAction(onPressed: (_) {}, icon: Icons.share),
                SlidableAction(onPressed: (_) {}, icon: Icons.delete),
              ],
            ),
            child: Builder(
              builder: (context) {
                return GestureDetector(
                  key: gestureDetectorKey,
                  onTap: () {
                    Slidable.of(context)!.openEndActionPane();
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.byKey(startActionPaneKey), findsNothing);
      expect(find.byKey(endActionPaneKey), findsNothing);

      await tester.tap(find.byKey(gestureDetectorKey));
      await tester.pumpAndSettle();

      expect(find.byKey(startActionPaneKey), findsNothing);
      expect(find.byKey(endActionPaneKey), findsOneWidget);
    });
  });

  testWidgets('cannot drag to show startActionPane if null', (tester) async {
    const gestureDetectorKey = ValueKey('gesture_detector');
    const endActionPaneKey = ValueKey('end');
    const childKey = ValueKey('child');
    final findSlidable = find.byType(Slidable);
    const duration = Duration(milliseconds: 300);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Slidable(
          endActionPane: ActionPane(
            key: endActionPaneKey,
            motion: const ScrollMotion(),
            children: [
              SlidableAction(onPressed: (_) {}, icon: Icons.share),
              SlidableAction(onPressed: (_) {}, icon: Icons.delete),
            ],
          ),
          child: Builder(
            key: childKey,
            builder: (context) {
              return GestureDetector(
                key: gestureDetectorKey,
                onTap: () {
                  Slidable.of(context)!.openEndActionPane();
                },
              );
            },
          ),
        ),
      ),
    );

    expect(tester.getTopLeft(find.byKey(childKey)), const Offset(0, 0));

    await tester.timedDrag(findSlidable, const Offset(50, 0), duration);

    expect(tester.getTopLeft(find.byKey(childKey)), const Offset(0, 0));
  });

  testWidgets('cannot drag to show endActionPane if null', (tester) async {
    const gestureDetectorKey = ValueKey('gesture_detector');
    const startActionPaneKey = ValueKey('start');
    const childKey = ValueKey('child');
    final findSlidable = find.byType(Slidable);
    const duration = Duration(milliseconds: 300);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Slidable(
          startActionPane: ActionPane(
            key: startActionPaneKey,
            motion: const ScrollMotion(),
            children: [
              SlidableAction(onPressed: (_) {}, icon: Icons.share),
              SlidableAction(onPressed: (_) {}, icon: Icons.delete),
            ],
          ),
          child: Builder(
            key: childKey,
            builder: (context) {
              return GestureDetector(
                key: gestureDetectorKey,
                onTap: () {
                  Slidable.of(context)!.openEndActionPane();
                },
              );
            },
          ),
        ),
      ),
    );

    expect(tester.getTopLeft(find.byKey(childKey)), const Offset(0, 0));

    await tester.timedDrag(findSlidable, const Offset(-50, 0), duration);

    expect(tester.getTopLeft(find.byKey(childKey)), const Offset(0, 0));
  });

  testWidgets(
    'locks drawer direction and rubber bands during one horizontal drag',
    (tester) async {
      await _pumpDirectionalLockSlidable(tester);
      final child = find.byKey(_childKey);
      final initialLeft = tester.getTopLeft(child).dx;

      final gesture = await tester.startGesture(tester.getCenter(child));
      await gesture.moveBy(const Offset(-160, 0));
      await tester.pump();

      expect(find.byKey(_endPaneKey), findsOneWidget);
      expect(find.byKey(_startPaneKey), findsNothing);

      await gesture.moveBy(const Offset(220, 0));
      await tester.pump();

      final overdrag = tester.getTopLeft(child).dx - initialLeft;
      expect(find.byKey(_endPaneKey), findsOneWidget);
      expect(find.byKey(_startPaneKey), findsNothing);
      expect(overdrag, greaterThan(0));
      expect(overdrag, lessThanOrEqualTo(_maxRubberBandExtent));

      await gesture.up();
      expect(tester.getTopLeft(child).dx - initialLeft, closeTo(overdrag, 0.1));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final settlingOverdrag = tester.getTopLeft(child).dx - initialLeft;
      expect(settlingOverdrag, greaterThan(0));
      expect(settlingOverdrag, lessThan(overdrag));

      await tester.pumpAndSettle();

      expect(tester.getTopLeft(child).dx, closeTo(initialLeft, 0.1));
      expect(find.byKey(_endPaneKey), findsNothing);
      expect(find.byKey(_startPaneKey), findsNothing);
    },
  );

  testWidgets('can infer the opposite drawer after settling neutral', (
    tester,
  ) async {
    await _pumpDirectionalLockSlidable(tester);
    final child = find.byKey(_childKey);
    final initialLeft = tester.getTopLeft(child).dx;

    final firstGesture = await tester.startGesture(tester.getCenter(child));
    await firstGesture.moveBy(const Offset(-160, 0));
    await tester.pump();
    await firstGesture.moveBy(const Offset(220, 0));
    await tester.pump();
    await firstGesture.up();
    await tester.pumpAndSettle();

    final secondGesture = await tester.startGesture(tester.getCenter(child));
    await secondGesture.moveBy(const Offset(120, 0));
    await tester.pump();

    expect(find.byKey(_startPaneKey), findsOneWidget);
    expect(find.byKey(_endPaneKey), findsNothing);
    expect(tester.getTopLeft(child).dx, greaterThan(initialLeft));

    await secondGesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('keeps an already-open drawer locked while dragging closed', (
    tester,
  ) async {
    await _pumpDirectionalLockSlidable(tester, childOpensEndPane: true);
    final child = find.byKey(_childKey);
    final initialLeft = tester.getTopLeft(child).dx;

    await tester.tap(child);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(child).dx, lessThan(initialLeft));
    expect(find.byKey(_endPaneKey), findsOneWidget);

    final gesture = await tester.startGesture(tester.getCenter(child));
    await gesture.moveBy(const Offset(260, 0));
    await tester.pump();

    final overdrag = tester.getTopLeft(child).dx - initialLeft;
    expect(find.byKey(_endPaneKey), findsOneWidget);
    expect(find.byKey(_startPaneKey), findsNothing);
    expect(overdrag, greaterThan(0));
    expect(overdrag, lessThanOrEqualTo(_maxRubberBandExtent));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('locks drawer intent using text direction in RTL', (
    tester,
  ) async {
    await _pumpDirectionalLockSlidable(
      tester,
      textDirection: TextDirection.rtl,
    );
    final child = find.byKey(_childKey);
    final initialLeft = tester.getTopLeft(child).dx;

    final gesture = await tester.startGesture(tester.getCenter(child));
    await gesture.moveBy(const Offset(-160, 0));
    await tester.pump();

    expect(find.byKey(_startPaneKey), findsOneWidget);
    expect(find.byKey(_endPaneKey), findsNothing);

    await gesture.moveBy(const Offset(220, 0));
    await tester.pump();

    final overdrag = tester.getTopLeft(child).dx - initialLeft;
    expect(find.byKey(_startPaneKey), findsOneWidget);
    expect(find.byKey(_endPaneKey), findsNothing);
    expect(overdrag, greaterThan(0));
    expect(overdrag, lessThanOrEqualTo(_maxRubberBandExtent));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'should work if TextDirection.rtl and only startActionPane is set',
    (tester) async {
      const gestureDetectorKey = ValueKey('gesture_detector');
      const actionPaneKey = ValueKey('action_pane');
      final actionPane = ActionPane(
        key: actionPaneKey,
        motion: const BehindMotion(),
        children: [
          SlidableAction(onPressed: (_) {}, icon: Icons.share),
          SlidableAction(onPressed: (_) {}, icon: Icons.delete),
        ],
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Slidable(
            startActionPane: actionPane,
            child: Builder(
              builder: (context) {
                return GestureDetector(
                  key: gestureDetectorKey,
                  onTap: () {
                    Slidable.of(context)!.openStartActionPane();
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.byKey(actionPaneKey), findsNothing);

      await tester.tap(find.byKey(gestureDetectorKey));
      await tester.pumpAndSettle();

      expect(find.byKey(actionPaneKey), findsOneWidget);
    },
  );

  testWidgets(
    'should work if TextDirection.rtl and only endActionPane is set',
    (tester) async {
      const gestureDetectorKey = ValueKey('gesture_detector');
      const actionPaneKey = ValueKey('action_pane');
      final actionPane = ActionPane(
        key: actionPaneKey,
        motion: const BehindMotion(),
        children: [
          SlidableAction(onPressed: (_) {}, icon: Icons.share),
          SlidableAction(onPressed: (_) {}, icon: Icons.delete),
        ],
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Slidable(
            endActionPane: actionPane,
            child: Builder(
              builder: (context) {
                return GestureDetector(
                  key: gestureDetectorKey,
                  onTap: () {
                    Slidable.of(context)!.openEndActionPane();
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.byKey(actionPaneKey), findsNothing);

      await tester.tap(find.byKey(gestureDetectorKey));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      expect(find.byKey(actionPaneKey), findsOneWidget);
    },
  );
  testWidgets('controller can be replaced without throwing (#523)', (
    tester,
  ) async {
    final controllerA = SlidableController(const TestVSync());
    final controllerB = SlidableController(const TestVSync());
    addTearDown(controllerA.dispose);
    addTearDown(controllerB.dispose);
    const startActionPaneKey = ValueKey('start');

    Widget build(SlidableController? controller) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Slidable(
          controller: controller,
          startActionPane: ActionPane(
            key: startActionPaneKey,
            motion: const BehindMotion(),
            children: [SlidableAction(onPressed: (_) {}, icon: Icons.share)],
          ),
          child: const SizedBox(width: 200, height: 50),
        ),
      );
    }

    // internal -> A -> B -> internal.
    await tester.pumpWidget(build(null));
    await tester.pumpWidget(build(controllerA));
    expect(tester.takeException(), isNull);

    controllerA.openStartActionPane();
    await tester.pumpAndSettle();
    expect(find.byKey(startActionPaneKey), findsOneWidget);

    await tester.pumpWidget(build(controllerB));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(startActionPaneKey), findsNothing);

    controllerB.openStartActionPane();
    await tester.pumpAndSettle();
    expect(find.byKey(startActionPaneKey), findsOneWidget);

    controllerB.close();
    await tester.pumpAndSettle();
    expect(find.byKey(startActionPaneKey), findsNothing);

    await tester.pumpWidget(build(null));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The new internal controller is used by the Slidable.
    final context = tester.element(find.byType(SizedBox));
    final controller = Slidable.of(context)!;
    expect(controller, isNot(controllerA));
    expect(controller, isNot(controllerB));
    controller.openStartActionPane();
    await tester.pumpAndSettle();
    expect(find.byKey(startActionPaneKey), findsOneWidget);
  });

  testWidgets(
    'dismiss called from a SlidableAction with autoClose is not cancelled',
    (tester) async {
      final controller = SlidableController(const TestVSync());
      addTearDown(controller.dispose);
      var dismissed = false;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Slidable(
            controller: controller,
            endActionPane: ActionPane(
              motion: const BehindMotion(),
              children: [
                SlidableAction(
                  onPressed: (context) {
                    Slidable.of(context)!.dismiss(
                      ResizeRequest(
                        const Duration(milliseconds: 300),
                        () => dismissed = true,
                      ),
                    );
                  },
                  icon: Icons.delete,
                ),
              ],
            ),
            child: const SizedBox(width: 200, height: 50),
          ),
        ),
      );

      controller.openEndActionPane();
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();

      expect(dismissed, isTrue);
    },
  );

  group('releasing a still drag', () {
    for (final textDirection in TextDirection.values) {
      for (final isStart in [true, false]) {
        final isPositive = isStart == (textDirection == TextDirection.ltr);
        final sign = isPositive ? 1.0 : -1.0;
        final pane = isStart ? 'start' : 'end';

        testWidgets(
            'uses the thresholds of the $pane action pane '
            'in ${textDirection.name}', (tester) async {
          final controller = SlidableController(const TestVSync());
          addTearDown(controller.dispose);
          final actionPane = ActionPane(
            motion: const BehindMotion(),
            openThreshold: 0.2,
            closeThreshold: 0.4,
            children: [
              SlidableAction(onPressed: (_) {}, icon: Icons.share),
            ],
          );
          await tester.pumpWidget(
            Directionality(
              textDirection: textDirection,
              child: Slidable(
                controller: controller,
                startActionPane: isStart ? actionPane : null,
                endActionPane: isStart ? null : actionPane,
                child: const SizedBox(height: 50),
              ),
            ),
          );

          Future<void> dragBy(double ratio) async {
            final width = tester.getSize(find.byType(Slidable)).width;
            await tester.drag(
              find.byType(Slidable),
              Offset(sign * ratio * width, 0),
            );
            expect(controller.endGesture.value, isA<StillGesture>());
            await tester.pumpAndSettle();
          }

          await dragBy(0.1);
          expect(controller.ratio, 0);

          await dragBy(0.3);
          expect(controller.ratio, sign * 0.5);

          await dragBy(-0.05);
          expect(controller.ratio, sign * 0.5);

          await dragBy(-0.2);
          expect(controller.ratio, 0);
        });
      }
    }
  });

  group('onActionPaneChanged', () {
    Widget build(
      List<ActionPaneType> logs, {
      SlidableController? controller,
      VoidCallback? onDismissed,
    }) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Slidable(
          key: const ValueKey('slidable'),
          controller: controller,
          onActionPaneChanged: logs.add,
          startActionPane: ActionPane(
            motion: const BehindMotion(),
            children: [SlidableAction(onPressed: (_) {}, icon: Icons.share)],
          ),
          endActionPane: ActionPane(
            motion: const BehindMotion(),
            dismissible: onDismissed == null
                ? null
                : DismissiblePane(onDismissed: onDismissed),
            children: [SlidableAction(onPressed: (_) {}, icon: Icons.delete)],
          ),
          child: const SizedBox(height: 50),
        ),
      );
    }

    testWidgets(
      'is called once the action pane is opened or closed by a drag',
      (tester) async {
        final logs = <ActionPaneType>[];
        await tester.pumpWidget(build(logs));

        await tester.drag(find.byType(Slidable), const Offset(-600, 0));
        await tester.pumpAndSettle();
        expect(logs, [ActionPaneType.end]);

        await tester.drag(find.byType(Slidable), const Offset(300, 0));
        await tester.pumpAndSettle();
        expect(logs, [ActionPaneType.end, ActionPaneType.none]);
      },
    );

    testWidgets('is not called when a drag does not open the action pane', (
      tester,
    ) async {
      final logs = <ActionPaneType>[];
      await tester.pumpWidget(build(logs));

      await tester.drag(find.byType(Slidable), const Offset(-100, 0));
      await tester.pumpAndSettle();

      expect(logs, isEmpty);
    });

    testWidgets('is called when the controller moves the Slidable', (
      tester,
    ) async {
      final controller = SlidableController(const TestVSync());
      addTearDown(controller.dispose);
      final logs = <ActionPaneType>[];
      await tester.pumpWidget(build(logs, controller: controller));

      controller.openEndActionPane();
      await tester.pumpAndSettle();
      controller.openEndActionPane();
      await tester.pumpAndSettle();
      expect(logs, [ActionPaneType.end]);

      controller.close();
      await tester.pumpAndSettle();
      controller.openStartActionPane();
      await tester.pumpAndSettle();
      expect(logs, [
        ActionPaneType.end,
        ActionPaneType.none,
        ActionPaneType.start,
      ]);
    });

    testWidgets(
      'reports closed before a new drag opens the opposite action pane',
      (tester) async {
        final controller = SlidableController(const TestVSync());
        addTearDown(controller.dispose);
        final logs = <ActionPaneType>[];
        await tester.pumpWidget(build(logs, controller: controller));

        controller.openStartActionPane();
        await tester.pumpAndSettle();
        await tester.drag(find.byType(Slidable), const Offset(-800, 0));
        await tester.pumpAndSettle();

        expect(logs, [ActionPaneType.start, ActionPaneType.none]);

        await tester.drag(find.byType(Slidable), const Offset(-600, 0));
        await tester.pumpAndSettle();

        expect(logs, [
          ActionPaneType.start,
          ActionPaneType.none,
          ActionPaneType.end,
        ]);
      },
    );

    testWidgets('is not called when the Slidable is dismissed', (tester) async {
      final logs = <ActionPaneType>[];
      var dismissed = false;
      await tester.pumpWidget(build(logs, onDismissed: () => dismissed = true));

      await tester.timedDrag(
        find.byType(Slidable),
        const Offset(-700, 0),
        const Duration(milliseconds: 400),
      );
      await tester.pumpAndSettle();

      expect(dismissed, isTrue);
      expect(logs, isEmpty);
    });
  });
}

const _childKey = ValueKey('direction_lock_child');
const _startPaneKey = ValueKey('direction_lock_start_pane');
const _endPaneKey = ValueKey('direction_lock_end_pane');
const _slidableWidth = 400.0;
const _slidableHeight = 80.0;
const _maxRubberBandExtent = _slidableWidth * 0.08;

Future<void> _pumpDirectionalLockSlidable(
  WidgetTester tester, {
  TextDirection textDirection = TextDirection.ltr,
  bool childOpensEndPane = false,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: textDirection,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: _slidableWidth,
          height: _slidableHeight,
          child: Slidable(
            startActionPane: ActionPane(
              key: _startPaneKey,
              motion: const BehindMotion(),
              children: [
                SlidableAction(onPressed: (_) {}, icon: Icons.archive),
              ],
            ),
            endActionPane: ActionPane(
              key: _endPaneKey,
              motion: const BehindMotion(),
              children: [SlidableAction(onPressed: (_) {}, icon: Icons.delete)],
            ),
            child: Builder(
              builder: (context) {
                const content = ColoredBox(
                  color: Colors.white,
                  child: SizedBox.expand(child: Text('Slide me')),
                );
                if (childOpensEndPane) {
                  return GestureDetector(
                    key: _childKey,
                    onTap: () {
                      Slidable.of(context)!
                          .openEndActionPane(duration: Duration.zero);
                    },
                    child: content,
                  );
                }
                return const SizedBox.expand(key: _childKey, child: content);
              },
            ),
          ),
        ),
      ),
    ),
  );
}
