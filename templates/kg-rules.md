---
doc_type: skeleton
source: path/to/original.md
skeleton_version: 1
vocabulary_version: v1.0
generated: <date>
---

# kg-rules — Business Rules & Constraints Skeleton

> L1 skeleton. Focus on rules, conditional dependencies, and **negative/exclusionary knowledge**.
> Negative knowledge must be 100% explicitly modeled using EXCLUDES / RESTRICTS / BLOCKS strong verbs.
> Bridge index entries for exclusions must be tagged `type: exclusion`.

<!-- @zone:precise — Mark rule-dense sections for full extraction -->

---

## Design Principles & Invariants

<!-- Declare design principles as DesignPrinciple nodes. Example:
- `[[PrincipleName]]` — Type `DesignPrinciple`. Description of the invariant or rule.
  → source_doc.md §X.Y
-->

---

## Business Rules (IF-THEN)

<!-- Declare conditional rules with explicit triggers and effects. Example:
- `[[RuleName]]` — Type `BusinessRule`. IF [[Condition]] THEN [[Action]].
  → source_doc.md §X.Y
-->

---

## Negative / Exclusionary Knowledge

<!-- Exclusion and prohibition rules must be explicit. Example:
- [[EntityA]] --[:EXCLUDES]--> [[EntityB]] — Exclusion rationale.
  → source_doc.md §X.Y
-->

---

## Safety / Compliance Constraints

<!-- Critical safety or compliance rules. Example:
- [[SafetyChain]] --[:RESTRICTS]--> [[EntityC]] — Constraint rationale.
  → source_doc.md §X.Y
-->
