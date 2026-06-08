# Vocabulary Registry
> Version: v1.0 | Generated: <date> | Corpus: <project-name>

This vocabulary is the baseline for all entity/relation/namespace registrations.
All node types and edge types in skeleton files must be registered here.

---

## Namespace Registry

| Prefix | Domain | Scope |
|--------|--------|-------|
| <!-- e.g. MED --> | <!-- e.g. Medical --> | <!-- e.g. Clinical and diagnostic entities --> |

---

## Entity Registry

| Entity ID | Label | Type | Namespace | Defined In | Status |
|-----------|-------|------|-----------|------------|--------|
| <!-- e.g. PROJ:EntityName --> | <!-- Label --> | <!-- e.g. NodeType, ArchLayer, Interface, BusinessRule --> | <!-- namespace prefix --> | <!-- source-file.md §X.Y --> | @tentative |

Entity types: `NodeType` (instantiable graph node in the schema), `ArchLayer` (architecture layer), `Interface` (interface contract), `DesignPrinciple` (design principle/commitment), `Pipeline` (pipeline/mechanism), `SummaryNode` (narrative summary).

---

## Relation Registry

### Structural Meta-Relations (from skeleton skill vocabulary)

| Relation | Category | Defined In |
|----------|----------|------------|
| BELONGS_TO | structural | vocabulary.md v1.0 |
| HAS_PART | structural | vocabulary.md v1.0 |
| IS_A | structural | vocabulary.md v1.0 |
| NEXT_STEP | flow | vocabulary.md v1.0 |
| DEPENDS_ON | causal | vocabulary.md v1.0 |
| TRIGGERS | causal | vocabulary.md v1.0 |
| EXCLUDES | constraint | vocabulary.md v1.0 |
| RESTRICTS | constraint | vocabulary.md v1.0 |
| MUST_SATISFY | constraint | vocabulary.md v1.0 |
| OVERRIDES | constraint | vocabulary.md v1.0 |
| MAPS_TO | mapping | vocabulary.md v1.0 |
| REFERENCES | reference | vocabulary.md v1.0 |
| SUMMARIZES | summary | vocabulary.md v1.0 |
| DERIVED_FROM | summary | vocabulary.md v1.0 |
| SAME_AS | equivalence | vocabulary.md v1.0 |

### Domain-Specific Schema Relations

| Relation | Category | Defined In |
|----------|----------|------------|
| <!-- Add domain-specific relation types here --> | <!-- category --> | <!-- source --> |

---

## Version Log

| Version | Date | Change | Affected Entities |
|---------|------|--------|-------------------|
| v1.0 | <date> | Initial baseline | — |

## @deprecated / @since Evolution Register

| Old Item | Status | Migration Target | Source |
|----------|--------|------------------|--------|
| <!-- e.g. OLD_RELATION_TYPE --> | <!-- @deprecated v1.0 --> | <!-- → NEW_RELATION_TYPE --> | <!-- source §X.Y --> |
