//! Throwaway audit probe for DEV-TASK-185 P0-05 / P0-06 / P1-02 (not committed).

use std::collections::HashMap;
use std::path::Path;
use std::sync::Arc;
use std::time::Duration;

use projc_service::auth::{Hs256Verifier, InboundAuth, hs256_mint};
use projc_service::config::{Config, JwtConfig};
use projc_service::http::{HttpRequest, HttpResponse, call};
use projc_service::json::{Json, parse};
use projc_service::object::document::{parse_object, render_object};
use projc_service::server::ProjCReadServer as ProjCServer;

const SECRET: &[u8] = b"0123456789abcdef0123456789abcdef";
const TENANT: &str = "tenant-alpha";
const PROJ_A: &str = "proj-alpha";
const PROJ_B: &str = "proj-beta";
const OBJ_1: &str = "01JF0000000000000000000001";
const OBJ_2: &str = "01JF0000000000000000000002";
const OBJ_3: &str = "01JF0000000000000000000003";

fn make_auth() -> Arc<InboundAuth> {
    Arc::new(InboundAuth {
        verifier: Box::new(Hs256Verifier::new(SECRET.to_vec(), "projc")),
        allowed_callers: vec!["ai-pm".to_string()],
        allowed_tenants: vec![TENANT.to_string()],
    })
}

fn token_for(sub: &str) -> String {
    hs256_mint(SECRET, sub, "projc", 9_999_999_999_999)
}

fn write_repo_object(repo_root: &Path, project: &str, id: &str, title: &str, repo_key: &str) {
    let raw = format!(
        "---\nid: {id}\ntype: repository\nproject_id: {project}\ntitle: {title}\nsummary: {title} 摘要\ncreated_at: 2026-12-24T00:00:00.000Z\nupdated_at: 2026-12-24T00:00:00.000Z\n---\n\n```yaml\nspec_version: \"1\"\nbuild_shape: cargo-workspace\ncanonical_remote_reference: Idevance/congition\nrepo_key: {repo_key}\n```\n\n正文：{title}。\n"
    );
    let doc = parse_object(&raw, "test fixture object").expect("valid fixture object");
    let canonical = render_object(&doc).expect("canonical rendering");
    let disk = id.to_lowercase();
    let path = repo_root
        .join("projects")
        .join(project)
        .join("objects")
        .join(format!("{disk}.md"));
    std::fs::create_dir_all(path.parent().unwrap()).unwrap();
    std::fs::write(path, canonical).unwrap();
}

struct Harness {
    _repo: tempfile::TempDir,
    port: u16,
}

async fn start() -> Harness {
    let repo = tempfile::tempdir().unwrap();
    let root = repo.path();
    write_repo_object(root, PROJ_A, OBJ_1, "仓库一", "congition");
    write_repo_object(root, PROJ_A, OBJ_2, "仓库二", "ai-pm");
    write_repo_object(root, PROJ_A, OBJ_3, "仓库三", "frontend");
    std::fs::create_dir_all(root.join("projects").join(PROJ_B)).unwrap();
    std::fs::create_dir_all(root.join("projects").join(PROJ_B).join("objects")).unwrap();
    let cfg = Config {
        listen: "127.0.0.1:0".into(),
        projc_audience: "projc".into(),
        allowed_callers: vec!["ai-pm".to_string()],
        allowed_tenants: vec![TENANT.to_string()],
        jwt: JwtConfig::Hs256 {
            secret_env: "UNUSED".into(),
        },
        repo_root: root.to_path_buf(),
    };
    let server = ProjCServer::assemble(cfg, make_auth()).await.unwrap();
    let port = server.local_addr().port();
    tokio::spawn(async move {
        let _ = server.run().await;
    });
    Harness { _repo: repo, port }
}

async fn http(port: u16, method: &str, path: &str, sub: Option<&str>) -> HttpResponse {
    let mut headers = HashMap::new();
    if let Some(sub) = sub {
        headers.insert("Authorization".to_string(), format!("Bearer {}", token_for(sub)));
    }
    let req = HttpRequest {
        method: method.into(),
        path: path.into(),
        headers,
        body: Vec::new(),
    };
    call(
        "127.0.0.1",
        port,
        &req,
        Duration::from_secs(2),
        Duration::from_secs(5),
    )
    .await
    .unwrap()
}

fn error_code(resp: &HttpResponse) -> String {
    let body = parse(&String::from_utf8(resp.body.clone()).unwrap()).unwrap();
    body.get("error")
        .and_then(|e| e.get("code"))
        .and_then(|c| c.as_str())
        .unwrap_or("<none>")
        .to_string()
}

fn assert_resp(resp: &HttpResponse, status: u16, code: &str, what: &str) {
    let body = String::from_utf8_lossy(&resp.body).to_string();
    assert_eq!(resp.status, status, "{what}: body={body}");
    if status >= 400 {
        assert_eq!(error_code(resp), code, "{what}: body={body}");
    }
}

fn json(resp: &HttpResponse) -> Json {
    parse(&String::from_utf8(resp.body.clone()).unwrap()).unwrap()
}

#[tokio::test]
async fn probe_projc_stage_order() {
    let h = start().await;

    let r = http(h.port, "POST", "/v1/projc/projects", None).await;
    assert_resp(&r, 405, "METHOD_NOT_ALLOWED", "POST without token");
    let r = http(h.port, "GET", "/v1/projc/projects?broken", None).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "malformed query without token");

    let r = http(h.port, "GET", "/v1/projc/projects?tenant_id=tenant-other", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "out-of-scope tenant without token");
    let r = http(h.port, "GET", "/v1/projc/projects?tenant_id=tenant-other", Some("ai-pm")).await;
    assert_resp(&r, 403, "AUTHORIZATION_DENIED", "out-of-scope tenant");
    let r = http(h.port, "GET", "/v1/projc/projects?tenant_id=tenant-alpha", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "in-scope tenant without token");
    let r = http(h.port, "GET", "/v1/projc/projects?tenant_id=tenant-alpha", Some("ai-pm")).await;
    assert_resp(&r, 200, "", "project list accepts tenant_id");

    let r = http(h.port, "GET", "/v1/projc/projects?foo=1", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "unknown query without token");
    let r = http(h.port, "GET", "/v1/projc/projects?foo=1", Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "unknown query on project list");

    let r = http(h.port, "GET", "/v1/projc/nope", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "unknown route without token");
    let r = http(h.port, "GET", "/v1/projc/nope", Some("unknown-svc")).await;
    assert_resp(&r, 403, "AUTHORIZATION_DENIED", "non-allowlisted caller on unknown route");
    let r = http(h.port, "GET", "/v1/projc/nope", Some("ai-pm")).await;
    assert_resp(&r, 404, "NOT_FOUND", "unknown route with token");

    let base = format!("/v1/projc/projects/{PROJ_A}/objects");
    for q in ["limit=0", "limit=201", "limit=abc", "limit=2&limit=3", "cursor=garbage"] {
        let r = http(h.port, "GET", &format!("{base}?{q}"), Some("ai-pm")).await;
        assert_resp(&r, 400, "VALIDATION_FAILED", q);
    }
}

#[tokio::test]
async fn probe_projc_ids_and_cursor_scope() {
    let h = start().await;

    // ULID: 26-char Crockford, uniformly upper or lower; mixed case refused.
    let detail = format!("/v1/projc/projects/{PROJ_A}/objects");
    let mixed = "01Jf0000000000000000000001";
    let r = http(h.port, "GET", &format!("{detail}/{mixed}"), Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "mixed-case ULID");
    let bad_char = "01JF000000000000000000000I"; // 'I' is not Crockford
    let r = http(h.port, "GET", &format!("{detail}/{bad_char}"), Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "non-Crockford ULID");
    let r = http(h.port, "GET", &format!("{detail}/{}", OBJ_1.to_lowercase()), Some("ai-pm")).await;
    assert_resp(&r, 200, "", "all-lowercase ULID");

    // cursor bound to (Workspace instance, query shape incl. limit)
    let base = format!("/v1/projc/projects/{PROJ_A}/objects");
    let r = http(h.port, "GET", &format!("{base}?limit=2"), Some("ai-pm")).await;
    assert_resp(&r, 200, "", "page 1");
    assert_eq!(
        json(&r).get("unreadable"),
        Some(&Json::Array(Vec::new())),
        "unreadable is an array (empty in this fixture)"
    );
    let cursor = match json(&r).get("next_cursor") {
        Some(Json::String(s)) => s.clone(),
        other => panic!("next_cursor: {other:?}"),
    };
    let r = http(h.port, "GET", &format!("{base}?limit=3&cursor={cursor}"), Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "cursor with different limit");
    let other = format!("/v1/projc/projects/{PROJ_B}/objects");
    let r = http(h.port, "GET", &format!("{other}?limit=2&cursor={cursor}"), Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "cursor used in another Project workspace");
    let r = http(h.port, "GET", &format!("{base}?limit=2&cursor={cursor}"), Some("ai-pm")).await;
    assert_resp(&r, 200, "", "cursor with same limit in same project");
}
