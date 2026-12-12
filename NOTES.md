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
