# flutter_slidable

![A list whose items slide to reveal Pin, Share, Archive and Delete actions][banner]

[![Pub version](https://img.shields.io/pub/v/flutter_slidable?color=2A9D8F)][pub] [![Likes](https://img.shields.io/pub/likes/flutter_slidable?color=2A9D8F)][pub] [![Downloads](https://img.shields.io/pub/dm/flutter_slidable?color=2A9D8F)][pub] [![Sponsor](https://img.shields.io/badge/sponsor-%E2%9D%A4-E76F51)][sponsor]

**Add swipe actions to any widget.** Swipe a list item to reveal actions on either side, or keep swiping to dismiss it.

[<img src="https://raw.githubusercontent.com/letsar/flutter_slidable/assets/flutter_favorite.png" width="28" align="center" alt="" />][flutter_favorite] It is a [Flutter Favorite][flutter_favorite] package.

- **Two sides**: a start and an end action pane, horizontally or vertically, with right-to-left support.
- **Four built-in motions**, and you can write your own.
- **Dismissible**, with an optional confirmation.
- **Well-behaved in lists**: closes when the list scrolls, when an action is tapped, or when another item opens if you want.
- **Controllable from code** with a `SlidableController`.

## Installation

```shell
flutter pub add flutter_slidable
```

Version 5 requires Flutter 3.47 and an app that uses [`material_ui`](https://pub.dev/packages/material_ui). Coming from an older version? Read the [migration guide][migration].

## Quick start

Wrap your list item in a `Slidable`, and give it an action pane:

```dart
Slidable(
  endActionPane: ActionPane(
    motion: const DrawerMotion(),
    children: [
      SlidableAction(
        onPressed: (context) => archive(mail),
        backgroundColor: const Color(0xFFF4A261),
        foregroundColor: Colors.white,
        icon: Icons.archive,
        label: 'Archive',
      ),
      SlidableAction(
        onPressed: (context) => delete(mail),
        backgroundColor: const Color(0xFFE76F51),
        foregroundColor: Colors.white,
        icon: Icons.delete,
        label: 'Delete',
      ),
    ],
  ),
  child: ListTile(title: Text(mail.title)),
)
```

`endActionPane` is revealed by swiping towards the start (to the left in English). Use `startActionPane` for the other side, or both.

## Choose a motion

The `motion` of an `ActionPane` defines how its actions appear:

| `BehindMotion` | `DrawerMotion` |
| :---: | :---: |
| ![Behind motion][behind_motion] | ![Drawer motion][drawer_motion] |
| The actions stay in place, behind the item. | The actions open like drawers. |
| **`ScrollMotion`** | **`StretchMotion`** |
| ![Scroll motion][scroll_motion] | ![Stretch motion][stretch_motion] |
| The actions follow the item. | The actions stretch as the item moves. |

## Recipes

### Swipe to dismiss

Add a `DismissiblePane` to the pane, and a `key` to the `Slidable`. Remove the item from your data in `onDismissed`.

```dart
Slidable(
  key: ValueKey(mail.id),
  endActionPane: ActionPane(
    motion: const ScrollMotion(),
    dismissible: DismissiblePane(
      onDismissed: () => delete(mail),
      // Optional: ask before dismissing.
      confirmDismiss: () => askConfirmation(context),
      closeOnCancel: true,
    ),
    children: [
      SlidableAction(
        onPressed: (context) => delete(mail),
        icon: Icons.delete,
        label: 'Delete',
      ),
    ],
  ),
  child: ListTile(title: Text(mail.title)),
)
```

### Keep only one item open

Wrap the list in a `SlidableAutoCloseBehavior`, and give the same `groupTag` to its items:

```dart
SlidableAutoCloseBehavior(
  child: ListView.builder(
    itemCount: mails.length,
    itemBuilder: (context, index) => Slidable(
      groupTag: 'mails',
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (context) => archive(mails[index]),
            icon: Icons.archive,
          ),
        ],
      ),
      child: ListTile(title: Text(mails[index].title)),
    ),
  ),
)
```

### Open and close from code

Create a `SlidableController` in a `State` with a ticker provider:

```dart
class MailTile extends StatefulWidget {
  const MailTile({super.key});

  @override
  State<MailTile> createState() => _MailTileState();
}

class _MailTileState extends State<MailTile>
    with SingleTickerProviderStateMixin {
  late final controller = SlidableController(this);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Slidable(
      controller: controller,
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(onPressed: (context) {}, icon: Icons.archive),
        ],
      ),
      child: ListTile(
        title: const Text('Tap the icon to see the actions'),
        trailing: IconButton(
          icon: const Icon(Icons.more_horiz),
          onPressed: () => controller.openEndActionPane(),
        ),
      ),
    );
  }
}
```

The controller also has `openStartActionPane()`, `close()` and `dismiss()`. Below a `Slidable`, get its controller with `Slidable.of(context)`.

### Draw your own actions

`SlidableAction` shows an icon, a label or both. For anything else, use a `CustomSlidableAction`:

```dart
CustomSlidableAction(
  onPressed: (context) => archive(mail),
  backgroundColor: Colors.teal,
  child: const CircleAvatar(child: Icon(Icons.archive)),
)
```

## Main parameters

| Widget | Parameter | What it does |
| --- | --- | --- |
| `Slidable` | `enabled` | Turns the swipe on or off. |
| | `direction` | Slides horizontally (default) or vertically. |
| | `closeOnScroll` | Closes when the enclosing list scrolls. `true` by default. |
| | `actionPaneShape` | Clips the actions to a shape, for example rounded corners. |
| | `onActionPaneChanged` | Called when a pane has finished opening or closing. |
| `ActionPane` | `extentRatio` | Size of the pane relative to the item. `0.5` by default. |
| | `openThreshold`, `closeThreshold` | How far to drag before it opens or closes. |
| `SlidableAction` | `flex` | Size of the action relative to its siblings. |
| | `autoClose` | Closes the pane after a tap. `true` by default. |

More questions? See the [FAQ][faq], the [API reference][api] and the [example app][example].

## Support this package

I'm [Romain](https://github.com/letsar), and I maintain this package in my free time. If it saves time for you or your company, you can [sponsor me on GitHub][sponsor] or [buy me a coffee][coffee]. It gives me more time to answer issues, review pull requests and keep up with new Flutter versions.

You may also like my other packages: [flutter_staggered_grid_view](https://pub.dev/packages/flutter_staggered_grid_view) (masonry, quilted and other grids), [flutter_sticky_header](https://pub.dev/packages/flutter_sticky_header) (sticky headers for slivers), [gap](https://pub.dev/packages/gap) (space between widgets), [overflow_view](https://pub.dev/packages/overflow_view) (show what fits, count the rest).

## Contributing

Found a bug or missing a feature? [Open an issue][issues]. [Pull requests][pulls] are welcome too. The [changelog][changelog] lists what is new in each version.

<!-- Links -->
[banner]: https://raw.githubusercontent.com/letsar/flutter_slidable/assets/banner.gif
[pub]: https://pub.dev/packages/flutter_slidable
[api]: https://pub.dev/documentation/flutter_slidable/latest/
[example]: https://github.com/letsar/flutter_slidable/tree/master/example
[changelog]: https://github.com/letsar/flutter_slidable/blob/master/CHANGELOG.md
[issues]: https://github.com/letsar/flutter_slidable/issues
[pulls]: https://github.com/letsar/flutter_slidable/pulls
[sponsor]: https://github.com/sponsors/letsar
[coffee]: https://www.buymeacoffee.com/romainrastel
[flutter_favorite]: https://docs.flutter.dev/packages-and-plugins/favorites
[migration]: https://github.com/letsar/flutter_slidable/blob/master/MIGRATION.md
[faq]: https://github.com/letsar/flutter_slidable/wiki/FAQ
[behind_motion]: https://raw.githubusercontent.com/letsar/flutter_slidable/assets/motion_behind.gif
[drawer_motion]: https://raw.githubusercontent.com/letsar/flutter_slidable/assets/motion_drawer.gif
[scroll_motion]: https://raw.githubusercontent.com/letsar/flutter_slidable/assets/motion_scroll.gif
[stretch_motion]: https://raw.githubusercontent.com/letsar/flutter_slidable/assets/motion_stretch.gif
