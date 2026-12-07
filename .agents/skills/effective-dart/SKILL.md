---
name: effective-dart
description: >-
  Effective Dart guidelines for Dart and Flutter vibe coding and rapid prototyping.
  Activate this skill whenever the user asks to write, generate, refactor, or vibe code Dart or Flutter code.
  Always explicitly notify the user with a distinct badge `[🎯 Effective Dart Vibe Mode]` when this skill is applied.
---

# Effective Dart Vibe Coding Skill

Use this skill when developing, refactoring, or vibe coding in Dart & Flutter.

## 🔔 User Notification Rule (Required)
Whenever you write, edit, or generate Dart/Flutter code using this skill, **you must start your response or relevant section with the following badge**:
```markdown
> 🎯 **[Effective Dart Vibe Coding 적용 중]**
```
Then, briefly highlight which key Effective Dart principles were applied (e.g., naming, type inference, widget composition, const constructors).

---

## 🚀 Key Effective Dart Guidelines for Vibe Coding

### 1. Style & Naming (DO & PREFER)
- **Identifiers**:
  - `UpperCamelCase` for classes, enums, typedefs, extensions (`MyCustomWidget`, `UserRole`).
  - `lowerCamelCase` for variables, parameters, functions, getters/setters (`userCount`, `fetchData()`).
  - `lowercase_with_underscores` for file names and libraries (`main.dart`, `custom_card_view.dart`).
- **Formatting**:
  - Always add trailing commas to widget arguments and collections to maintain clean multi-line formatting with `dart format`.
  - Prefer single quotes `'...'` for strings unless strings contain quotes or escaping is needed.

### 2. Usage & Best Practices (DO & PREFER)
- **Constructors & Const**:
  - **PREFER** `const` constructors wherever possible for widget subtrees to optimize Flutter rebuild performance.
  - **DO** use initializing formals: `const MyWidget({super.key, required this.title});`.
- **Types**:
  - **AVOID** redundant type annotations when initializing local variables (prefer `final name = 'Dart';` over `final String name = 'Dart';`).
  - **DO** annotate return types on functions and methods for clear API contracts.
  - **AVOID** `dynamic` unless genuinely untyped data is being handled.
- **Collections & Flow**:
  - **PREFER** collection `for`, collection `if`, and spread operators (`...`) instead of `.map().toList()` chains inside widget trees.
  - **PREFER** isEmpty / isNotEmpty over `length == 0` or `length > 0`.
- **Null Safety**:
  - **AVOID** the `!` (bang) operator unless nullability is proven impossible; prefer null-aware operators (`?.`, `??`).

### 3. Widget & Flutter Structure
- Break complex widget trees into small, focused `StatelessWidget` / `StatefulWidget` components rather than giant helper methods returning `Widget`.
- Keep business logic cleanly separated from UI rendering.

---

## Verification
After vibe coding Dart/Flutter code:
1. Verify with `flutter analyze` or `dart analyze` to ensure zero linter errors/warnings.
2. Confirm the user-facing response includes the `[🎯 Effective Dart Vibe Coding 적용 중]` badge.
