//! Throwaway audit probe for DEV-TASK-185 P0-04 / P0-06 (not committed).
//! Exercises the real HTTP listener assembled exactly like production.

use std::collections::HashMap;
use std::path::Path;
use std::sync::Arc;
use std::time::Duration;

use pc_service::anchor::AnchorRegistry;
use pc_service::auth::{Hs256Verifier, InboundAuth, hs256_mint};
use pc_service::config::{AnchorConfig, Config, JwtConfig};
use pc_service::content::{ObjectDocument, ObjectFrontMatter, object_path};
use pc_service::http::{HttpRequest, HttpResponse, call};
use pc_service::json::{Json, parse};
use pc_service::server::PcServer;

const SECRET: &[u8] = b"0123456789abcdef0123456789abcdef";
const TENANT: &str = "tenant-alpha";
const PRODUCT_ANCHOR: &str = "product:prod-alpha";
const PLATFORM_ANCHOR: &str = "platform:tenant-alpha";
const OBJ_1: &str = "01JF0000000000000000000001";
const OBJ_2: &str = "01JF0000000000000000000002";
const OBJ_3: &str = "01JF0000000000000000000003";

fn make_auth() -> Arc<InboundAuth> {
    Arc::new(InboundAuth {
        verifier: Box::new(Hs256Verifier::new(SECRET.to_vec(), "pc")),
        allowed_callers: vec!["ai-pm".to_string()],
        allowed_tenants: vec![TENANT.to_string()],
    })
}

fn token_for(sub: &str) -> String {
    hs256_mint(SECRET, sub, "pc", 9_999_999_999_999)
}

fn write_object(root: &Path, id: &str, title: &str, body: &str) {
    let fm = ObjectFrontMatter {
        id: id.to_string(),
        kind: "feature".to_string(),
        product_id: "prod-alpha".to_string(),
        title: title.to_string(),
        summary: format!("{title} 摘要"),
        created_at: "2026-12-28T00:00:00Z".to_string(),
        updated_at: "2026-12-28T00:00:00Z".to_string(),
        evidence_commit: None,
    };
    let doc = ObjectDocument::assemble(fm, body).expect("valid object document");
    let path = root.join(object_path(id));
    std::fs::create_dir_all(path.parent().unwrap()).unwrap();
    std::fs::write(path, doc.render()).unwrap();
}

struct Harness {
    _data: tempfile::TempDir,
    _product: tempfile::TempDir,
    _platform: tempfile::TempDir,
    port: u16,
}

async fn start() -> Harness {
    let data = tempfile::tempdir().unwrap();
    let product = tempfile::tempdir().unwrap();
    let platform = tempfile::tempdir().unwrap();
    write_object(product.path(), OBJ_1, "对象一", "## 概述\n\n对象一正文。\n");
    write_object(product.path(), OBJ_2, "对象二", "## 概述\n\n对象二正文。\n");
    write_object(product.path(), OBJ_3, "对象三", "## 概述\n\n对象三正文。\n");
    let cfg = Config {
        data_dir: data.path().to_path_buf(),
        listen: "127.0.0.1:0".into(),
        pc_audience: "pc".into(),
        allowed_callers: vec!["ai-pm".to_string()],
        allowed_tenants: vec![TENANT.to_string()],
        jwt: JwtConfig::Static {
            token_env: "UNUSED".into(),
        },
        reservation_ttl_ms: 15 * 60 * 1000,
        anchors: vec![
            AnchorConfig {
                anchor_id: PRODUCT_ANCHOR.into(),
                root: product.path().to_path_buf(),
            },
            AnchorConfig {
                anchor_id: PLATFORM_ANCHOR.into(),
                root: platform.path().to_path_buf(),
            },
        ],
        catalog_dir: "objects".into(),
        aipm_base_url: None,
        outbound_token_env: None,
    };
    let registry = Arc::new(AnchorRegistry::open_all(&cfg.anchors).await.unwrap());
    let server = PcServer::assemble_defaults(cfg, make_auth(), registry, None, None)
        .await
        .unwrap();
    let port = server.local_addr().port();
    tokio::spawn(async move {
        let _ = server.run().await;
    });
    Harness {
        _data: data,
        _product: product,
        _platform: platform,
        port,
    }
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
async fn probe_pc_stage_order() {
    let h = start().await;

    // 1) method check (405) precedes authentication
    let r = http(h.port, "POST", "/v1/pc/anchors", None).await;
    assert_resp(&r, 405, "METHOD_NOT_ALLOWED", "POST anchors without token");

    // 2) query-syntax parse (400) precedes authentication
    let r = http(h.port, "GET", "/v1/pc/anchors?broken", None).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "malformed query without token");
    let r = http(h.port, "GET", "/v1/pc/anchors?a=1&a=2", None).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "duplicate query without token");

    // 3) authentication precedes tenant scope and everything after
    let r = http(h.port, "GET", "/v1/pc/anchors?tenant_id=tenant-other", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "out-of-scope tenant without token");

    // 4) tenant scope check (403) precedes route matching
    let r = http(h.port, "GET", "/v1/pc/anchors?tenant_id=tenant-other", Some("ai-pm")).await;
    assert_resp(&r, 403, "AUTHORIZATION_DENIED", "out-of-scope tenant on anchors");

    // 5) route match / per-route query whitelist (400) happens after auth+tenant:
    //    /v1/pc/anchors accepts NO query parameter at all, tenant_id included.
    let r = http(h.port, "GET", "/v1/pc/anchors?tenant_id=tenant-alpha", Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "in-scope tenant_id on anchors is rejected");
    let r = http(h.port, "GET", "/v1/pc/anchors?foo=1", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "unknown query without token -> 401 first");
    let r = http(h.port, "GET", "/v1/pc/anchors?foo=1", Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "unknown query on anchors");

    // 6) unknown route (404) after auth; allowlist (403) before route
    let r = http(h.port, "GET", "/v1/pc/nope", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "unknown route without token");
    let r = http(h.port, "GET", "/v1/pc/nope", Some("unknown-svc")).await;
    assert_resp(&r, 403, "AUTHORIZATION_DENIED", "non-allowlisted caller on unknown route");
    let r = http(h.port, "GET", "/v1/pc/nope", Some("ai-pm")).await;
    assert_resp(&r, 404, "NOT_FOUND", "unknown route with token");

    // 7) param validation for objects list
    let base = "/v1/pc/anchors/product%3Aprod-alpha/objects";
    for q in ["limit=0", "limit=201", "limit=abc", "limit=-1", "limit=2&limit=3", "cursor=garbage"] {
        let r = http(h.port, "GET", &format!("{base}?{q}"), Some("ai-pm")).await;
        assert_resp(&r, 400, "VALIDATION_FAILED", q);
    }
}

#[tokio::test]
async fn probe_pc_ids_anchor_and_cursor_binding() {
    let h = start().await;

    // anchors are sorted by byte order of anchor_id, not by config order
    let r = http(h.port, "GET", "/v1/pc/anchors", Some("ai-pm")).await;
    assert_resp(&r, 200, "", "list anchors");
    let body = json(&r);
    let anchors = match body.get("anchors") {
        Some(Json::Array(items)) => items.clone(),
        other => panic!("anchors: {other:?}"),
    };
    assert_eq!(anchors[0].get("anchor_id").and_then(|v| v.as_str()), Some(PLATFORM_ANCHOR));
    assert_eq!(anchors[1].get("anchor_id").and_then(|v| v.as_str()), Some(PRODUCT_ANCHOR));

    // invalid anchor format -> 400 after auth; unknown anchor -> 404 ANCHOR_NOT_FOUND
    let r = http(h.port, "GET", "/v1/pc/anchors/project%3Ax/objects", Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "invalid anchor_id form");
    let r = http(h.port, "GET", "/v1/pc/anchors/product%3Anope/objects", None).await;
    assert_resp(&r, 401, "AUTHENTICATION_FAILED", "unknown anchor without token");
    let r = http(h.port, "GET", "/v1/pc/anchors/product%3Anope/objects", Some("ai-pm")).await;
    assert_resp(&r, 404, "ANCHOR_NOT_FOUND", "unknown anchor");

    // platform anchor: tenant_id must match; product anchor: tenant_id optional (in scope)
    let platform = "/v1/pc/anchors/platform%3Atenant-alpha/objects";
    let r = http(h.port, "GET", platform, Some("ai-pm")).await;
    assert_resp(&r, 403, "AUTHORIZATION_DENIED", "platform anchor without tenant");
    let r = http(h.port, "GET", &format!("{platform}?tenant_id={TENANT}"), Some("ai-pm")).await;
    assert_resp(&r, 200, "", "platform anchor with matching tenant");
    let prod = "/v1/pc/anchors/product%3Aprod-alpha/objects";
    let r = http(h.port, "GET", &format!("{prod}?tenant_id={TENANT}"), Some("ai-pm")).await;
    assert_resp(&r, 200, "", "product anchor with in-scope tenant");
    let r = http(h.port, "GET", &format!("{prod}?tenant_id=tenant-other"), Some("ai-pm")).await;
    assert_resp(&r, 403, "AUTHORIZATION_DENIED", "product anchor with out-of-scope tenant");

    // object_id grammar `[A-Za-z0-9_-]{1,128}`; lookup lowercases the on-disk name
    let detail = "/v1/pc/anchors/product%3Aprod-alpha/objects";
    let r = http(h.port, "GET", &format!("{detail}/a.b"), Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "dot in PC object id");
    let r = http(h.port, "GET", &format!("{detail}/{}", OBJ_1.to_lowercase()), Some("ai-pm")).await;
    assert_resp(&r, 200, "", "lowercase ULID resolves the same object");
    assert_eq!(
        json(&r).get("object").and_then(|o| o.get("id")).and_then(|v| v.as_str()),
        Some(OBJ_1)
    );

    // cursor is bound to the Workspace instance AND the limit it was minted with
    let r = http(h.port, "GET", &format!("{prod}?limit=2"), Some("ai-pm")).await;
    assert_resp(&r, 200, "", "page 1");
    let cursor = match json(&r).get("next_cursor") {
        Some(Json::String(s)) => s.clone(),
        other => panic!("next_cursor: {other:?}"),
    };
    let r = http(h.port, "GET", &format!("{prod}?limit=3&cursor={cursor}"), Some("ai-pm")).await;
    assert_resp(&r, 400, "VALIDATION_FAILED", "cursor redeemed with a different limit");
    let r = http(h.port, "GET", &format!("{prod}?limit=2&cursor={cursor}"), Some("ai-pm")).await;
    assert_resp(&r, 200, "", "cursor redeemed with the same limit");
}
