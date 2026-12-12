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
