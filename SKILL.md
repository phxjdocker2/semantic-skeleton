---
name: semantic-skeleton
description: Build an explicit semantic layer for knowledge-intensive documents that graph parsers can consume with precision — bridge the gap between human-written documents and machine-digestible formats using skeleton files and a bridge index, without modifying the original text
trigger: /semantic-skeleton
argument-hint: <source-dir> [--mode new|update|quality-only] [--threshold N]
allowed-tools:
  - Read
  - Write
  - Edit
  - Glob
  - Grep
  - Bash
  - Task
---

# /semantic-skeleton

Create a lightweight "semantic exoskeleton" for knowledge-intensive documents — a small set of refined skeleton files with explicitly declared entities and relationships that serve as direct input for downstream graph parsers, preserving the original documents as the authoritative source, with a bridge index that pins every node and every edge in the skeleton back to a specific location in the original text.

```
/semantic-skeleton <dir>                              # Full pipeline: Gating → Audit → Vocabulary → Skeleton → Bridge → Quality Gate → Downstream
/semantic-skeleton <dir> --mode new                   # Same as full pipeline (explicit)
/semantic-skeleton <dir> --mode update                # Incremental update: diff original → rebase changed skeleton portions
/semantic-skeleton <dir> --mode quality-only          # Run quality gate only, no regeneration
/semantic-skeleton <dir> --threshold 50               # Lower suitability threshold (default 70), for mixed document sets
```

## When to Use and When Not to Use

**Use when**: You can draw the core concepts from a document as a diagram on a whiteboard, and that diagram provides more value than the original text alone. Typical scenarios:

- Technical specifications and system architecture documents (modules, interfaces, data flows, and dependencies must be unambiguous)
- Insurance policies, clinical guidelines, and compliance documents (where "includes," "excludes," and "triggers" relationships between entities must be auditable)
- Legal regulations and standards (clause references, repeals, and exception relationships are precise and require traceability to the original text)

**Do NOT use when**: The document is purely narrative (novels, news reports) where value lies in ambiguous implicit associations rather than precise conceptual structure. Individual short documents (< 2,000 words) are also not worth the overhead of a three-layer system.

### Whiteboard Litmus Test

> Can you draw the document's core concepts on a whiteboard as a diagram that is more valuable for retrieval, navigation, or reasoning than the original text? If yes, the skeleton method applies. If the result is disconnected text blocks, keep the original for vector retrieval instead.

### Mixed Document Handling Strategy

For mixed documents where "precise relationships dominate but narrative exposition is interleaved," use a **non-invasive decoupling** strategy:

- **Narrative block demotion**: For extended background, design trade-off discussions, or compliance commentary, do not forcibly extract relationships. Create a special `[[NarrativeBlock]]` node in the skeleton, declare only "discussion exists here," and mark it `type: narrative` in the bridge index.
- **Parser exemption**: Graph parsers skip relation extraction for narrative block zones. When downstream queries hit a narrative block, jump directly to the original text — do not attempt graph reasoning.

See Phase 1's zone segmentation strategy for implementation details.

## Three-Layer Document System

| Layer | Name | Purpose | Consumer | Characteristics |
|-------|------|---------|----------|-----------------|
| L1 | **Semantic Skeleton** | Explicitly declare entities, relationships, rules, and flows using graph-native syntax | Graph parsers (graphify, GraphRAG) | A few hundred lines per document; uses `[[links]]` and directed edges to eliminate guesswork |
| L2 | **Original Document** | Preserves full context, narrative logic, legal force, or design reasoning | Human reading, regulatory audit, deep-reading fallback | Original text, unmodified |
| L3 | **Bridge Index** | Records the precise location of every skeleton entity/relationship in the original document | Verification tools, interactive queries, diff scripts | `[[EntityA]] → original.md §3.2`, bidirectional traceability, paragraph fingerprint (hash) verification |

Multi-document projects introduce a separate `catalog.md` (document supermarket index) listing all modules with their L1/L2/L3 file paths and maintenance status.

## Positioning: Upstream Governance, Not a Downstream Engine

The Semantic Skeleton Method is not a graph construction tool. It is an **upstream data governance method** that makes all graph construction tools work better.

| Dimension | Semantic Skeleton Method | Downstream Graph Tools (GraphRAG, Graphify) |
|-----------|--------------------------|---------------------------------------------|
| **Problem solved** | Documents lack explicit semantic links, causing graph parsers to "guess" | Automatically extract entity relationships from text and build queryable graphs |
| **Input** | Human domain knowledge + original linear documents | Semantic skeleton files (or raw documents) |
| **Graph construction** | **Human-led** (LLM-assisted), producing deterministic skeletons | **Automated execution**, extracting by built-in rules |
| **Output** | High-precision skeleton files + bridge index | Knowledge graph + community summaries / visualizations |

---

## Core Principles

1. **Normalization is not inference**: Merging colloquial expressions is allowed only after confirming equivalence of authorial intent. **Absolutely forbidden**: introducing implicit inferences or new constraints not present in the original text.
2. **Separation of conclusions and evidence**: The skeleton stores only "unambiguous factual conclusions." Arguments, evidence, and reasoning processes remain in the original text.
3. **Negative knowledge must be explicit**: Exclusionary and negative knowledge ("does not apply," "prohibited," "excluded") must be 100% explicitly present in the skeleton. Never use "absence of an edge" in the graph to express "absence of a relationship." Use strong negative verbs (`EXCLUDES`, `RESTRICTS`) and tag with `type: exclusion` in the bridge.

---

## L1 Skeleton Syntax and Schema (Read Before Writing)

The following syntax is the mandatory format specification for L1 skeleton files. Downstream parsers depend on this format; any deviation will cause extraction failures or incorrect edges.

### Node Declaration

```
- `[[EntityName]]` — Type `EntityType`. description_text.
  → source_doc.md §section_ref
```

Required fields:

| Field | Format | Example |
|-------|--------|---------|
| `[[EntityName]]` | `[[Double square brackets]]`, entity's unique identifier | `[[Feature]]`, `[[AccountLockoutRule]]` |
| `EntityType` | CamelCase, initial capital | `Feature`, `BusinessRule`, `DataFlow` |
| `description_text` | One or two sentences describing what the entity is | `Medical feature node, category: disease/symptom/exam/drug/treatment` |
| `source_doc.md` | Original document filename | `SRS_v2.1.md`, `insurance_policy.md` |
| `§section_ref` | Section number in the original | `§2.1.1`, `§3.2.4` |

Optional fields: `@namespace:DOMAIN`, `@deprecated v1.0 → [[NewName]]`, `@since v1.1`, `@see [[RelatedEntity]]`, `@standalone`

### Edge Declaration

```
- SourceEntity --[:RELATION_TYPE {property, value}]--> TargetEntity — rationale_text.
  → source_doc.md §section_ref
```

Required fields:

| Field | Description |
|-------|-------------|
| `SourceEntity` | Source entity name (without `[[]]`) |
| `RELATION_TYPE` | UPPER_SNAKE_CASE, must be registered in the vocabulary |
| `TargetEntity` | Target entity name (without `[[]]`) |
| `rationale_text` | One sentence explaining why this edge exists |
| `source_doc.md §X.Y` | The evidence location for this edge in the original text |

Edge confidence must be one of: `EXTRACTED`, `INFERRED`, `AMBIGUOUS`.

### Skeleton File Metadata

Every L1 skeleton file must begin with YAML frontmatter:

```yaml
---
doc_type: skeleton
source: path/to/original.md
skeleton_version: 1
vocabulary_version: v1.0
generated: 2026-05-14
---
```

### Machine-Verifiable Rules

The following rules can be automatically checked via `grep` / regex:

1. **Link Density**: `grep -c '\[\[' kg-*.md` / total skeleton lines >= 0.15
2. **Unresolved References**: Extract all `[[X]]`, look up each one in skeleton files or `vocabulary.md` — zero unresolved items allowed
3. **Missing Anchor Nodes**: Every node declaration block must contain a `→ .* §` line
4. **Unregistered Edge Types**: Extract all type names after `--[:`, look up each one in the vocabulary's Relation Registry
5. **Orphan Nodes**: Ratio of nodes appearing in the skeleton with zero inbound or outbound edges <= 0.10 (excluding `@standalone`-marked nodes)

---

## Phase 0: Suitability Gating (KD-Score) — Project Initiation

Before investing in skeleton construction, run a quick scoring pass on the document set to determine whether it is worth doing.

### Four-Dimension Scoring

| Dimension | What It Measures | Scoring Method |
|-----------|-----------------|----------------|
| **Entity Density** (0-25) | Named concepts per thousand words | Count frequency of ProperNouns, TechnicalTerms, domain-specific terminology |
| **Cross-Reference Frequency** (0-25) | Internal references, section cross-references, glossary citations | Count patterns like `see`/`refer to`, `as defined in §X`, `per Y`, `according to Z` |
| **Rule/Constraint Density** (0-25) | Conditional statements, mandatory/prohibition declarations, formulas | Count conditional clauses, constraint declarations, formula blocks |
| **Ambiguity Concentration** (0-25) | Vague expressions, unresolved references, unqualified assertions | Inverse scoring: more ambiguous terms → lower score |

### Decision

| KD-Score | Decision |
|----------|----------|
| >= 70 | **Full Skeleton**. Proceed to Phase 1. |
| 40-69 | **Partial Skeleton**. Extract skeleton only for high-density sections. Use Phase 1 zone segmentation. |
| < 40 | **Not suitable for skeleton method**. Use direct vectorization / RAG chunking. Stop pipeline. |

A single LLM scan completes the scoring. Output a score and one-sentence justification per dimension.

---

## Phase 1: Document Audit and Classification — Project Initiation

### Step 1 — Document Inventory

For each document in `<source-dir>`, output:

| Field | Description |
|-------|-------------|
| File Path | Relative path |
| Word Count | `wc -w` |
| Detected Type | `specification` / `narrative` / `reference` / `glossary` / `mixed` |
| Section Count | Count by `##` or `§` headers |

### Step 2 — Precision Ratio Calculation

```
PrecisionRatio = (lines containing explicit entity mentions + lines containing explicit relationship declarations) / total lines
```

- **PR > 0.8**: Dense — full skeleton extraction
- **PR 0.4-0.8**: Mixed — proceed to Step 3 zone segmentation
- **PR < 0.4**: Narrative — extract document-level summary nodes + cross-reference edges only; skip line-level extraction

### Step 3 — Zone Segmentation (Mixed Documents Only)

Mark zone boundaries in skeleton files with comments:

```markdown
<!-- @zone:precise §2.1-§2.5 — entity definition dense region -->
<!-- @zone:narrative §3.1-§3.3 — background discussion, summary node only -->
```

Content within precise zones receives full skeleton extraction per Phase 4. Content within narrative zones produces only `[[NarrativeBlock]]` special nodes:

```markdown
- `[[NarrativeBlock_§3.1-§3.3]]` — Type `SummaryNode`. Background discussion and design trade-offs.
  type: narrative
  --[:SUMMARIZES]--> [[MentionedEntityA]] --[:SUMMARIZES]--> [[MentionedEntityB]].
  → design_doc.md §3.1-§3.3
```

Narrative block nodes are exempt from relation extraction by graph parsers. When queries hit them, jump directly to the original text.

---

## Phase 2: Namespaces and Vocabulary Baseline — Project Initiation

### Namespace Conventions

- Global entities use bare names: `[[Feature]]`
- Domain entities use prefixes: `[[MED:Feature]]` vs `[[INS:Coverage]]`
- When the same concept name appears in multiple original documents with different meanings, disambiguate with namespaces: `[[SYS:User]]` (system user model) vs `[[BIZ:EndUser]]` (business end user)

**Cross-context handling of identically named entities**: If an entity's behavior or constraints differ significantly across sections within the same document, do not directly merge. Create multi-node representations with contextual identifiers (e.g., `[[Party_LitigationPhase]]` and `[[Party_EnforcementPhase]]`), connected via `SAME_AS` edges. The LLM displays the "topological neighbor relationship divergence" for identically named entities across sections; when divergence exceeds the threshold, mandatory manual isolation is triggered.

Register namespaces in `vocabulary.md`.

### Preferred Relationship Vocabulary

All edges in the skeleton must use verbs from the following vocabulary. To add a new one, update the vocabulary first and increment the version number.

| Category | Relation Type | Semantics |
|----------|--------------|-----------|
| Structural | `HAS_PART`, `BELONGS_TO`, `COMPOSED_OF` | Whole-part |
| Structural | `IS_A`, `SUB_CLASS_OF` | Classification hierarchy |
| Structural | `INSTANCE_OF` | Instantiation |
| Flow | `NEXT_STEP`, `PARALLEL`, `CONDITIONAL_BRANCH` | Step transitions |
| Flow | `ENTRY_POINT`, `EXIT_POINT` | Flow start/end |
| Causal | `TRIGGERS`, `CAUSES`, `DEPENDS_ON` | Trigger and dependency |
| Causal | `PREVENTS`, `BLOCKS` | Blocking |
| Constraint | `EXCLUDES`, `RESTRICTS`, `MUST_SATISFY` | Exclusion and restriction |
| Constraint | `OVERRIDES`, `PRECEDES` | Priority |
| Reference | `REFERENCES`, `CITES`, `DEFINED_BY` | External references |
| Mapping | `MAPS_TO`, `CORRESPONDS_TO` | Cross-layer mapping |
| Summary | `SUMMARIZES`, `DERIVED_FROM` | Document-skeleton summary relations |
| Equivalence | `SAME_AS` | "Essentially identical" association between same-name-different-meaning entities |

### Temporal vs. Dependency Judgment Principle

Check the original text for strongly constraining language. If only time-ordering is specified, use `NEXT_STEP`. If the preceding action not succeeding means the following action cannot trigger (strong logical constraint), use `DEPENDS_ON`. When uncertain, default to the safer side: use `DEPENDS_ON`. LLM extracts linguistic signals from the original (e.g., "must/only then" vs. "subsequently/afterward") for human review.

### vocabulary.md File Specification

```markdown
# Vocabulary Registry
> Version: v1.0 | Generated: 2026-05-14

## Namespace Registry
| Prefix | Domain | Scope |
|--------|--------|-------|
| MED | Medical | Clinical and diagnostic entities |
| INS | Insurance | Policy and claims entities |
| SYS | System | Infrastructure and engine entities |

## Entity Registry
| Entity ID | Label | Type | Namespace | Defined In | Status |
|-----------|-------|------|-----------|------------|--------|
| MED:Feature | Feature | MedicalNode | MED | kg-entities.md §1.1 | active |

## Relation Registry
| Relation | Category | Defined In |
|----------|----------|------------|
| HAS_PART | structural | vocabulary.md v1.0 |

## Version Log
| Version | Date | Change | Affected Entities |
|---------|------|--------|-------------------|
| v1.0 | 2026-05-14 | Initial baseline | — |
```

### Versioning Protocol

- **Rename**: Old entity annotated `@deprecated v1.0 → [[NewName]]`, new entity annotated `@since v1.1`. Both coexist for one version cycle before removing the old entry.
- **Deletion**: Annotate `@removed v1.2` with migration note.
- **New relation type**: Add to vocabulary + version log + increment minor version.
- Every vocabulary change must update the Version Log.

---

## Phase 3: Domain Model Extraction — Project Initiation

Before generating any skeleton files, establish the vocabulary baseline — this is the fundamental measure to prevent cross-document entity inconsistency.

### Step 1 — Candidate Entity Scanning

For each source document, run LLM extraction:

> Extract all candidate entities (named concepts, data types, roles, processes, business rules) from this document. For each entity, record: (1) entity name, (2) entity type, (3) section number of first or most precise definition, (4) suggested namespace prefix. Output as a flat table.

### Step 2 — Cross-Document Merging

Merge candidate entity lists from all documents:
- Same name, same definition → merge into one entity ID
- Same name, different definitions → disambiguate with namespaces (Phase 2)
- Same concept, different names → choose one as primary, annotate others as Synonym

### Step 3 — Produce vocabulary.md v1.0 Baseline

Write the merged entity list into `vocabulary.md`'s Entity Registry. Initial status is `@tentative`.

### Step 4 — Entity Classification

Annotate each entity:

| Annotation | Meaning |
|------------|---------|
| `@primitive` | Definition self-contained within a single document |
| `@composite` | Definition spans multiple documents; requires Phase 4 cross-document coordination |
| `@external` | Defined outside the corpus (annotate external source URL/citation) |

Output: `vocabulary.md` v1.0 + per-document `_audit.md` (listing the entities expected to appear in that document).

---

## Phase 4: Skeleton Generation — Core Production

This is the central step of the method. The recommended collaboration model is "LLM Initial Extraction + Interactive Confirmation + Human Refinement."

### Skeleton File Division of Labor

| Skeleton File | Content Focus | Relation Type Emphasis |
|---------------|---------------|------------------------|
| `kg-entities.md` | Core entities with attributes, classification, cross-entity references | `HAS_PART`, `IS_A`, `MAPS_TO`, `BELONGS_TO` |
| `kg-rules.md` | Business rules, conditional dependencies, exclusion logic | `TRIGGERS`, `DEPENDS_ON`, `EXCLUDES`, `OVERRIDES` |
| `kg-flows.md` | Step flows, sequencing, branching, parallelism | `NEXT_STEP`, `PARALLEL`, `CONDITIONAL_BRANCH`, `ENTRY_POINT` |
| `kg-dataflow.md` | Data movement across modules/layers | `MAPS_TO`, `DEPENDS_ON`, `TRIGGERS` |
| `kg-shared.md` | Cross-entity global constraints, shared attributes, default rules | `RESTRICTS`, `MUST_SATISFY`, `OVERRIDES` |

### Skeleton Boundary Principles

- ✅ **Should be included**: Unambiguous factual conclusions, explicit IF-THEN derivations, explicit flow jumps, negative/exclusionary knowledge.
- ❌ **Should remain in the original**: Lengthy background introductions, examples, complex legal clause references, nuanced descriptions with modal verbs, design trade-off reasoning.
- **Principle**: The skeleton stores "conclusions"; the original text retains "evidence and reasoning."

### LLM Extraction and Relationship Equivalence Confirmation

Use a three-stage model: "LLM Initial Extraction + Interactive Confirmation + Human Refinement":

**Stage A — LLM Initial Extraction**: Input L2 original text. The model generates an initial skeleton draft based on the vocabulary. Each extracted relationship is auto-classified into one of three tiers:

| Classification | Meaning | Handling |
|----------------|---------|-----------|
| `[Confirmed Equivalent]` | The colloquial expression in the original is equivalent in intent to the vocabulary verb; normalization incurs no information loss | Auto-merge, do not push for review |
| `[Confirmed Not Equivalent]` | The wording difference in the original reflects subtle distinctions in claim order, legal liability, etc. | Preserve the difference, mark as INFERRED |
| `[Uncertain]` | LLM cannot determine whether expressions are equivalent | Push for expert adjudication |

**Stage B — Interactive Confirmation**: Only push `[Uncertain]` items and items where merging could cause severe retrieval consequences to the expert. Present original wording differences in diff form; the human clicks to confirm whether to merge.

**Stage C — Human Refinement**: File confirmed content into the appropriate skeleton files.

### LLM Extraction Prompt Template

**System Prompt**:

```
You are a semantic skeleton extractor. Your task is to extract entities,
relationships, and rules from technical documents and generate skeleton
files that graph parsers can consume with precision.

You must strictly follow this output format:

Node declaration:
- `[[EntityName]]` — Type `EntityType`. description.
  → source.md §X.Y

Edge declaration:
- Source --[:RELATION_TYPE]--> Target — rationale.
  → source.md §X.Y

Key constraints:
1. All relation types must come from the vocabulary. Do not invent new relation words.
2. Every node must have a `→ source.md §X.Y` anchor pointing to the most
   precise definition location in the original text.
3. Every edge must have a rationale explaining why this edge exists.
4. Extract only factual conclusions and explicit relationships. Do not put
   background narrative, examples, or design reasoning into the skeleton.
5. Mark uncertain edges as INFERRED. Do not pretend certainty.
6. Do not create nodes for entities not defined in the document — annotate
   with @external and note the source in the description.
7. Do not create vague edges like "conceptually_related_to" — if there is
   no clear relationship type, do not create an edge.
8. Annotate each extracted relationship with an equivalence confirmation
   classification: [Confirmed Equivalent], [Confirmed Not Equivalent], [Uncertain].
9. Negative knowledge ("does not apply," "prohibited," "excluded") must
   be explicitly extracted. Never use "absence of an edge" as a substitute.
```

**Few-Shot Example 1 — Specification Document (Dense)**:

Original text fragment (L2):
> User login requires password verification and SMS verification code. After 3 consecutive failures, the account is locked for 30 minutes. Any login attempt is prohibited during the lockout period.

Skeleton (L1 `kg-entities.md`):
```markdown
- `[[UserLogin]]` — Type `AuthFlow`. System user authentication process.
  Includes [[PasswordVerification]] and [[SMSVerificationCode]] as two
  authentication factors. Subject to [[AccountLockoutRule]].
  → SRS_v2.1.md §3.2

- `[[PasswordVerification]]` — Type `AuthFactor`. First authentication factor
  based on password.
  → SRS_v2.1.md §3.2.1

- `[[SMSVerificationCode]]` — Type `AuthFactor`. Second authentication factor
  based on SMS OTP.
  → SRS_v2.1.md §3.2.2
```

Skeleton (L1 `kg-rules.md`):
```markdown
- `[[AccountLockoutRule]]` — Type `BusinessRule`. Consecutive-failure lockout policy.
  IF [[LoginFailureCount]] >= 3 THEN [[Account]] status becomes "locked for 30 minutes."
  During lockout --[:BLOCKS]--> [[UserLogin]]. [Confirmed Equivalent]
  → SRS_v2.1.md §3.2.4
```

Skeleton (L1 `kg-flows.md`):
```markdown
- User login flow:
  [[PasswordVerification]] --[:NEXT_STEP]--> [[SMSVerificationCode]] --[:NEXT_STEP]--> [[LoginSuccess]].
  [[PasswordVerification]] --[:CONDITIONAL_BRANCH {condition: "failure"}]--> [[LoginFailureCount]].
  [[SMSVerificationCode]] --[:CONDITIONAL_BRANCH {condition: "failure"}]--> [[LoginFailureCount]].
```

**Few-Shot Example 2 — Mixed Document**:

The original document contains precise requirements (§2-§4) and design background narrative (§1, §5).

Zone markers:
```markdown
<!-- @zone:precise §2-§4 — requirements specification -->
<!-- @zone:narrative §1, §5 — background and discussion -->
```

Narrative zone produces only:
```markdown
- `[[NarrativeBlock_§1_§5]]` — Type `SummaryNode`. Summary of design background
  and trade-off discussion in §1 and §5.
  type: narrative
  --[:SUMMARIZES]--> [[MentionedEntityA]] --[:SUMMARIZES]--> [[MentionedEntityB]].
  → design_doc.md §1, §5
```

Precise zones receive normal full extraction.

**Few-Shot Example 3 — Pure Narrative Document (Not Suitable)**:

The original is meeting minutes with no explicit entity definitions.

Only produce:
```markdown
- `[[MeetingNote_2026-05-14]]` — Type `SummaryNode`. Weekly project meeting minutes.
  Mentions [[UserAuth]], [[DeployPipeline]].
  → meeting_notes.md
```

Do not perform line-level entity/relationship extraction.

### Anti-Pattern Catalog

| # | Anti-Pattern | Description | Correct Approach |
|---|-------------|-------------|------------------|
| 1 | **Ghost Node** | Declared `[[Entity]]` but no type or description | Every node must have type + one-line description + `→ source §X.Y` |
| 2 | **Over-Linking** | Creating `--[conceptually_related_to]-->` between every entity pair | No clear type → no edge |
| 3 | **Misplaced Rationale** | Writing edge rationale into the node description | Rationale goes on the edge; node description states only what the entity itself is |
| 4 | **Anchor Drift** | `→ source.md §X.Y` points to wrong or non-existent section | Anchor must be the location of the entity's most precise definition in the original |
| 5 | **Vocabulary Pollution** | Using entity names from memory rather than consulting vocabulary.md | Load vocabulary.md's Entity Registry before extraction |
| 6 | **Ambiguity Suppression** | Marking uncertain edges as EXTRACTED to appear clean | Uncertain edges must be marked INFERRED or AMBIGUOUS |
| 7 | **Type Inconsistency** | Same concept has different EntityType in different skeleton files | Use the type registered in vocabulary.md |
| 8 | **Negative Knowledge Omission** | Using "no edge" to express "exclusion" relationship | Exclusion/prohibition knowledge must be explicitly modeled with EXCLUDES/RESTRICTS |

### Cross-Document Coordination

After all single-document skeletons are generated:

1. Load all skeleton files
2. Detect entities with identical names but different EntityType or descriptions, mark as `@conflict`
3. For `@composite` entities (Phase 3), verify that all participating documents have corresponding skeleton entries
4. Update `vocabulary.md` Entity Registry status from `@tentative` to `active`

**Cross-Document Conflict Handling**: When multiple documents have conflicting declarations for the same entity (e.g., primary policy states "deductible of $100" while an endorsement rider states "deductible reduced to $0"), the semantic skeleton, as an objective parsing layer, **does not make a final compliance ruling on the conflict**. Instead, capture both conflicting conclusions, tag the corresponding edges/nodes with the same `conflict_id` in the bridge index to form a mutual-exclusion association, and expose the conflict to downstream reasoning engines or the end user. The LLM automatically detects attribute value conflicts or logical oppositions for the same entity across documents, tags them as conflicts, and reports for human review.

---

## Phase 5: Bridge Index Construction — Final Alignment

The bridge index is the "accountability layer" of the three-layer system — it proves that every conclusion in the skeleton is traceable to evidence in the original text.

### bridge.md Format

```markdown
# Semantic Skeleton → Original Document Bridge Index

> Skeleton documents: [[kg-entities]] | [[kg-rules]] | [[kg-flows]] | [[kg-dataflow]]

## Organized by Original Document

### source_doc.md

| Original Section | Content Summary | Skeleton Nodes |
|-----------------|-----------------|----------------|
| §2.1.1 | Feature definition | [[Feature]], [[DiseaseBehavior]] |
| §2.1.6 | DiseaseEpisode episode modeling | [[DiseaseEpisode]] |
| §3.2.4 | Account lockout rule | [[AccountLockoutRule]] |

## Organized by Skeleton File

### kg-entities.md

| Skeleton Node | Maps to Original | Anchor Fingerprint |
|---------------|-----------------|---------------------|
| [[Feature]] | source_doc.md §2.1.1 | Hash: a1b2c3d4 |
| [[AccountLockoutRule]] | source_doc.md §3.2.4 | Hash: e5f6g7h8 |

## Edge → Original Mapping

| Edge | Original Evidence | Anchor Fingerprint |
|------|-------------------|---------------------|
| Feature --[:HAS_TAG]--> FeatureTag | source_doc.md §2.1.3 | Hash: i9j0k1l2 |
```

### Anchor Fingerprints

Introduce **paragraph-level hashes** to lock in the text characteristics at the time of extraction, enabling automatic staleness detection when the original changes:

```markdown
- [[EntityA]] → original.md §2.1.2 [Hash: a1b2c3d4]
- [[EntityA]] --[:TRIGGERS]--> [[EntityB]] → original.md §3.4 [Hash: e5f6g7h8]
```

When original paragraph content changes, hash mismatches trigger the Phase 9 incremental update workflow.

### Boundary Handling for Domain Commonsense

Domain consensus commonsense knowledge (e.g., "aspirin is an antiplatelet drug" — not stated in the original but needed for graph reasoning) **must never be written directly into the skeleton's main structure** to avoid contaminating document fidelity. It may be placed in the bridge index's "extended annotation attributes" with an explicit `source: domain_knowledge` label. The LLM proactively prompts when causal chain breaks are detected; the human decides whether to store it as an annotation or introduce an independent "domain foundational knowledge graph."

### Build Steps

1. Iterate through each skeleton file, extract all `→ source_doc.md §X.Y` anchors
2. Group by original document and section
3. Generate section mapping table
4. **Coverage check**: List original document sections not covered by any skeleton node

```bash
# Extract all anchors
grep -ohP '→ \S+ §\S+' kg-*.md | sort | uniq

# Extract all original section headers
grep -nP '^#{1,4} ' source_doc.md
```

The bridge index must satisfy the bidirectional coverage constraint: every skeleton node >= 1 original anchor; every important original section >= 1 skeleton node representation.

---

## Phase 6: Quality Gate — Pre-Parsing Prerequisites

Run automated lint scripts to scan skeleton files and produce `quality-report.json`. All checks must pass before proceeding downstream.

### Automatic Checks (grep/bash verifiable)

| Check | Command/Method | Pass Threshold |
|-------|---------------|----------------|
| Wiki-link Density | `grep -c '\[\[' kg-*.md` / total skeleton lines | >= 0.15 |
| Bridge Coverage | bridge.md entry count / original section count | >= 0.85 |
| Orphan Node Ratio | Zero-edge nodes / total nodes (excluding `@standalone`) | <= 0.10 |
| Unresolved References | `[[X]]` not found in vocabulary.md or any skeleton file | 0 |
| Missing Anchor Nodes | Node declaration blocks without `→ .* §` line | <= 5% |
| Edge Type Compliance | All `--[:TYPE]-->` TYPE values registered in vocabulary | 100% |

### LLM-Assisted Checks

| Check | Prompt | Pass Condition |
|-------|-------|----------------|
| Entity Duplication Audit | "Review these skeleton files. Identify entity pairs that describe the same concept with different names." | <= 3 issues |
| Missing Relationship Audit | "For each entity with degree <= 1, suggest what it should connect to." | <= 5 suggestions |
| Ambiguity Audit | "Review all AMBIGUOUS edges. For each, read the original and determine whether the ambiguity can be resolved." | 0 unresolvable AMBIGUOUS edges |
| Negative Knowledge Omission | "Review negation/exclusion/prohibition declarations in the original. Verify all are explicitly modeled in the skeleton." | 0 omissions |

### Gating Decision

- **All automatic checks pass + LLM checks <= 3 issues**: PASS. Continue to Phase 7.
- **Automatic checks pass but LLM checks > 3 issues**: SOFT-FAIL. Fix top 3 issues, re-run quality gate.
- **Any automatic check fails**: HARD-FAIL. Fix, then re-run all checks.

---

## Phase 7: Catalog, Schema, and Downstream Integration — Handoff Preparation

### catalog.md Specification

```markdown
# Skeleton Catalog
> Corpus: <name> | Skeletons: N files | Entities: M | Relationships: K | Generated: <date>

## Document Inventory
| Skeleton File | Original Document | Entity Count | Relationship Count | Status |
|---------------|-------------------|--------------|-------------------|--------|
| kg-entities.md | spec.md §2 | 52 | 54 | complete |
| kg-rules.md | spec.md §3-§5 | 18 | 31 | complete |
| kg-flows.md | spec.md §6-§8 | 12 | 29 | complete |

## Entity Index (Alphabetical)
| Entity | Type | Namespace | Defined In |
|--------|------|-----------|------------|

## Cross-Skeleton Reference Graph
```mermaid
graph LR
  kg-entities --> kg-rules
  kg-entities --> kg-flows
  kg-rules --> kg-flows
```
```

### Machine-Consumable Schema and Mapping Table

Produce two standalone files so downstream parsers can consume skeletons directly, skipping LLM extraction entirely for precise conversion:

**`skeleton.schema.json`** — Strong schema validation for skeleton structure:

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "Semantic Skeleton Schema",
  "type": "object",
  "properties": {
    "nodes": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "id": { "type": "string", "pattern": "^\\[\\[.+\\]\\]$" },
          "label": { "type": "string" },
          "entity_type": { "type": "string" },
          "namespace": { "type": "string" },
          "source_file": { "type": "string" },
          "source_section": { "type": "string" },
          "bridge_hash": { "type": "string" }
        },
        "required": ["id", "label", "entity_type", "source_file", "source_section"]
      }
    },
    "edges": {
      "type": "array",
      "items": {
        "type": "object",
        "properties": {
          "source": { "type": "string" },
          "relation": { "type": "string" },
          "target": { "type": "string" },
          "confidence": { "enum": ["EXTRACTED", "INFERRED", "AMBIGUOUS"] },
          "rationale": { "type": "string" }
        },
        "required": ["source", "relation", "target", "confidence"]
      }
    }
  },
  "required": ["nodes", "edges"]
}
```

**`graphify-mapping.json`** — Direct verb-to-graph-edge-type mapping:

```json
{
  "relation_mappings": {
    "HAS_PART":      { "edge_type": "CONTAINS",           "confidence": "EXTRACTED" },
    "IS_A":          { "edge_type": "IS_A",               "confidence": "EXTRACTED" },
    "NEXT_STEP":     { "edge_type": "NEXT_STEP",          "confidence": "EXTRACTED" },
    "TRIGGERS":      { "edge_type": "TRIGGERS",           "confidence": "EXTRACTED" },
    "DEPENDS_ON":    { "edge_type": "DEPENDS_ON",         "confidence": "EXTRACTED" },
    "EXCLUDES":      { "edge_type": "EXCLUDES",           "confidence": "EXTRACTED" },
    "SAME_AS":       { "edge_type": "SAME_AS",            "confidence": "EXTRACTED" }
  },
  "fallback":       { "edge_type": "RELATED_TO",          "confidence": "INFERRED" }
}
```

### Graphify Integration

The L1 files produced by the Semantic Skeleton Method can be directly consumed as graphify input. Field mapping:

| Skeleton Field | graphify JSON Field |
|---------------|---------------------|
| `[[EntityName]]` | `nodes[].id` (sanitized: lowercase + underscore) |
| `Type EntityType` | `nodes[].file_type` |
| description | `nodes[].label` |
| `→ source.md §X.Y` | `nodes[].source_file` + `nodes[].source_location` |
| `--[:RELATION_TYPE]-->` | `edges[].relation` |
| EXTRACTED / INFERRED / AMBIGUOUS | `edges[].confidence` |
| rationale | `edges[].weight` justification |

```bash
# Run graphify in skeleton mode — no built-in extraction, consume skeleton files directly
graphify <skeleton-dir> --skeleton --mode deep
```

Output verification:
```bash
# Confirm graph nodes >= skeleton entity count, AMBIGUOUS edges = 0
python3 -c "
import json
g = json.load(open('graphify-out/graph.json'))
ambiguous = sum(1 for e in g['edges'] if e.get('confidence') == 'AMBIGUOUS')
print(f'Nodes: {len(g[\"nodes\"])}, Ambiguous edges: {ambiguous}')
"
```

### GraphRAG Integration

Skeleton files serve directly as GraphRAG input text. GraphRAG's entity extraction step runs on the skeleton's explicit `[[links]]` and `--[:TYPES]-->`, achieving far higher accuracy than running on raw text. No additional mapping required.

---

## Phase 8: Three-Layer Retrieval Path at Query Time

Based on the principle of "skeleton-first navigation, original-text deep reading," queries follow a three-layer fallback path:

```text
                         [Query Entry]
                              │
                              ▼
                   ┌──────────────────┐
                   │   L1 Skeleton     │
                   │ (Graph Reasoning  │
                   │  + Exact Match)   │
                   └──────┬───────────┘
                          │
              ┌───────────┼───────────┐
              ▼           ▼           ▼
       ┌──────────┐ ┌──────────┐ ┌──────────────┐
       │ Skeleton │ │ Narrative│ │  Complete    │
       │ Node     │ │ Block    │ │  Miss        │
       │ High     │ │ Hit      │ │              │
       │ Signal   │ │          │ │              │
       └────┬─────┘ └────┬─────┘ └──────┬───────┘
            │            │              │
            ▼            ▼              ▼
     ┌────────────┐ ┌──────────┐ ┌──────────────┐
     │ Graph      │ │ Stop     │ │ Fallback to  │
     │ Reasoning  │ │ Graph    │ │ Vector       │
     │ Locks In   │ │ Reasoning│ │ Retrieval    │
     │ Entity Net │ │          │ │ (RAG)        │
     └─────┬──────┘ └────┬─────┘ └──────┬───────┘
           │             │              │
           ▼             ▼              ▼
     ┌────────────┐ ┌──────────┐ ┌──────────────────────┐
     │ L3 Bridge  │ │ Direct   │ │ UI Explicit Label:    │
     │ Precise    │ │ Jump to  │ │ "This result is not  │
     │ Location   │ │ L2 Orig. │ │  skeleton-modeled;   │
     │ → L2 Para  │ │ Full Ctx │ │  from raw semantic   │
     └────────────┘ └──────────┘ │  similarity search"  │
                                 └──────────────────────┘
```

### Three-Path Details

**Path 1 — Skeleton High-Signal Hit**: The query preferentially hits an L1 skeleton node or relationship. Graph reasoning locks in the entity association network, and L3 bridge indexing locates the precise L2 original paragraph. This is the primary retrieval path, covering most business query scenarios.

**Path 2 — Narrative Block Hit**: When a query hits a `[[NarrativeBlock]]` node, no graph reasoning is performed (narrative blocks contain no internal edges). The bridge provides a seamless jump directly to the full L2 original context. Suitable for questions like "why was this design chosen" or "what is the context behind this solution" — questions requiring complete narrative.

**Path 3 — Unmodeled Fallback**: If the skeleton retrieval yields a complete miss (the query concept falls outside the skeleton's modeling scope), automatically fall back to **vector retrieval on the original text (Vector RAG)**. However, the final answer interface must prominently highlight: *"This result is not skeleton-modeled; derived from raw semantic similarity search."* This ensures users can distinguish "deterministic results navigated through precise relationships" from "speculative results filtered by semantic similarity."

---

## Phase 9: Incremental Update (Diff & Rebase)

To prevent the semantic skeleton from becoming a "stale asset," the system embeds an automated maintenance flow:

```text
[L2 Original Document Changed]
       │
       ▼
[Auto-Detect Change] ──► Trigger anchor fingerprint (Hash) mismatch warning
       │
       ▼
[Reverse Locate] ──► Via L3 bridge index, lock onto affected L1 skeleton nodes/edges
       │
       ▼
[Incremental Update Proposal] ──► LLM generates localized Diff (add/modify/delete)
       │
       ▼
[Human Review & Confirm] ──► One-click skeleton and bridge sync update (Rebase)
```

### When to Rebase vs. Full Regeneration

- **Rebase (Incremental)**: Original changes < 20% of sections, AND vocabulary baseline unchanged (no entity renames, namespace additions/removals)
- **Regenerate (Full)**: Original changes >= 20%, OR vocabulary baseline has changed

### Diff Detection

```bash
# Compare current original against snapshot taken at skeleton generation time
diff <(grep -n '^## ' source_doc.md) <(grep -n '^## ' _source_snapshot/source_doc.md)
```

Identify three types of changes:
- **New sections** → Generate skeleton entries (Phase 4), add to bridge index
- **Modified sections** → Re-extract, diff old vs. new skeleton entries, update bridge index
- **Deleted sections** → Annotate corresponding skeleton entries `@removed`, update bridge index

### Conflict Resolution Rules

| Change Type | Handling |
|-------------|----------|
| Entity Rename | Skeleton follows. Old name gets `@deprecated`, new name gets `@since`. Record in vocabulary.md. |
| Entity Split | Old node `@deprecated`. Two new nodes created. Bridge index records the split. |
| Entity Merge | Two old nodes `@deprecated`. One new node created. Bridge index records the merge. |
| Relation Type Change | Update edge. If new type not in vocabulary, update vocabulary.md first. |

### Rebase Checklist

1. [ ] Diff original (git diff or section-level comparison)
2. [ ] Identify changed sections
3. [ ] Re-extract skeleton only for changed sections
4. [ ] Update vocabulary.md Version Log
5. [ ] Update bridge.md
6. [ ] Re-run quality gate (Phase 6)
7. [ ] Re-run downstream integration (Phase 7)
8. [ ] Increment skeleton version number

### Version Stamps

- Skeleton file `skeleton_version: N` — increment on every skeleton content change
- `vocabulary.md` `vocabulary_version: vM.N` — vocabulary changes less frequently than skeleton; independent version number
- Original snapshots recommended to be managed via git: record `git rev-parse HEAD:source_doc.md` in the skeleton's generation comment

---

## Role in the LLM Wiki Paradigm

If operating within Karpathy's LLM Wiki knowledge base system, this method serves as a **core Skill for the Ingest phase**:

| LLM Wiki Phase | Semantic Skeleton Method Role |
|----------------|------------------------------|
| **Ingest** | Invoked when new documents arrive in `raw/`; auto-generates L1 skeleton + L3 bridge, outputs to `compiled/` |
| **Lint** | Periodically runs Phase 6 quality gate, validates bridge anchor validity, produces "skeleton freshness" report |
| **Query** | At query time, executes Phase 8 three-layer retrieval: skeleton graph first → narrative block jump → vector retrieval fallback |
| **Rebase** | Runs Phase 9 incremental update after original revisions, rather than rebuilding from scratch |

---

## Quick Reference

```
# Full pipeline
/semantic-skeleton <dir>

# Quality gate only (skeleton already exists, check only)
/semantic-skeleton <dir> --mode quality-only

# Incremental update (original has changed)
/semantic-skeleton <dir> --mode update

# Mixed document set (lower threshold)
/semantic-skeleton <dir> --threshold 50

# Key files
vocabulary.md          # Entity + relation type + namespace registry (first-class artifact)
kg-entities.md         # L1: Entity skeleton
kg-rules.md            # L1: Business rules skeleton
kg-flows.md            # L1: Flow skeleton
kg-dataflow.md         # L1: Data flow skeleton
kg-shared.md           # L1: Global constraints & shared attributes
kg-bridge.md           # L3: Bridge index
catalog.md             # Document supermarket index
skeleton.schema.json   # Strong skeleton structure validation schema
graphify-mapping.json  # Verb → graph database edge type mapping table

# Key metrics
Orphan node rate < 5% | AMBIGUOUS edges = 0 | Bridge coverage >= 85% | Wiki-link density >= 0.15
```

---

## Troubleshooting

| Problem | Common Cause | Solution |
|---------|-------------|---------|
| Orphan node rate > 10% | Entities extracted but no relationship declarations | Return to Phase 4: check for missing edge declarations |
| AMBIGUOUS edges > 0 | Relationship inherently unclear in original text | Mark as INFERRED + reduce edge weight, or split into two more precise relationships |
| Bridge coverage < 85% | Skeleton does not cover all important original sections | Phase 5 coverage check: list uncovered sections, decide to skip (non-essential) or supplement |
| Unresolved references > 0 | LLM hallucinated non-existent entity names | Use `grep -ohP '\[\[\K[^\]]+' kg-*.md \| sort \| uniq` to list all references, cross-check against vocabulary.md |
| graphify output node count abnormal | Skeleton format deviates from Schema | Check against L1 syntax item by item, or run `skeleton.schema.json` validation |
| Vocabulary and skeleton inconsistent | Skeleton changed first, forgot to update vocabulary | Run Phase 6 edge type compliance check |
| Skeleton stale after original change | Anchor fingerprint mismatch but update not triggered | Run Phase 9 Diff detection, execute incremental Rebase |
| Negative knowledge omitted | Exclusion/prohibition clauses not explicitly modeled | Run Phase 6 negative knowledge omission audit |

---

## Appendix: Builder's Common Dilemmas Decision Guide

The following guide is aimed at **domain expert reviewers**, focusing on semantic correctness rather than syntactic correctness. Each entry includes a real-world scenario case and decision principle.

### 1. Expression Normalization vs. Semantic Proliferation

- **Typical scenario**: In an insurance policy, the first section states "This coverage includes A," while a later section states "A falls within the scope of benefit payment."
- **Decision principle**: If the wording difference serves only textual fluency with no additional constraints, treat as equivalent and allow normalization. If the verb choice reflects subtle differences in claim order or legal liability, preserve the difference.
- **Interactive confirmation**: LLM extracts both original wording variants for diff comparison, classifying into `[Confirmed Equivalent]` / `[Confirmed Not Equivalent]` / `[Uncertain]` (see Phase 4). Only `[Uncertain]` items are pushed for expert adjudication.

### 2. Granularity Selection

- **Typical scenario**: A clinical guideline describes "combined antibiotic therapy for severe pneumonia patients." Should this be one node, or split into patient, disease, drug, and regimen as four nodes?
- **Decision principle**: Split down to the **smallest unit that downstream business scenarios might independently use as query input or output**. If retrieval only needs the regimen as a whole, keep it as one node. If drug coverage statistics are needed, splitting is mandatory.
- **Interactive confirmation**: LLM lists potentially splittable sub-items; the human checks which need independent node status and which remain as internal attributes.

### 3. Identically Named Entity Across Contexts

- **Typical scenario**: In a legal code, "Party" in Chapter 3 has the right to sue; "Party" in Chapter 5 (enforcement phase) bears enforcement obligations.
- **Decision principle**: If an entity's behavior and constraints differ significantly across sections, direct merging is prohibited. Create contextual multi-node representations (e.g., `[[Party_LitigationPhase]]` and `[[Party_EnforcementPhase]]`), linked via `SAME_AS` edges.
- **Interactive confirmation**: LLM displays "topological neighbor relationship divergence" for identically named entities across sections; when divergence exceeds threshold, mandatory human isolation is triggered.

### 4. Temporal vs. Dependency

- **Typical scenario**: "After completing the application form, proceed to compliance review." Is this a temporal "next step" or a logical "dependency"?
- **Decision principle**: Check the original text for strongly constraining language. Time-only ordering → `NEXT_STEP`. If the preceding action not succeeding means the following action cannot trigger (strong logical constraint) → `DEPENDS_ON`. When uncertain, default to the safer side: use `DEPENDS_ON`.
- **Interactive confirmation**: LLM extracts linguistic signals from the original (e.g., "must/only then" vs. "subsequently/afterward"); human reviews.

### 5. Supplementing Domain Commonsense

- **Typical scenario**: A medical document states "patient takes aspirin" but does not state "aspirin is an antiplatelet drug," yet graph reasoning requires this knowledge.
- **Decision principle**: Domain consensus commonsense must **never be written directly into the skeleton's main structure** to avoid contaminating document fidelity. It may be placed in the bridge index's "extended annotation attributes" with an explicit `source: domain_knowledge` label.
- **Interactive confirmation**: LLM proactively alerts when causal chain breaks are detected; the human decides whether to store as annotation or introduce an independent "domain foundational knowledge graph."

### 6. Handling Negative Knowledge

- **Typical scenario**: "This liability does not apply to patients with pre-existing conditions."
- **Decision principle**: Exclusionary and negative knowledge must be **100% explicitly present in the skeleton**. Never use "no edge" in the graph to express "no relationship." Must use strong negative verbs (`EXCLUDES`, `RESTRICTS`, `BLOCKS`) and tag with `type: exclusion` in the bridge.
- **Interactive confirmation**: LLM automatically identifies negative modifiers (not, never, prohibited, excluded, forbidden), highlighting them for expert review of applicability boundaries.

### 7. Cross-Document Conflicts

- **Typical scenario**: A primary insurance contract states "deductible is $100," while an endorsement rider states "deductible reduced to $0."
- **Decision principle**: The semantic skeleton, as an objective parsing layer, **does not make a final compliance ruling on conflicts between documents**. Instead, capture both conflicting conclusions simultaneously, tag the corresponding edges/nodes with the same `conflict_id` in the bridge index to form a mutual-exclusion association, and expose the conflict to downstream reasoning engines or the end user.
- **Interactive confirmation**: LLM automatically detects attribute value conflicts or logical oppositions for the same entity across documents, tags them as conflicts, and reports for human review.
