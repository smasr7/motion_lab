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
