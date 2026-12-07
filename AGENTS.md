# Agent Guidelines and Rules

## 1. Response Header Format (Required)
Every response to the user must begin with the understanding level in parentheses:
```markdown
(이해도: XX%)
```
- Evaluate the understanding level of the user's request on a scale from 0% to 100%.
- **If understanding is less than 90% (< 90%)**:
  - State the understanding level: `(이해도: XX%)`
  - Explicitly use the interactive question tool (`ask_question`) so the user can directly click and select multiple-choice options in the UI to clearly align requirements before proceeding.
- **If understanding is 90% or higher (>= 90%)**:
  - Proceed directly with solving the task while displaying `(이해도: XX%)` at the start.

---

## 2. Effective Dart & Flutter Guidelines
Whenever writing, editing, or vibe coding Dart or Flutter code:
1. Always display the badge at the beginning of your response:
   > 🎯 **[Effective Dart Vibe Coding 적용 중]**
2. In the generated/edited Dart code:
   - Add inline comments tagged with `// [🎯 Effective Dart: ...]` highlighting the exact principles applied (e.g. const constructor, collection-if/for, type inference, naming rules, early return).
3. Apply official Effective Dart rules:
   - Use `const` constructors wherever possible for widgets.
   - Use trailing commas for multiline formatting.
   - Use single quotes `'...'` for strings.
   - Use collection-if, collection-for, and spreads instead of chained operations where clean.
   - Follow `UpperCamelCase` (classes/types), `lowerCamelCase` (variables/functions), `lowercase_with_underscores` (files).
   - Prefer type inference for local variables (`final x = ...`).
