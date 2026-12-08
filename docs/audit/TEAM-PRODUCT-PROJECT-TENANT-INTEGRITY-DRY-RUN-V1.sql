-- Team / Product / Project same-Tenant integrity report V1.
-- READ ONLY: SELECT-only; no temp tables, DDL, DML or backfill.
-- Run only after separate Owner authorization for a live database inventory.
-- Every row returned is a data-integrity issue requiring investigation before composite FKs.
-- This report intentionally includes withdrawn Product-Project links: historical rows
-- must remain tenant-consistent even though only active links participate in ownership mapping.

BEGIN TRANSACTION READ ONLY;

SELECT
    'team_member_team_tenant_mismatch'::text AS issue,
    tm.team_id::text AS subject_id,
    tm.principal_id::text AS related_id,
    tm.tenant_id::text AS stored_tenant_id,
    t.tenant_id::text AS referenced_tenant_id
FROM core.team_member tm
JOIN core.team t ON t.id = tm.team_id
WHERE tm.tenant_id IS DISTINCT FROM t.tenant_id

UNION ALL

SELECT
    'product_team_tenant_mismatch',
    p.id::text,
    p.team_id::text,
    p.tenant_id::text,
    t.tenant_id::text
FROM core.product p
JOIN core.team t ON t.id = p.team_id
WHERE p.tenant_id IS DISTINCT FROM t.tenant_id

UNION ALL

SELECT
    'product_member_product_tenant_mismatch',
    pm.product_id::text,
    pm.principal_id::text,
    pm.tenant_id::text,
    p.tenant_id::text
FROM core.product_member pm
JOIN core.product p ON p.id = pm.product_id
WHERE pm.tenant_id IS DISTINCT FROM p.tenant_id

UNION ALL

SELECT
    'product_project_link_product_tenant_mismatch',
    l.id::text,
    l.product_id::text,
    l.tenant_id::text,
    p.tenant_id::text
FROM core.product_project_link l
JOIN core.product p ON p.id = l.product_id
WHERE l.tenant_id IS DISTINCT FROM p.tenant_id

UNION ALL

SELECT
    'product_project_link_project_tenant_mismatch',
    l.id::text,
    l.project_id::text,
    l.tenant_id::text,
    pr.tenant_id::text
FROM core.product_project_link l
JOIN core.project pr ON pr.id = l.project_id
WHERE l.tenant_id IS DISTINCT FROM pr.tenant_id

UNION ALL

SELECT
    'project_member_project_tenant_mismatch',
    pm.project_id::text,
    pm.principal_id::text,
    pm.tenant_id::text,
    pr.tenant_id::text
FROM core.project_member pm
JOIN core.project pr ON pr.id = pm.project_id
WHERE pm.tenant_id IS DISTINCT FROM pr.tenant_id

ORDER BY issue, subject_id, related_id;

COMMIT;
