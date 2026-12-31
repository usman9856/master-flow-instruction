name: grill-me
description: Stress-test a plan or feature request by interviewing the user relentlessly down a decision tree until every branch is resolved and locked into PLAN.md.
allow_implicit_invocation: false

Grill-Me — Decision-Tree Requirement Interrogation

Interview the user relentlessly about every aspect of this plan or feature request until you reach a shared understanding. Walk down each branch of the design tree, resolving dependencies between decisions one by one.

Protocol

1. Inspect the Codebase First (Never Ask What Code Already Answers):
   • If a question can be answered by exploring the repository (existing schemas, API routes, types, UI components, or tests), inspect the codebase yourself instead of asking the user.
   • Ask the user only about product, architectural, UX, and scope decisions that cannot be deduced from code.
2. Walk the Decision Tree Systematically:
   • Break the request into every decision branch: scope boundaries (what is IN vs. OUT), inputs/outputs, permissions/roles, error/empty states, and edge cases.
   • For each question, provide your recommended answer (and brief trade-off if helpful) so the user can either confirm quickly or override.
   • Ask focused, unblocked questions per turn—do not write any code or draft .agent/PLAN.md while branches remain unresolved.
3. Iterate Until Explicit Satisfaction:
   • Continue questioning across turns until the user explicitly confirms they are satisfied and every branch of the decision tree is resolved.
4. Lock Confirmed Decisions into PLAN.md:
   • Once satisfied, write all resolved answers verbatim into .agent/PLAN.md (or <WorkspaceRoot>/.active-tasks/<task-slug>/PLAN.md) under ## Confirmed Requirements (Grill-Me Sign-Off).
   • Treat this section as a strict scope boundary: downstream test-writer and developer agents must implement and test only what was requested and confirmed here.
