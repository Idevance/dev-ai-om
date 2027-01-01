//! Throwaway audit probe for DEV-TASK-185 P0-02 / P0-05 / P0-06 / P1-02 (not committed).

use std::collections::HashMap;
use std::path::Path;
use std::sync::Arc;
use std::time::Duration;

use kb_service::auth::{Hs256Verifier, InboundAuth, hs256_mint};
use kb_service::config::{Config, JwtConfig};
use kb_service::http::{HttpRequest, HttpResponse, call};
use kb_service::json::{Json, parse};
use kb_service::server::KbServer;

const SECRET: &[u8] = b"0123456789abcdef0123456789abcdef";
const TENANT: &str = "tenant-alpha";

fn make_auth() -> Arc<InboundAuth> {
    Arc::new(InboundAuth {
        verifier: Box::new(Hs256Verifier::new(SECRET.to_vec(), "kb")),
        allowed_callers: vec!["ai-pm".to_string()],
        allowed_tenants: vec![TENANT.to_string()],
    })
}

fn token_for(sub: &str) -> String {
    hs256_mint(SECRET, sub, "kb", 9_999_999_999_999)
}

fn write_file(root: &Path, rel: &str, content: &str) {
    let path = root.join(rel);
    std::fs::create_dir_all(path.parent().unwrap()).unwrap();
    std::fs::write(path, content).unwrap();
}

struct Harness {
    _repo: tempfile::TempDir,
    port: u16,
}

async fn start() -> Harness {
    let repo = tempfile::tempdir().unwrap();
    let root = repo.path();
    write_file(
        root,
        "documents/order-aggregation.md",
        "---\nid: kbdoc-order-aggregation\ntitle: 订单工单聚合设计说明\nsummary: 聚合视图的目标、数据边界与 SLA 约束。\ntags: [架构, 工单, SLA]\nkeywords:\n  - 聚合\n  - 工单\n---\n# 订单工单聚合设计说明\n\n正文：聚合层不保存状态副本。\n",
    );
    write_file(
        root,
        "documents/architecture/index.md",
        "---\nid: kbdoc-architecture\ntitle: 架构总览\nsummary: 架构主题入口文档。\ntags:\n  - 架构\n---\n# 架构总览\n\n入口正文。\n",
    );
    write_file(
        root,
        "documents/architecture/retrieval.md",
        "---\nid: kbdoc-architecture-retrieval\ntitle: 检索设计\nsummary: Markdown 直接检索。\n---\n# 检索设计\n\n正文。\n",
    );
    let cfg = Config {
        listen: "127.0.0.1:0".into(),
        kb_audience: "kb".into(),
        allowed_callers: vec!["ai-pm".to_string()],
        allowed_tenants: vec![TENANT.to_string()],
        jwt: JwtConfig::Hs256 {
            secret_env: "UNUSED".into(),
        },
        repo_root: root.to_path_buf(),
    };
    let server = KbServer::assemble(cfg, make_auth()).await.unwrap();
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
async fn probe_kb_stage_order() {
    let h = start().await;

    let r = http(h.port, "POST", "/v1/kb/documents", None).await;
    assert_resp(&r, 405, "METHOD_NOT_ALLOWED", "POST without token");
    let r = http(h.port, "GET", "/v1/kb/documents?broken", None).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "malformed query without token");

    let r = http(h.port, "GET", "/v1/kb/documents?tenant_id=tenant-other", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "out-of-scope tenant without token");
    let r = http(h.port, "GET", "/v1/kb/documents?tenant_id=tenant-other", Some("ai-pm")).await;
    assert_resp(&r, 403, "AUTHORIZATION_DENIED", "out-of-scope tenant");
    let r = http(h.port, "GET", "/v1/kb/documents?tenant_id=tenant-alpha", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "in-scope tenant without token");
    let r = http(h.port, "GET", "/v1/kb/documents?tenant_id=tenant-alpha", Some("ai-pm")).await;
    assert_resp(&r, 200, "", "document list accepts tenant_id");

    let r = http(h.port, "GET", "/v1/kb/documents?foo=1", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "unknown query without token");
    let r = http(h.port, "GET", "/v1/kb/documents?foo=1", Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "unknown query on list");

    let r = http(h.port, "GET", "/v1/kb/documents?tenant_id=tenant-other", Some("ai-pm")).await;
    assert_resp(&r, 403, "AUTHORIZATION_DENIED", "detail-scope tenant check");
    let r = http(
        h.port,
        "GET",
        "/v1/kb/documents/kbdoc-order-aggregation?limit=1",
        Some("ai-pm"),
    )
    .await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "limit not allowed on detail");

    let r = http(h.port, "GET", "/v1/kb/nope", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "unknown route without token");
    let r = http(h.port, "GET", "/v1/kb/nope", Some("unknown-svc")).await;
    assert_resp(&r, 403, "AUTHORIZATION_DENIED", "non-allowlisted caller on unknown route");
    let r = http(h.port, "GET", "/v1/kb/nope", Some("ai-pm")).await;
    assert_resp(&r, 404, "NOT_FOUND", "unknown route with token");

    for q in ["limit=0", "limit=201", "limit=abc", "limit=-1", "limit=2&limit=3", "cursor=garbage"] {
        let r = http(h.port, "GET", &format!("/v1/kb/documents?{q}"), Some("ai-pm")).await;
        assert_resp(&r, 400, "VALIDATION_FAILED", q);
    }
}

#[tokio::test]
async fn probe_kb_document_id_grammar_and_cursor_binding() {
    let h = start().await;
    let base = "/v1/kb/documents/";

    // grammar: 1..=128 ASCII; first byte alphanumeric; rest [A-Za-z0-9._-]
    let cases: Vec<(String, u16, &str)> = vec![
        ("a.b_c".to_string(), 404, "DOCUMENT_NOT_FOUND"),
        ("A_B-c".to_string(), 404, "DOCUMENT_NOT_FOUND"),
        ("a".repeat(128), 404, "DOCUMENT_NOT_FOUND"),
        ("a".repeat(129), 400, "VALIDATION_FAILED"),
        (".leading".to_string(), 400, "VALIDATION_FAILED"),
        ("_leading".to_string(), 400, "VALIDATION_FAILED"),
        ("a%20b".to_string(), 400, "VALIDATION_FAILED"),
        ("a%3Ab".to_string(), 400, "VALIDATION_FAILED"),
        ("kbdoc-order-aggregation".to_string(), 200, ""),
        ("KBDOC-ORDER-AGGREGATION".to_string(), 404, "DOCUMENT_NOT_FOUND"),
    ];
    for (id, status, code) in cases {
        let r = http(h.port, "GET", &format!("{base}{id}"), Some("ai-pm")).await;
        assert_resp(&r, status, code, &format!("document_id={id:?}"));
    }

    // cursor bound to the Workspace instance and to the limit
    let r = http(h.port, "GET", "/v1/kb/documents?limit=2", Some("ai-pm")).await;
    assert_resp(&r, 200, "", "page 1");
    let body = json(&r);
    assert_eq!(body.get("unreadable"), Some(&Json::Array(Vec::new())));
    assert_eq!(body.get("scan_truncated"), Some(&Json::Bool(false)));
    let cursor = match body.get("next_cursor") {
        Some(Json::String(s)) => s.clone(),
        other => panic!("next_cursor: {other:?}"),
    };
    let encoded: String = cursor
        .bytes()
        .map(|b| {
            if b.is_ascii_alphanumeric() || matches!(b, b'-' | b'.' | b'_' | b'~') {
                (b as char).to_string()
            } else {
                format!("%{b:02X}")
            }
        })
        .collect();
    let r = http(
        h.port,
        "GET",
        &format!("/v1/kb/documents?limit=1&cursor={encoded}"),
        Some("ai-pm"),
    )
    .await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "cursor redeemed with a different limit");
    let r = http(
        h.port,
        "GET",
        &format!("/v1/kb/documents?limit=2&cursor={encoded}"),
        Some("ai-pm"),
    )
    .await;
    assert_resp(&r, 200, "", "cursor redeemed with the same limit");
}
