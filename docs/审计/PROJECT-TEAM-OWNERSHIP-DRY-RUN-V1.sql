-- Project -> Team ownership reconciliation report V1.
-- READ ONLY: SELECT-only; no temp tables, DDL, DML, backfill or persistent settings.
-- Run only after separate Owner authorization for a live database inventory.
-- Suggested invocation:
--   psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f PROJECT-TEAM-OWNERSHIP-DRY-RUN-V1.sql
--
-- Interpretation:
--   CANDIDATE_* rows are proposals for human review, never automatic backfill instructions.
--   AMBIGUOUS_*, CONFLICT_*, INVALID_* and UNRESOLVED_* require manual investigation.
--   All Projects are included, including closed/deleted, to preserve ownership provenance.

BEGIN TRANSACTION READ ONLY;

WITH link_evidence AS (
    SELECT
        pr.id AS project_id,
        COUNT(l.id) AS active_link_count,
        COUNT(DISTINCT l.product_id) AS active_product_count,
        COUNT(DISTINCT p.team_id) FILTER (WHERE p.team_id IS NOT NULL) AS product_team_count,
        ARRAY_AGG(DISTINCT p.team_id ORDER BY p.team_id)
            FILTER (WHERE p.team_id IS NOT NULL) AS product_team_ids,
        COUNT(l.id) FILTER (
            WHERE l.tenant_id IS DISTINCT FROM pr.tenant_id
               OR p.id IS NULL
               OR p.tenant_id IS DISTINCT FROM pr.tenant_id
               OR p.team_id IS NULL
               OR t.id IS NULL
               OR t.tenant_id IS DISTINCT FROM pr.tenant_id
        ) AS active_link_integrity_issues
    FROM core.project pr
    LEFT JOIN core.product_project_link l
           ON l.project_id = pr.id
          AND l.withdrawn_at IS NULL
    LEFT JOIN core.product p
           ON p.id = l.product_id
    LEFT JOIN core.team t
           ON t.id = p.team_id
    GROUP BY pr.id
),
owner_evidence AS (
    SELECT
        pr.id AS project_id,
        COUNT(DISTINCT pm.principal_id)
            FILTER (WHERE person.kind = 'human') AS human_project_owner_count,
        COUNT(DISTINCT pm.principal_id)
            FILTER (WHERE person.kind = 'human' AND person.is_active) AS active_human_project_owner_count,
        COUNT(DISTINCT tm.team_id)
            FILTER (
                WHERE person.kind = 'human'
                  AND person.is_active
                  AND tm.team_id IS NOT NULL
                  AND tm.tenant_id = pr.tenant_id
                  AND team.tenant_id = pr.tenant_id
            ) AS owner_team_count,
        ARRAY_AGG(DISTINCT tm.team_id ORDER BY tm.team_id)
            FILTER (
                WHERE person.kind = 'human'
                  AND person.is_active
                  AND tm.team_id IS NOT NULL
                  AND tm.tenant_id = pr.tenant_id
                  AND team.tenant_id = pr.tenant_id
            ) AS owner_team_ids,
        COUNT(DISTINCT pm.principal_id)
            FILTER (
                WHERE person.kind = 'human'
                  AND tm.team_id IS NOT NULL
                  AND (team.id IS NULL OR tm.tenant_id IS DISTINCT FROM pr.tenant_id
                       OR team.tenant_id IS DISTINCT FROM pr.tenant_id)
            ) AS owner_membership_integrity_issues,
        ARRAY_AGG(DISTINCT pm.principal_id)
            FILTER (WHERE person.kind = 'human') AS human_project_owner_ids
    FROM core.project pr
    LEFT JOIN core.project_member pm
           ON pm.project_id = pr.id
          AND pm.tenant_id = pr.tenant_id
          AND pm.role = 'owner'
    LEFT JOIN core.principal person
           ON person.id = pm.principal_id
    LEFT JOIN core.team_member tm
           ON tm.principal_id = pm.principal_id
          AND tm.tenant_id = pr.tenant_id
    LEFT JOIN core.team team
           ON team.id = tm.team_id
    GROUP BY pr.id
),
evidence AS (
    SELECT
        pr.id AS project_id,
        pr.tenant_id,
        pr.code,
        pr.name,
        pr.status,
        le.active_link_count,
        le.active_product_count,
        le.product_team_count,
        le.product_team_ids,
        le.active_link_integrity_issues,
        oe.human_project_owner_count,
        oe.active_human_project_owner_count,
        oe.owner_team_count,
        oe.owner_team_ids,
        oe.owner_membership_integrity_issues,
        oe.human_project_owner_ids
    FROM core.project pr
    JOIN link_evidence le ON le.project_id = pr.id
    JOIN owner_evidence oe ON oe.project_id = pr.id
),
classified AS (
    SELECT *,
        CASE
            WHEN active_link_integrity_issues > 0
                THEN 'INVALID_ACTIVE_PRODUCT_LINK'
            WHEN owner_membership_integrity_issues > 0
                THEN 'INVALID_OWNER_TEAM_MEMBERSHIP'
            WHEN active_link_count > 0 AND product_team_count > 1
                THEN 'AMBIGUOUS_MULTI_PRODUCT_TEAMS'
            WHEN active_link_count > 0 AND product_team_count = 0
                THEN 'UNRESOLVED_LINK_OWNER'
            WHEN active_link_count > 0 AND product_team_count = 1
                 AND owner_team_count > 1
                THEN 'CONFLICT_OWNER_HAS_MULTIPLE_TEAMS'
            WHEN active_link_count > 0 AND product_team_count = 1
                 AND owner_team_count = 1
                 AND owner_team_ids IS DISTINCT FROM product_team_ids
                THEN 'CONFLICT_PRODUCT_VS_OWNER_TEAM'
            WHEN active_link_count > 0 AND product_team_count = 1
                 AND owner_team_count = 1
                 AND owner_team_ids = product_team_ids
                THEN 'CANDIDATE_LINK_AND_OWNER_AGREE'
            WHEN active_link_count > 0 AND product_team_count = 1
                 AND owner_team_count = 0
                THEN 'CANDIDATE_LINK_ONLY'
            WHEN active_link_count = 0 AND owner_team_count = 1
                THEN 'CANDIDATE_OWNER_ONLY'
            WHEN active_link_count = 0 AND owner_team_count > 1
                THEN 'AMBIGUOUS_OWNER_MULTI_TEAM'
            ELSE 'UNRESOLVED_NO_EVIDENCE'
        END AS classification
    FROM evidence
)
SELECT
    project_id,
    tenant_id,
    code,
    name,
    status,
    classification,
    COUNT(*) OVER (PARTITION BY classification) AS projects_in_classification,
    active_link_count,
    active_product_count,
    product_team_ids,
    human_project_owner_ids,
    human_project_owner_count,
    active_human_project_owner_count,
    owner_team_ids,
    owner_team_count,
    active_link_integrity_issues,
    owner_membership_integrity_issues
FROM classified
ORDER BY classification, tenant_id, code, project_id;

COMMIT;
