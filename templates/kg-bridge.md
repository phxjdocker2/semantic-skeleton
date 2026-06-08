---
doc_type: bridge
skeleton_version: 1
vocabulary_version: v1.0
generated: <date>
---

# Semantic Skeleton → Original Document Bridge Index

> Skeleton documents: [[kg-entities]] | [[kg-rules]] | [[kg-flows]] | [[kg-dataflow]] | [[kg-shared]]
> Accountability layer: proves that every skeleton conclusion is traceable to evidence in the original text.
> Bidirectional coverage constraint: every skeleton node >= 1 original anchor; every important original section >= 1 skeleton node.

## Source Document Fingerprints (snapshot at generation time, used for Phase 9 incremental update triggers)

| Abbreviation | Original Document | Line Count | MD5 (full-file) |
|--------------|-------------------|------------|-----------------|
| <!-- e.g. doc1 --> | <!-- path/to/original.md --> | <!-- N --> | <!-- md5hash --> |

> Anchor fingerprint strategy: <!-- e.g. full-file MD5 + section number dual-anchor -->
> Any original file MD5 change → trigger Phase 9 Diff, locate affected skeleton entries by section number.

---

## 1. Organized by Original Document

### <!-- original_doc.md -->

| Original Section | Content Summary | Skeleton Nodes / Edges |
|-----------------|-----------------|-----------------------|
| <!-- §X.Y --> | <!-- summary --> | <!-- [[EntityA]], [[EntityB]] --> |

---

## 2. Organized by Skeleton File (Node → Original Anchor + Fingerprint)

### kg-entities.md

| Skeleton Node | Maps to Original | Anchor Fingerprint |
|---------------|-----------------|---------------------|
| <!-- [[EntityA]] --> | <!-- original.md §2.1 --> | <!-- Hash: abc123·§2.1 --> |

### kg-rules.md

| Skeleton Node / Edge | Maps to Original | Anchor Fingerprint |
|----------------------|-----------------|---------------------|
| <!-- [[RuleName]] --> | <!-- original.md §3.4 --> | <!-- Hash: def456·§3.4 --> |

---

## 3. Edge → Original Mapping (including negative knowledge exclusion tags)

| Edge | Original Evidence | Type | Anchor Fingerprint |
|------|-------------------|------|---------------------|
| <!-- EntityA --[:EXCLUDES]--> EntityB --> | <!-- original.md §4.1 --> | exclusion | <!-- Hash: ghi789·§4.1 --> |

---

## 4. Coverage Check

### Bidirectional Coverage

- **Skeleton nodes → original anchors**: <!-- N unique node references, all with → source §X.Y anchors -->
- **Important original sections → skeleton nodes**: <!-- coverage count -->

### Original Sections Not Included in Skeleton (explicit declaration, not omission)

| Section | Reason | Handling |
|---------|--------|----------|
| <!-- §X.Y --> | <!-- e.g. JSON field details, narrative examples --> | <!-- e.g. Leave in original; skeleton has node type only --> |

> Coverage strategy aligns with skeleton boundary principles: skeleton stores "conclusions" (node types + relationships); original retains "evidence and reasoning" (field details + design discussion).
