---
doc_type: skeleton
source: path/to/original.md
skeleton_version: 1
vocabulary_version: v1.0
generated: <date>
---

# kg-flows — Flow & Workflow Skeleton

> L1 skeleton. Focus on step transitions, sequencing, branching, parallelism, and state machines.

<!-- @zone:precise — Mark flow-dense sections for full extraction -->

---

## State Machines

<!-- Declare state transitions as NEXT_STEP edges. Example:
- [[Entity]] --[:NEXT_STEP {trigger: "event"}]--> [[Entity]] — State A → State B. EXTRACTED
  → source_doc.md §X.Y
-->

---

## Workflow / Process Flows

<!-- Declare sequential and parallel workflow steps. Example:
- [[StepA]] --[:NEXT_STEP]--> [[StepB]] --[:NEXT_STEP]--> [[StepC]].
  → source_doc.md §X.Y
-->

---

## Conditional Branches

<!-- Declare decision points and branching logic. Example:
- [[StepX]] --[:CONDITIONAL_BRANCH {condition: "failure"}]--> [[ErrorHandler]].
  → source_doc.md §X.Y
-->

---

## Entry / Exit Points

<!-- Declare flow boundaries. Example:
- [[ProcessName]] --[:ENTRY_POINT]--> [[FirstStep]].
- [[LastStep]] --[:EXIT_POINT]--> [[ProcessName]].
  → source_doc.md §X.Y
-->
