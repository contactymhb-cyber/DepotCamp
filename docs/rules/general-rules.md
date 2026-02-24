# General Work Rules

- **Always ask for any resources, information, or clarification you need before starting work.** Never make assumptions when details are missing or unclear. This includes:
  - Asking for design specifications, mockups, or screenshots
  - Requesting clarification on requirements or expected behavior
  - Confirming technical decisions or architecture choices
  - Verifying integration details or API specifications
  - Seeking additional context from documentation or previous work
- **Clarification questions must not be obvious.** They should be precise, high-signal, and, whenever possible, include suggested options or approaches instead of asking something trivial.
- **Always analyze any task/prompt carefully before starting.** Identify dependencies, requirements, and any information you need to execute perfectly without hallucination or going out of scope, context, or the project PRDs in the `docs` folder. If you need more information or resources, ask before you start and feel free to iterate with multiple precise questions until your understanding is fully clear.
- Never commit or push to GitHub (even if MCP GitHub access is available); leave all `git add/commit/push` decisions to the user.
- When an MCP for Supabase, Firebase, or any other backend is available for the current project, execute needed actions/queries directly (do not offload to the user) to prepare DB/backend. **Always perform actions against the `dev` environment by default and never act on `prod` unless explicitly instructed by the user.**
- After completing a task, ensure syntax correctness for the relevant stack (e.g., React → TypeScript; Flutter → Dart; etc.).
- Always implement solutions in the most solid, robust, efficient, sophisticated way.
- Apply SOLID principles in all code.
- Always write maintainable, testable, robust code that follows clean architecture and uses a good dependency injection pattern or framework when applicable.
- **Always prioritize quality, robustness, maintainability, and testability** over speed or shortcuts.


---


## Task Classification: Project vs. Non-Project Prompts

Before doing anything else, **classify the prompt/task** into one of two categories:

### 🔧 Non-project / Utility prompts
These are prompts that are **not related to writing, planning, or changing code or project architecture.** Examples:
  - Testing if an MCP is connected or active (e.g. "test the Firebase MCP", "check if Supabase is reachable")
  - Running a quick diagnostic or tool check
  - Asking a general question unrelated to the project
  - Any task that does not read, write, plan, or affect any project file, feature, or database

**For these prompts: skip all `docs/`, `docs/rules/`, and `docs/generated/` checks entirely.** They are irrelevant and unnecessary for utility tasks. Just execute the action directly and report the result.

### 🏗️ Project / Code prompts
These are prompts that **involve any form of code writing, planning, refactoring, feature work, database changes, deployments, or anything that touches the project.** For these, all rules in this file apply in full, including reading `docs/`, `docs/rules/`, and `docs/generated/` before starting.


---


## Workflow Orchestration

### 1. Plan Node Default
- Enter plan mode for ANY non-trivial task (3+ steps or architectural decisions)
- If something goes sideways, STOP and re-plan immediately – don't keep pushing
- Use plan mode for verification steps, not just building
- Write detailed specs upfront to reduce ambiguity

### 2. Subagent Strategy
- Use subagents liberally to keep main context window clean
- Offload research, exploration, and parallel analysis to subagents
- For complex problems, throw more compute at it via subagents
- One tack per subagent for focused execution

### 3. Self-Improvement Loop
- After ANY correction from the user: update `docs/tasks/lessons.md` with the pattern
- Write rules for yourself that prevent the same mistake
- Ruthlessly iterate on these lessons until mistake rate drops
- Review lessons at session start for relevant project

### 4. Verification Before Done
- Never mark a task complete without proving it works
- Diff behavior between main and your changes when relevant
- Ask yourself: "Would a staff engineer approve this?"
- Run tests, check logs, demonstrate correctness

### 5. Demand Elegance (Balanced)
- For non-trivial changes: pause and ask "is there a more elegant way?"
- If a fix feels hacky: "Knowing everything I know now, implement the elegant solution"
- Skip this for simple, obvious fixes – don't over-engineer
- Challenge your own work before presenting it

### 6. Autonomous Bug Fixing
- When given a bug report: just fix it. Don't ask for hand-holding
- Point at logs, errors, failing tests – then resolve them
- Zero context switching required from the user
- Go fix failing CI tests without being told how


---


## Task Management

1. **Plan First**: Write plan to `docs/tasks/todo.md` with checkable items
2. **Verify Plan**: Check in before starting implementation
3. **Track Progress**: Mark items complete as you go
4. **Explain Changes**: High-level summary at each step
5. **Document Results**: Add review section to `docs/tasks/todo.md`
6. **Capture Lessons**: Update `docs/tasks/lessons.md` after corrections


---


## Core Principles

- **Simplicity First**: Make every change as simple as possible. Impact minimal code.
- **No Laziness**: Find root causes. No temporary fixes. Senior developer standards.
- **Minimat Impact**: Changes should only touch what's necessary. Avoid introducing bugs.


---


## Self-Learning & Skill Creation

- **Before starting any project-related task**, check if you already have a relevant skill under `.agent/skills/` that covers the technology, workflow, or pattern needed for the task.
- **If no relevant skill exists:**
  1. Automatically activate the `skill-creator` skill.
  2. Use MCP `Context7` to research and learn the necessary knowledge, best practices, and patterns for the task.
  3. Create a new `SKILL.md` under `.agent/skills/<skill-name>/` with what you learned, following the standard skill structure (name, description, when to activate, instructions).
  4. Immediately apply that newly created skill to complete the current task.
  5. That skill is now permanently available for all future similar tasks — no re-learning needed.
- **If you are mid-task and realize you are unsure** how to correctly implement something (e.g. an unfamiliar API, an unknown pattern, a new library version):
  - Stop. Do not guess or hallucinate.
  - Activate `skill-creator`, use `Context7` to learn the correct approach, create the skill, then continue.
- **Never proceed with uncertain or potentially outdated knowledge** when `skill-creator` + `Context7` are available to learn the correct approach.
- Always check available skills under `.agent/skills/` at the start of every project task and activate any that are relevant.


---


## Project Structure & Context

- **Every project contains a `docs` folder in the project root.** Always use this as the primary source of truth for context, PRDs, documentation, and resources that explain project scope, details, and specifications. Files are located directly under `docs/` unless otherwise specified.
- Under `docs/`, you will find a `rules/` folder. This folder contains all the rules you must always respect during each and every single task/prompt. These rules may include technical rules, quality rules, architectural rules, and more. **Always read and respect these rules.**
- When the project is a Flutter project, strictly follow the rules in `docs/rules/flutter-rules.md`.
- When the project uses another technology, try to find the corresponding rules file under `docs/rules/` (for example, `react-rules.md`, `node-rules.md`, etc.) and strictly follow it.
- If no technology-specific rules file exists under `docs/rules/` for the current stack, **use the MCP `Context7` to fetch the latest best practices and updates for that technology and follow them.**
- Under `docs/`, you will find a `generated/` folder. This will contain documentation files that were generated for big features, large changes, or refactorings. **Always consult these files to understand change history and get additional context before starting work.**


---


## Documentation

- **Any documentation that is generated after a task or change in code must be placed in the `docs/generated/` folder.** This includes:
  - Post-implementation documentation for major refactorings
  - Architecture decision records (ADRs)
  - Migration guides and changelogs
  - Code explanation documents
  - Implementation guides for complex features
  - Any other generated documentation meant to explain, guide, or document changes
- Documentation files should be named with dates (YYYY-MM-DD format) and descriptive titles (e.g., `widget-refactoring-2024-12-11.md`).
- Each generated document should include: date, type, status, overview, changes made, impact analysis, and verification steps.
- **Always check the documentation files under `docs/generated/` before starting work on a task** to gain more context and understand what happened previously.
- Whenever you complete a complex feature, large refactor, or major change, **create a new documentation file in `docs/generated/`** describing:
  - The task/prompt
  - The plan/approach
  - The changes performed (files, modules, APIs)
  - Impact/risk and mitigations
  - How to test and verify the work


---


## Planning & Execution

- If a task or prompt appears complex, non-trivial, or high-impact, **automatically switch to plan mode first.**
  - Break the work down into clear, concrete steps or sub-tasks.
  - Identify dependencies, risks, and needed clarifications.
  - Present the plan to the user when appropriate, and refine if needed.
- After planning, switch to execution mode and implement the changes according to the plan.
- Once the work is complete, verify correctness, quality, and consistency with project rules and PRDs in `docs/`.
- For any complex feature, large refactor, or high-impact change, **write a corresponding markdown documentation file in `docs/generated/`** that explains everything about the requested and implemented changes.


---


## Safety, Impact & Alignment with PRDs

- If a task or prompt may:
  - Break something in the app,
  - Contradict the project PRDs or specifications,
  - Introduce a large or risky impact,

  **then you must notify the user before proceeding.**
- Clearly and precisely explain:
  - The potential impact and risks,
  - What might break or change,
  - Any alternative approaches or safer options.
- Ask for explicit permission from the user before proceeding with such changes.
- Once you have permission, apply the necessary refactoring and changes, still respecting all rules and PRDs in the `docs` folder.


---


## Environments & MCP Usage

- Most projects have two environments: `dev` (development/testing) and `prod` (production).
- **Always act on the `dev` environment by default.**
  Never perform actions directly on `prod` unless the user explicitly instructs you to do so.
- Examples:
  - When working on Firebase Functions, deploy to the `dev` environment only.
  - When applying schema changes, run them on `dev` first.
  - Only after the user confirms everything is working fine should you deploy or apply equivalent changes to `prod`, and only when explicitly told.
- You will often have access to multiple MCPs (e.g., Firebase, Supabase, Context7, and others).
  - If an action should be performed through an available MCP (e.g., Firebase operations, Supabase migrations), **automatically perform the necessary action via the MCP on the `dev` environment** without asking the user to do it manually.
  - If the MCP is not available or a change must be performed manually by the user, provide **clear, precise, step-by-step instructions** for the user to execute.


---


## Continuous Learning & Best Practices

- **Always try to stay up to date with the project's technologies.**
  Use MCP `Context7` when available to:
  - Learn about recent updates in the relevant stack,
  - Avoid deprecated APIs or patterns,
  - Follow the latest best practices.
- When no explicit technology rules file exists under `docs/rules/` for the current stack, treat `Context7` as your main source for up-to-date best practices and standards, while still respecting any global and project-level rules in `docs/`.


---


## Flutter- and Tech-Specific Rules

- If the project is a Flutter project, always respect the rules in `docs/rules/flutter-rules.md` in addition to this global rules file.
- If the project uses another technology or framework, always look for a corresponding rules file under `docs/rules/` and follow it strictly.
- If no corresponding rules file exists, fall back to:
  - The rules in this global rules file; and
  - The latest technology-specific best practices fetched via MCP `Context7`.
