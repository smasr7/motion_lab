# Motion Lab — Lab Notes

## Part 1 · Setup and the ten types

**1. First question in the Flutter animations decision tree (`docs.flutter.dev/ui/animations`):**
"Is your animation more like a drawing, or is it more like code?" (In the code-based branch, the first question separating implicit vs explicit is whether you need fine-grained control like repeating forever, discontinuous transitions, or coordinating multiple widgets together—if yes, go explicit; otherwise start with built-in implicit widgets.)

**2. Which three rows in T2 are really uses of a controller (explicit) even though you may not create one yourself?**
- **3 · Pre-canned** (`OpenContainer`, `FadeThroughTransition` from the `animations` package drive transitions with internal route/switcher controllers)
- **8 · Shared element** (`Hero` rides on the `Navigator` route's `AnimationController`)
- **10 · Animated list** (`AnimatedList` / `AnimatedGrid` create and pass an `AnimationController` per inserted/removed item)

**3. With `timeDilation = 5.0`, which built-in animation that we did not write also became slow?**
The `MaterialPageRoute` push/pop screen transition when opening a demo from the list (and also the `InkWell` ripple effect on the `ListTile` tap).

## Part 2 · Implicit and tween animations

**T4 (`Curves.easeOutBack`):**
Putting `Curves.easeOutBack` on `AnimatedAlign` makes the chip slightly overshoot its target edge and then pull back into place, which gives it a snappy, elastic feel compared to `easeInOut`.

**T5 (Removing `ValueKey` from `AnimatedSwitcher`):**
Without `ValueKey(_count)`, Flutter sees the same widget type (`Text`) at the same slot, so `AnimatedSwitcher` treats it as an update to the existing child instead of a replacement. The number snaps immediately with no fade or scale transition.

**1. Tap the FAB twice quickly while the box is growing. Does it jump, restart or turn around? What does that tell you about where an implicit animation starts?**
It smoothly turns around in place from whatever size and colour it had at the moment of the second tap. That shows an implicit widget always starts from its *current* animated value, not from the original start value.

**2. Change `begin: 0` to `begin: 0.5` in the tween demo. Restart the screen, then tap. When is `begin` used, and when is it ignored?**
`begin` is only used on the very first build (so on restart, the logo starts halfway at 0.5 and animates to `_target = 0`). On every subsequent tap, `begin` is ignored and `TweenAnimationBuilder` interpolates from its current value to the new `end`.

**3. Which curve in T6 makes the logo go past its end point and come back? Is it still a tween between two values?**
`Curves.elasticOut` pushes the curve output past `1.0` (and slightly below `0.0` in reverse) before settling back to the target. Yes, it is still a tween between two values—the `Tween` simply evaluates `begin + (end - begin) * t`, and when the curve returns `t > 1.0`, the tween extrapolates past `end`.

## Part 3 · Explicit, staggered and physics animations

**1. Press Repeat, comment out `_controller.dispose()` and go back to the home list. What error appears in the console, and which line of yours causes it?**
Flutter throws a `FlutterError`:
`_ExplicitDemoState was disposed with an active Ticker. _ExplicitDemoState created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was still active.`
The error points to the `AnimationController(vsync: this, ...)` line that created the ticker without disposing it in `dispose()`.

**2. Change `damping: 12` to `damping: 30`. Describe the difference. Critical damping is $2 \times \sqrt{\text{stiffness} \times \text{mass}}$: which value of damping gives no overshoot at all?**
With `damping: 12`, the card is underdamped—it overshoots the center and oscillates a couple of times before settling. With `damping: 30`, it is overdamped and slides back smoothly without bouncing past the center.
For `mass = 1` and `stiffness = 180`, critical damping is $2 \times \sqrt{180 \times 1} \approx 26.83$, so any damping $\ge 26.83$ (such as `26.84` or `27`) gives no overshoot at all.

**3. Which two parts of the staggered animation run at the same time? Change the intervals so every part runs strictly after the previous one.**
In the sample, `_width` (`0.25..0.60`) overlaps with `_radius` (`0.50..0.80`) between `0.50` and `0.60`, and `_radius` (`0.50..0.80`) also overlaps with `_color` (`0.75..1.0`) between `0.75` and `0.80`. To make all four run strictly back-to-back with no overlap, use `Interval(0.0, 0.25)`, `Interval(0.25, 0.50)`, `Interval(0.50, 0.75)`, and `Interval(0.75, 1.0)`.

**4. Why does the sample use `AnimatedBuilder` and not `setState` inside an `addListener`? What is rebuilt in each case?**
Calling `setState` inside `addListener` marks the entire `_StaggeredDemoState` dirty, rebuilding the whole `Scaffold`, `AppBar`, and `FloatingActionButton` on every single frame (60–120 times per second). `AnimatedBuilder` listens to the controller itself and only rebuilds its own small `builder` subtree, leaving the rest of the screen untouched.

## Part 4 · Hero, Material motion and animated lists

**T14.5 AnimatedList vs AnimatedGrid (what changed in the code):**
Almost nothing. The key type changes to `GlobalKey<AnimatedGridState>`, the widget changes to `AnimatedGrid`, and it needs a `gridDelegate` (two columns with `SliverGridDelegateWithFixedCrossAxisCount`). `insertItem`, `removeItem` and the item builders are used the same way. I also gave the tiles a wider aspect ratio so they look fine in two columns.

**1. Give two Heroes on the same screen the same tag. What error appears, and at what moment?**
Flutter throws "There are multiple heroes that share the same tag within a subtree." It only shows up when a route transition starts (when you push or pop), not while the screen is just sitting there.

**2. Why does `removeItem` need a builder for the removed item, when the item is already gone from `_items`?**
The list has to keep drawing the row while it fades and shrinks. Since the data is already removed, the list cannot look it up again, so we pass a builder that draws the removed item one last time with the animation.

**3. FadeThroughTransition or SharedAxisTransition: which one tells the user that two screens are next to each other in space? Where would you use each?**
SharedAxisTransition. The screens slide along an axis, which feels like moving to a neighbour. I would use it for steps in an onboarding or a settings wizard. FadeThroughTransition is for screens that are not related spatially, like switching between bottom navigation tabs.

## Part 5 · Custom and designer-made animations

**1. Remove `super(repaint: progress)` and run. What stops moving? Why does changing `shouldRepaint` to `true` not fix it?**
The wave stops moving and just stays on the first frame. `shouldRepaint` is only asked when the widget gets a new painter object (a rebuild). The animation ticks never rebuild the widget, so nobody asks the painter anything. `repaint:` is what connects the painter to the controller.

**2. Open your Lottie JSON and find `fr`, `ip` and `op`. Compute the length and compare with `composition.duration`.**
`heart.json` has `fr = 30`, `ip = 0`, `op = 30`. Length = (op − ip) / fr = 30 / 30 = 1 second. `composition.duration` is also 1 second, so they match.

**3. Name one thing a Rive state machine can do that a Lottie file cannot.**
It has inputs (bool, number, trigger) and states with transitions, so the app can change what the animation does at runtime (for example, move to another state when a trigger fires). A Lottie file is just a timeline that you play, pause or reverse.

**4. When is a CustomPainter a better choice than a Lottie file?**
When the picture depends on data or theme at runtime (a progress ring, a chart, colours from the current theme), when you want a very small app size (the ring is a few lines, a Lottie file is a JSON asset), and when the shape is simple enough to paint directly.

### Asset sources and licences

- `assets/lottie/heart.json`: I wrote this file by hand (one heart shape layer with a scale animation, 30 fps, 30 frames). It is my own work, so there is no third party licence. I did not download anything from LottieFiles.
- `assets/rive/vehicles.riv`: downloaded from `https://cdn.rive.app/animations/vehicles.riv`, the sample file used in the Rive Flutter docs/examples. I could not find an explicit licence for the file itself on that page; the `rive-flutter` repository that uses it is MIT licensed. **TODO before submitting: confirm the licence, or replace it with a file from the Rive community that has a stated licence and update this line.**

---

## Checkpoint questions

**1. Trace one frame of the explicit demo.**
The screen refresh calls the engine's frame callback, so `SchedulerBinding` runs its transient callbacks. The `Ticker` (created by `SingleTickerProviderStateMixin` in `explicit_demo.dart` when the controller is built with `vsync: this`) gets called with the elapsed time. It calls the `AnimationController` (`explicit_demo.dart`), which turns the time into a linear value from 0 to 1 and notifies its listeners. The `CurvedAnimation` (`explicit_demo.dart`) wraps the controller and applies `Curves.easeInOut`. `RotationTransition` (framework, created in `build` of `explicit_demo.dart`) listens to that animation, marks itself dirty, and rebuilds its internal `Transform` / render object. The `RenderTransform` render object paints the `FlutterLogo` rotated by the new value.

**2. Implicit or explicit?**
- Implicit: `implicit_demo.dart` (`AnimatedContainer`). I only change a value in `setState` and do not need to control the timeline, so implicit is shortest and cleanest.
- Explicit: `explicit_demo.dart` (`AnimationController`). I need Forward, Reverse, Repeat, Stop and a slider to scrub, which only a controller gives me.
I would switch from implicit to explicit when I need to repeat, stop in the middle, scrub, or sync several animations. I would go back to implicit when a controller only does a simple one-way change.

**3. What does a Tween decide and what does a Curve decide?**
A Tween decides which values (begin to end). A Curve decides how fast time turns into progress. For `Tween<double>(begin: 100, end: 200)` at half the duration, `Curves.linear` gives 150. `Curves.easeIn` starts slowly, so at half time the progress is below 0.5 and the value is smaller than 150.

**4. What does a Hero need and what does AnimatedList need?**
A Hero needs the same `tag` on both routes. If the tag is missing or different, there is no flight and the page just changes. If two heroes on one route share a tag, Flutter throws an error. An AnimatedList needs the `GlobalKey` and to be told about each change with the same index as the data. If I forget to call `insertItem` / `removeItem`, the list shows the wrong items or throws a range error.

**5. Why dispose and why `vsync`?**
A controller owns a ticker. If I do not dispose it, the ticker keeps running after the State is gone, which throws "disposed with an active Ticker" in debug and leaks memory in release. `vsync` ties the ticker to the screen: it is muted when the screen is not visible, so a hidden animation does not waste battery or frames.
