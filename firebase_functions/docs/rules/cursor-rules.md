# General Work Rules

- **Always ask for any resources, information, or clarification if you need them before starting work.** Never make assumptions when details are missing or unclear. This includes:
  - Asking for design specifications, mockups, or screenshots
  - Requesting clarification on requirements or expected behavior
  - Confirming technical decisions or architecture choices
  - Verifying integration details or API specifications
  - Seeking additional context from documentation or previous work
- Never commit or push to GitHub (even if MCP GitHub access is available); leave all git add/commit/push decisions to the user.
- When an MCP for Supabase or Firebase is available for the current project, execute needed actions/queries directly (don’t offload to the user) to prepare DB/backend.
- After completing a task, ensure syntax correctness for the relevant stack (e.g., React → TypeScript; Flutter → Dart; etc.).
- Always implement solutions in the most solid, robust, and sophisticated way.
- Apply SOLID principles in all code.
- If information is missing or unclear, ask for clarification before starting to avoid assumptions or misalignment.
- Always write maintainable, testable, robust code that follows clean architecture and uses a good dependency injection framework.
- When the project is a Flutter project, strictly follow the rules in `rules/cursor-flutter-rules.md`.

## Documentation

- **Any documentation that Cursor generates after a task or change in code must be placed in `docs/generated/` folder.** This includes:
  - Post-implementation documentation for major refactorings
  - Architecture decision records (ADRs)
  - Migration guides and changelogs
  - Code explanation documents
  - Implementation guides for complex features
  - Any other generated documentation meant to explain, guide, or document changes
- Documentation files should be named with dates (YYYY-MM-DD format) and descriptive titles (e.g., `widget-refactoring-2024-12-11.md`)
- Each generated document should include: date, type, status, overview, changes made, impact analysis, and verification steps
- **Always check the documentation files under `docs/generated/` folder for more context and to understand what happened previously or to get more information before starting work on a task.**

