## Code rules
- Prioritise code quality and clear naming.
- Avoid repeating code. Reuse existing helpers and components you come across; don't go searching for them.
- Make methods and components reusable only when more than one caller needs them.
- No unnecessary code, logic, comments or configuration.
- Never rename existing variables, props, fields or functions unless asked.
- Match the surrounding code's style.

## UI/UX rules
- Build from `fluent_ui` controls and `lib/shared/widgets` rather than writing new equivalents.
- Keep layouts, spacing, typography, colours and labels consistent with the existing screens.
- Keep workflows simple:
  - one clear primary action
  - only the necessary fields, buttons and steps
  - sensible defaults
- Include loading, empty, success and error states.
- Make sure it's responsive on both laptop and phone, and accessible.
- Don't change established UI behaviour or add extra colours, icons or animations unless asked.
