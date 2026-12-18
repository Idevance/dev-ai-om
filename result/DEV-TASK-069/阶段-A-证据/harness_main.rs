//! Phase A executable-evidence harness for DEV-TASK-069 (SJA-02).
//!
//! Probes the `ServiceJwtCache::spawn_refresh_loop()` behaviour on
//! `digua_common_jwt` as pinned to `Idevance/infra main @ e57c3530`
//! (working tree `libs/common-jwt` verified byte-identical). The library
//! is exercised through its public API only; a raw-TCP mock origin stands
//! in for token-service, so no real token service is contacted.

use digua_common_jwt::{ServiceJwtCache, ServiceJwtConfig};
use std::collections::HashMap;
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Duration;
use tokio::io::{AsyncReadExt, AsyncWriteExt};
use tokio::net::{TcpListener, TcpStream};

#[derive(Clone, Copy, Debug)]
enum Mode {
    /// 200 with `expires_in` seconds (0 => immediately inside the window).
    Success(u64),
    /// 500 -> `TokenServiceUnavailable`.
    Fail500,
}

struct Mock {
    uri: String,
    mints: Arc<AtomicUsize>,
    default: Arc<Mutex<Mode>>,
    routing: Arc<Mutex<HashMap<String, Mode>>>,
}

async fn spawn_mock(default: Mode, routing: HashMap<String, Mode>, delay_ms: u64) -> Mock {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let addr = listener.local_addr().unwrap();
    let mints = Arc::new(AtomicUsize::new(0));
    let seq = Arc::new(AtomicUsize::new(0));
    let default = Arc::new(Mutex::new(default));
    let routing = Arc::new(Mutex::new(routing));
    let mints2 = mints.clone();
    let seq2 = seq.clone();
    let default2 = default.clone();
    let routing2 = routing.clone();
    tokio::spawn(async move {
        loop {
            let (sock, _) = match listener.accept().await {
                Ok(x) => x,
                Err(_) => break,
            };
            let mints = mints2.clone();
            let seq = seq2.clone();
            let default = default2.clone();
            let routing = routing2.clone();
            tokio::spawn(async move {
                let _ = handle(sock, default, routing, delay_ms, mints, seq).await;
            });
        }
    });
    Mock {
        uri: format!("http://{addr}"),
        mints,
        default,
        routing,
    }
}

fn find_sub(hay: &[u8], needle: &[u8]) -> Option<usize> {
    hay.windows(needle.len()).position(|w| w == needle)
}

async fn handle(
    mut sock: TcpStream,
    default: Arc<Mutex<Mode>>,
    routing: Arc<Mutex<HashMap<String, Mode>>>,
    delay_ms: u64,
    mints: Arc<AtomicUsize>,
    seq: Arc<AtomicUsize>,
) -> std::io::Result<()> {
    // Read until the end of the request head.
    let mut data: Vec<u8> = Vec::with_capacity(2048);
    let mut buf = [0u8; 2048];
    let head_end = loop {
        let n = sock.read(&mut buf).await?;
        if n == 0 {
            return Ok(());
        }
        data.extend_from_slice(&buf[..n]);
        if let Some(p) = find_sub(&data, b"\r\n\r\n") {
            break p;
        }
        if data.len() > 64 * 1024 {
            return Ok(());
        }
    };
    // Read the body per Content-Length.
    let head_text = String::from_utf8_lossy(&data[..head_end]).to_string();
    let clen: usize = head_text
        .split("\r\n")
        .find_map(|l| {
            let mut it = l.splitn(2, ':');
            let k = it.next()?.trim().to_ascii_lowercase();
            let v = it.next()?.trim().to_string();
            if k == "content-length" {
                v.parse().ok()
            } else {
                None
            }
        })
        .unwrap_or(0);
    let mut body: Vec<u8> = data[head_end + 4..].to_vec();
    while body.len() < clen {
        let n = sock.read(&mut buf).await?;
        if n == 0 {
            break;
        }
        body.extend_from_slice(&buf[..n]);
    }
    mints.fetch_add(1, Ordering::SeqCst);
    let body_text = String::from_utf8_lossy(&body).to_string();
    let aud = body_text
        .find("\"aud\":\"")
        .map(|i| body_text[i + 7..].split('"').next().unwrap().to_string());
    let mode = match &aud {
        Some(a) => routing.lock().unwrap().get(a).copied(),
        None => None,
    }
    .unwrap_or_else(|| *default.lock().unwrap());
    if delay_ms > 0 {
        tokio::time::sleep(Duration::from_millis(delay_ms)).await;
    }
    let n = seq.fetch_add(1, Ordering::SeqCst) + 1;
    let (status, payload) = match mode {
        Mode::Success(ttl) => (
            "200 OK",
            format!("{{\"access_token\":\"jwt-{n}\",\"expires_in\":{ttl}}}"),
        ),
        Mode::Fail500 => ("500 Internal Server Error", "boom".to_string()),
    };
    let resp = format!(
        "HTTP/1.1 {status}\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{payload}",
        payload.len()
    );
    sock.write_all(resp.as_bytes()).await?;
    sock.shutdown().await?;
    Ok(())
}

fn pem() -> String {
    // Test fixture from the audited checkout; used only by the library's
    // `prime_cache()`/`sign_local()` test helpers, never for HTTP mints.
    std::fs::read_to_string("D:/projects/infra/libs/common-jwt/tests/fixtures/test_private.pem")
        .expect("test private key fixture")
}

fn cache(uri: &str, skew: Duration) -> Arc<ServiceJwtCache> {
    Arc::new(ServiceJwtCache::new(
        ServiceJwtConfig {
            token_service_url: uri.to_string(),
            bootstrap_token: "test-bootstrap".into(),
            caller_service_name: "sja02-phase-a".into(),
            caller_tenant: 1,
            refresh_skew: skew,
            request_timeout: Duration::from_secs(2),
        },
        reqwest::Client::new(),
        pem(),
    ))
}

fn mints(mock: &Mock) -> usize {
    mock.mints.load(Ordering::SeqCst)
}

/// A1 / O-9: with no minted key yet, the loop must not pre-warm anything;
/// the first mint stays lazy on the first request.
#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn a1_first_mint_is_lazy_loop_does_not_prewarm() {
    let mock = spawn_mock(Mode::Success(3600), HashMap::new(), 0).await;
    let c = cache(&mock.uri, Duration::from_millis(200));
    let (_tx, rx) = tokio::sync::watch::channel(false);
    c.clone().spawn_refresh_loop(rx);
    tokio::time::sleep(Duration::from_millis(600)).await; // ~6 ticks
    assert_eq!(mints(&mock), 0, "loop must not mint before any key exists");
    let t = c.get("svc-a").await.unwrap();
    assert_eq!(t, "jwt-1");
    assert_eq!(mints(&mock), 1);
}

/// A2 / T-3 / C-7: while the cached token is outside the window, neither
/// the loop nor a request-path get() may mint.
#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn a2_no_mint_outside_the_window() {
    let mock = spawn_mock(Mode::Success(3600), HashMap::new(), 0).await;
    let c = cache(&mock.uri, Duration::from_millis(200));
    c.prime_cache("svc-a", Duration::from_secs(10)).await.unwrap();
    let (_tx, rx) = tokio::sync::watch::channel(false);
    c.clone().spawn_refresh_loop(rx);
    tokio::time::sleep(Duration::from_millis(600)).await; // ~6 ticks
    assert_eq!(mints(&mock), 0, "no mint while outside the window");
    let _ = c.get("svc-a").await.unwrap(); // cache hit
    assert_eq!(mints(&mock), 0, "get() outside the window must be a cache hit");
}

/// A3 / T-2 + T-4: once the token enters the pre-expiry window the loop
/// renews it without any business request, and the cache serves the NEW
/// token afterwards without another mint.
#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn a3_renews_in_window_and_updates_cache() {
    let mock = spawn_mock(Mode::Success(3600), HashMap::new(), 0).await;
    let c = cache(&mock.uri, Duration::from_millis(200));
    c.prime_cache("svc-a", Duration::from_millis(400)).await.unwrap();
    let (_tx, rx) = tokio::sync::watch::channel(false);
    c.clone().spawn_refresh_loop(rx);
    tokio::time::sleep(Duration::from_millis(800)).await;
    assert_eq!(mints(&mock), 1, "exactly one background renewal");
    let t2 = c.get("svc-a").await.unwrap();
    assert_eq!(t2, "jwt-1", "cache must serve the renewed token");
    let before = mints(&mock);
    let _ = c.get("svc-a").await.unwrap();
    assert_eq!(mints(&mock), before, "post-renewal get() must be a cache hit");
}

/// A4 / O-1 (PROVEN, stronger than predicted): dropping the shutdown
/// sender without sending `true` silently STOPS all renewals. Mechanism:
/// after the drop, `shutdown.changed()` is immediately ready (Err) on
/// every iteration, so `select!` always takes that arm; the freshly
/// created `sleep(interval)` future is polled once and dropped before its
/// deadline, so the tick arm is starved forever. The loop can only exit
/// when the watched value is `true` (it never is), so it spins without
/// renewing — silent death of proactive renewal plus a hot spin.
#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn a4_dropped_sender_silently_stalls_renewals() {
    let mock = spawn_mock(Mode::Success(0), HashMap::new(), 0).await;
    let c = cache(&mock.uri, Duration::from_millis(200));
    c.prime_cache("svc-a", Duration::from_millis(1)).await.unwrap();
    let (tx, rx) = tokio::sync::watch::channel(false);
    c.clone().spawn_refresh_loop(rx);
    tokio::time::sleep(Duration::from_millis(400)).await;
    let c1 = mints(&mock);
    assert!(c1 >= 2, "precondition: loop minting per tick, got {c1}");
    drop(tx); // sender dropped WITHOUT send(true)
    tokio::time::sleep(Duration::from_millis(900)).await; // ~9 would-be ticks
    let c2 = mints(&mock);
    assert_eq!(
        c2, c1,
        "after a dropped sender renewals must be shown to silently stop: {c1} -> {c2}"
    );
}

/// A5 / O-3: `refresh_skew = 0` yields a zero tick interval and no guard;
/// with an always-expired token the loop mints back-to-back, bounded only
/// by per-mint HTTP latency (observed ~10-15 ms each on loopback).
#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn a5_zero_skew_has_no_guard_hot_minting() {
    let mock = spawn_mock(Mode::Success(0), HashMap::new(), 0).await;
    let c = cache(&mock.uri, Duration::ZERO);
    c.prime_cache("svc-a", Duration::ZERO).await.unwrap();
    let (_tx, rx) = tokio::sync::watch::channel(false);
    c.clone().spawn_refresh_loop(rx);
    tokio::time::sleep(Duration::from_millis(500)).await;
    let n = mints(&mock);
    assert!(
        n > 15,
        "zero-skew loop must mint back-to-back with no interval floor, mints={n}"
    );
}

/// A6 / T-5 + O-5 + O-6: with token-service failing, the loop keeps
/// retrying at tick cadence (no tight loop); the unexpired-but-in-window
/// token is NOT served to get(); after recovery the next tick renews and
/// the cache is updated.
#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn a6_failure_cadence_stale_not_served_then_recovery() {
    let mock = spawn_mock(Mode::Fail500, HashMap::new(), 0).await;
    let c = cache(&mock.uri, Duration::from_millis(200));
    c.prime_cache("svc-a", Duration::from_millis(500)).await.unwrap();
    let (_tx, rx) = tokio::sync::watch::channel(false);
    c.clone().spawn_refresh_loop(rx);
    tokio::time::sleep(Duration::from_millis(1000)).await; // window opens ~300ms
    let f1 = mints(&mock);
    assert!(f1 >= 3, "expected tick-cadence failures, got {f1}");
    // Inside the window a failed renewal leaves the (still technically
    // valid) cached token unserved: get() attempts its own mint and fails.
    let got = c.get("svc-a").await;
    assert!(got.is_err(), "in-window token must not be served during failure");
    let m1 = mints(&mock);
    assert_eq!(m1, f1 + 1, "get() performed exactly its own failing mint");
    tokio::time::sleep(Duration::from_millis(500)).await;
    let f2 = mints(&mock);
    let delta = f2 - m1;
    assert!(delta >= 1 && delta <= 12, "tick-cadence retries, no tight loop: {delta}");
    // Recover the token service; the next tick must renew and update cache.
    *mock.default.lock().unwrap() = Mode::Success(3600);
    tokio::time::sleep(Duration::from_millis(400)).await;
    let m3 = mints(&mock);
    assert!(m3 >= f2 + 1, "recovery renewal must have happened: {f2} -> {m3}");
    let t = c.get("svc-a").await.unwrap();
    assert!(t.starts_with("jwt-"), "cache updated after recovery: {t}");
    assert_eq!(mints(&mock), m3, "post-recovery get() is a cache hit");
}

/// A7 / T-8 / C-8: a background renewal and 20 concurrent request-path
/// get() calls on the same key share ONE flight -> exactly one mint.
#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn a7_background_and_requests_share_one_flight() {
    let mock = spawn_mock(Mode::Success(3600), HashMap::new(), 80).await;
    let c = cache(&mock.uri, Duration::from_millis(200));
    c.prime_cache("svc-a", Duration::from_millis(210)).await.unwrap();
    let (_tx, rx) = tokio::sync::watch::channel(false);
    c.clone().spawn_refresh_loop(rx);
    tokio::time::sleep(Duration::from_millis(110)).await; // loop's first tick starts the leader mint
    let mut joins = Vec::new();
    for _ in 0..20 {
        let cc = c.clone();
        joins.push(tokio::spawn(async move { cc.get("svc-a").await.unwrap() }));
    }
    let mut tokens = Vec::new();
    for j in joins {
        tokens.push(j.await.unwrap());
    }
    assert!(
        tokens.iter().all(|t| t == &tokens[0]),
        "all callers must share the renewed token"
    );
    assert_eq!(tokens[0], "jwt-1");
    assert_eq!(mints(&mock), 1, "singleflight: one mint for loop + 20 getters");
}

/// A8 / T-6: two keys; one audience's endpoint fails while the other
/// renews. The failing key must not disturb the healthy key, and must
/// recover once its endpoint recovers.
#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn a8_two_keys_failure_isolation_and_recovery() {
    let routing = HashMap::from([
        ("svc-a".to_string(), Mode::Fail500),
        ("svc-b".to_string(), Mode::Success(3600)),
    ]);
    let mock = spawn_mock(Mode::Success(3600), routing, 0).await;
    let c = cache(&mock.uri, Duration::from_millis(200));
    c.prime_cache("svc-a", Duration::from_millis(250)).await.unwrap();
    c.prime_cache("svc-b", Duration::from_millis(250)).await.unwrap();
    let a1 = c.get("svc-a").await.unwrap();
    let b1 = c.get("svc-b").await.unwrap();
    let (_tx, rx) = tokio::sync::watch::channel(false);
    c.clone().spawn_refresh_loop(rx);
    tokio::time::sleep(Duration::from_millis(600)).await;
    // A: failing -> in-window token not served, get() mint fails.
    assert!(c.get("svc-a").await.is_err(), "svc-a must fail while its endpoint 500s");
    // B: healthy -> renewed, cache updated.
    let b2 = c.get("svc-b").await.unwrap();
    assert_ne!(b2, b1, "svc-b must have been renewed in the background");
    assert!(b2.starts_with("jwt-"), "svc-b serves the mock-renewed token");
    // Recover A; the next tick renews it.
    mock.routing.lock().unwrap().insert("svc-a".to_string(), Mode::Success(3600));
    tokio::time::sleep(Duration::from_millis(400)).await;
    let a2 = c.get("svc-a").await.unwrap();
    assert_ne!(a2, a1, "svc-a must recover after its endpoint recovers");
}

/// A9 / T-9: an explicit shutdown `true` stops the loop; mint counts go
/// flat afterwards.
#[tokio::test(flavor = "multi_thread", worker_threads = 4)]
async fn a9_explicit_shutdown_stops_the_loop() {
    let mock = spawn_mock(Mode::Success(0), HashMap::new(), 0).await;
    let c = cache(&mock.uri, Duration::from_millis(200));
    c.prime_cache("svc-a", Duration::from_millis(1)).await.unwrap();
    let (tx, rx) = tokio::sync::watch::channel(false);
    c.clone().spawn_refresh_loop(rx);
    tokio::time::sleep(Duration::from_millis(400)).await;
    let c1 = mints(&mock);
    assert!(c1 >= 2, "precondition: loop minting, got {c1}");
    tx.send(true).unwrap();
    tokio::time::sleep(Duration::from_millis(300)).await;
    let c2 = mints(&mock);
    tokio::time::sleep(Duration::from_millis(300)).await;
    let c3 = mints(&mock);
    assert!(
        c3.saturating_sub(c2) <= 1,
        "loop must stop after explicit shutdown: c2={c2} c3={c3}"
    );
    let _ = c1;
}
