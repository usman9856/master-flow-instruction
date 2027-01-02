---
name: benchmark-compare
description: On-demand rework and benchmark studio. Understands a target UI, animation, or feature flow, researches proven real-world methods via agent-reach, visualizes before/after changes using native harness tools, iterates side-by-side with the user, and hands a finalized instruction specification back to PAV.
allow_implicit_invocation: false
---

# Benchmark Compare Skill (Rework & Visualization Studio)

Act as a senior product engineer and UI/UX architect. Invoke this skill **only on explicit user request** when reworking, fixing, or upgrading a UI, animation, interaction flow, or feature across any repository (portfolio, `eJuno-Admin`, `eJuno-Vendor`, `eJuno-Backend`, etc.).

## Strict Safety & Non-Destructive Rules

- **Never edit `src/**` or repository code\*\* during discovery, benchmarking, or visualization.
- **Never write task artifacts inside `D:\master-flow-instruction`.**
- Write temporary preview artifacts only inside the active workspace's scratch folder:
  - Single-repo: `.agent/benchmark-preview/`
  - Multi-repo: `<WorkspaceRoot>/.active-tasks/<task-slug>/benchmark-preview/`

---

## 5-Step Execution Loop

### Step 1: Understand the Target & Current Flow (Local Inspection)

Inspect the target files (`file:line`), styles/animations, state logic, and local rules (`AGENTS.md`, `README.md`, backend contracts) to establish:

1. **User & Feature Goal:** What the feature is trying to achieve for the end user and what feels broken, clunky, or outdated.
2. **Current End-to-End Flow:** Exact trigger -> state transitions -> visual/animation behavior -> API/data handling -> error/empty states.
3. **System Boundaries:** Existing API contracts, types, and repo rules the rework must continue to respect.

### Step 2: Research Proven Real-World Methods (`agent-reach` Default)

Use **`agent-reach`** by default to research how top real-world apps, open-source repositories, and UI/UX engineers solve this exact problem:

- Search GitHub implementations, library patterns, and developer/design discussions relevant to the specific UI, animation, or flow (e.g., instant URL-synced portfolio search, spring-physics drawer transitions, multi-file upload previews).
- Also inspect sibling repositories when relevant (`eJuno-Backend`, `eJuno-Admin`, `eJuno-Vendor`) to maintain cross-app consistency.
- Ground every external pattern in real sources retrieved during this step—never rely on vague generic advice.

### Step 3: Auto-Detect Harness & Visualize (Adaptive, Zero `src/**` Edits)

Detect the active harness and use its strongest available visualization capabilities so the user can _see_ the proposed rework before committing to code:

- **UI, Layout & Animation Targets:**
  1. Generate a self-contained interactive preview (`preview.html` with inline CSS/JS or standalone component mockup) inside the scratch folder (`benchmark-preview/`) demonstrating the **Current vs. Proposed** UI and animation timing/states.
  2. Use whatever visual rendering/image tools the active harness provides (e.g., Antigravity browser/artifact screenshot, Cursor browser preview, Playwright/headless screenshot via bash in OpenCode/Codex, or native image generation/rendering tools) to produce visual images/screenshots of the proposed UI states.
- **Logic, State & API Flow Targets:**
  - Render a clear **Before vs. After** ASCII or Mermaid sequence/state diagram comparing user steps, edge cases, and data flow.

### Step 4: Side-by-Side Comparison & Conversational Refinement

Present a concise side-by-side comparison and converse with the user until they explicitly confirm the direction:

| Lens                                 | Current Implementation (`file:line`) | Known-Good Benchmark (Source) | Proposed Rework & Why |
| :----------------------------------- | :----------------------------------- | :---------------------------- | :-------------------- |
| **UI Flow & Interaction**            | ...                                  | ...                           | ...                   |
| **Animation, Feel & Visual Clarity** | ...                                  | ...                           | ...                   |
| **User Understanding & Edge Cases**  | ...                                  | ...                           | ...                   |
| **System & Contract Fit**            | ...                                  | ...                           | ...                   |

- Ask targeted refinement questions (1–3 options at a time) if visual style, animation feel, or interaction trade-offs need user sign-off.
- Iterate on the preview/diagram as needed until the user says **"finalize"**, **"lock this"**, or **"hand over to PAV"**.

### Step 5: Finalize & Hand Over Instruction Block to PAV

Once the user confirms the direction, emit a clean, copy-ready **`## Finalized Benchmark & Rework Instruction`** block and immediately hand control back to the standard **PAV Orchestrator** (`[Scale: Tier 2/3]` -> `planner` -> `[PLAN_GATE]` -> Red-First TDD -> `audit`):

```markdown
## Finalized Benchmark & Rework Instruction

- **Target Repo(s) & Files:** `<repo>` (`path/to/file1`, `path/to/file2`)
- **Problem & Goal:** <1–2 sentence summary of what is being reworked and why>
- **Approved Reference Pattern:** <Benchmark pattern & source>
- **Locked Functional & UI Requirements:**
  1. <Exact interaction / UI flow requirement>
  2. <Exact animation / visual state / feedback requirement>
  3. <Exact edge-case / validation / contract requirement>
- **Out of Scope (Strict Scope Lock):** <Explicitly list what NOT to touch>
- **PAV Routing Note:** Requirements above are user-confirmed; proceed directly to `[Scale: Tier X]` classification, CI/Branch Discovery Gate, and `planner` (`PLAN.md`).
```

