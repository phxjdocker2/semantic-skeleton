---
doc_type: skeleton
source: path/to/original.md
skeleton_version: 1
vocabulary_version: v1.0
generated: <date>
---

# kg-shared — Global Constraints, Shared Enums & Narrative Blocks

> L1 skeleton. Focus on cross-layer global constraints, architecture commitments,
> shared enumerations, and narrative summary blocks from background/discussion sections.

<!-- @zone:precise — Mark constraint-dense sections for full extraction -->
<!-- @zone:narrative — Mark narrative sections for SummaryNode treatment -->

---

## Global Constraints

<!-- Declare cross-cutting constraints that apply to multiple entities. Example:
- [[GlobalConstraint]] --[:RESTRICTS]--> [[EntityA]] — Constraint rationale. EXTRACTED
  → source_doc.md §X.Y
-->

---

## Architecture Commitments

<!-- Declare architecture-level commitments as MUST_SATISFY edges. Example:
- [[EntityB]] --[:MUST_SATISFY]--> [[CommitmentName]] — Commitment rationale. EXTRACTED
  → source_doc.md §X.Y
-->

---

## Shared Enumerations

<!-- Declare shared controlled vocabularies or enum value sets. Example:
- `[[EnumName]]` — Type `SharedEnum`. Description of the enumeration's domain.
  → source_doc.md §X.Y
-->

---

## Narrative Blocks (SummaryNode)

<!-- For background/discussion sections where precise extraction is not applicable.
     Only create summary nodes with SUMMARIZES edges. Example:
- `[[NarrativeBlock_§3.1-§3.3]]` — Type `SummaryNode`. Summary of background and design discussion.
  type: narrative
  --[:SUMMARIZES]--> [[MentionedEntityA]] --[:SUMMARIZES]--> [[MentionedEntityB]].
  → source_doc.md §3.1-§3.3
-->
