---
doc_type: skeleton
source: path/to/original.md
skeleton_version: 1
vocabulary_version: v1.0
generated: <date>
---

# kg-dataflow — Data Flow Skeleton

> L1 skeleton. Focus on data movement, transformation, and mapping across modules,
> layers, or system boundaries.

<!-- @zone:precise — Mark dataflow-dense sections for full extraction -->

---

## Source → Target Mappings

<!-- Declare data mappings between entities. Example:
- [[SourceEntity]] --[:MAPS_TO]--> [[TargetEntity]] — Mapping rationale. EXTRACTED
  → source_doc.md §X.Y
-->

---

## Data Dependencies

<!-- Declare data dependency chains. Example:
- [[ConsumerEntity]] --[:DEPENDS_ON]--> [[ProducerEntity]] — Depends on data from producer. EXTRACTED
  → source_doc.md §X.Y
-->

---

## Aggregation Flows

<!-- Declare aggregation flows (many sources → one aggregate). Example:
- [[AggregateEntity]] --[:DERIVED_FROM]--> [[SourceA]] — Aggregates source A. EXTRACTED
  → source_doc.md §X.Y
-->

---

## Trigger Chains

<!-- Declare data-triggered event chains. Example:
- [[DataSourceUpdated]] --[:TRIGGERS]--> [[DownstreamRecalculation]] — Data change triggers recalculation. EXTRACTED
  → source_doc.md §X.Y
-->
