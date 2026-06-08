# Skeleton Catalog
> Corpus: <project-name> | Skeletons: N L1 files + 1 L3 | Graph nodes: N | Graph edges: N | Generated: <date>

## Document Inventory

| Skeleton File | Original Document | Entity Count | Relationship Count | Status |
|---------------|-------------------|--------------|-------------------|--------|
| kg-entities.md | <!-- original.md §X-Y --> | <!-- N --> | <!-- N --> | <!-- e.g. complete, in_progress --> |
| kg-rules.md | <!-- original.md §X-Y --> | <!-- N --> | <!-- N --> | <!-- e.g. complete --> |
| kg-flows.md | <!-- original.md §X-Y --> | <!-- N --> | <!-- N --> | <!-- e.g. complete --> |
| kg-dataflow.md | <!-- original.md §X-Y --> | <!-- N --> | <!-- N --> | <!-- e.g. complete --> |
| kg-shared.md | <!-- original.md §X-Y --> | <!-- N --> | <!-- N --> | <!-- e.g. complete --> |
| kg-bridge.md (L3) | <!-- all documents anchor tracing --> | — | — | <!-- e.g. complete --> |

## Three-Layer Artifacts

| Layer | Files | Purpose |
|-------|-------|---------|
| L1 Skeleton | kg-entities / kg-rules / kg-flows / kg-dataflow / kg-shared | Direct graph parser consumption |
| L2 Original | <!-- list original documents --> | Human deep reading / fallback (unmodified) |
| L3 Bridge | kg-bridge.md | Skeleton→original anchor tracing + fingerprint verification |
| Governance | vocabulary.md | Entity / relation / namespace registry (first-class artifact) |
| Quality | quality-report.json | Phase 6 quality gate report |
| Integration | skeleton.schema.json / graphify-mapping.json | Downstream validation + edge type mapping |

## Entity Index (by layer, selected)

| Layer | Namespace | Representative Entities |
|-------|-----------|------------------------|
| <!-- Architecture --> | <!-- ARCH --> | <!-- EntityA, EntityB --> |
| <!-- Core Domain --> | <!-- (bare name) --> | <!-- EntityC, EntityD --> |

## Cross-Skeleton Reference Graph

```mermaid
graph LR
  kg_entities[kg-entities] --> kg_rules[kg-rules]
  kg_entities --> kg_flows[kg-flows]
  kg_entities --> kg_dataflow[kg-dataflow]
  kg_entities --> kg_shared[kg-shared]
  kg_rules --> kg_flows
  kg_dataflow --> kg_shared
  kg_flows --> kg_rules
  kg_entities -.anchors.-> kg_bridge[kg-bridge L3]
  kg_rules -.anchors.-> kg_bridge
  kg_flows -.anchors.-> kg_bridge
  kg_dataflow -.anchors.-> kg_bridge
  kg_shared -.anchors.-> kg_bridge
```
