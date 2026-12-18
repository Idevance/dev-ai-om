# Project: LMMS

- Project key: `lmms`
- Repository: [Idevance/infra](https://github.com/Idevance/infra) — 原 `luqizheng/lmms`，旧地址重定向至现名；公开品牌对齐见 infra `main` commit `7a410270`；2026-12-18 经 `gh repo view` 核验为 `Idevance/infra`（public，default branch `main`）
- Initial default branch: `main` (GitHub 元数据已核验)
- Relationship: AI-PM 的 LMMS SDK / 服务集成项目

## Purpose

为 AI-PM 提供 LMMS 能力与 SDK 接入。AI-PM 应直接消费正式发布的 LMMS SDK/API，而不是依赖未发布分支或复制实现。

## Integration Boundaries

- LMMS 的服务与 SDK 契约以仓库正式版本、发布包和兼容性说明为准。
- AI-PM 的锁定依赖版本、适配层和运行部署版本必须可追溯。
- 版本升级需要检查 API 兼容、测试覆盖和部署一致性；不得仅凭仓库 HEAD 推断实际使用版本。
- AI-PM 当前 Cargo.toml 已声明 digua_common_jwt / digua_common_consul / digua_file_sdk 1.9.0，registry=kellnr；AI-PM plan.md 记录 1.9.0 集成，但部分 SDK 发布/部署步骤仍待完成。Cargo.toml 声明不等于锁定、registry 可用或部署版本。

## Current Status

`Discovery in progress`. LMMS 当前 README 提供 Rust SDK 和 File Service / token-service 等服务入口；其 ai-context 快照最后核验日期为 2026-10-30，可能落后于 1.9.0 集成记录。AI-PM manifest 与 Cargo.lock 均已核实为 1.9.0，且 lockfile 来源为内部 Kellnr；cognivance-sem-sdk/protocol 与 cognivance-artifact-client 也已锁定 0.1.0。实际 registry 可用性和部署镜像/服务版本仍待核验。当前无 Open PR。详见 DEV-TASK-005。

## Service JWT hardening series (SJA)

Owner 于 2026-12-17/18 登记（Project Control Session）的 service JWT 后续系列。定义该系列的原始审计报告未中央注册（也不在 infra `main`），系列范围以 Owner 陈述为准；SJA-01 同样没有中央 Task 记录。

| Item | 内容 | 状态 |
|---|---|---|
| SJA-01 | `ServiceJwtCache` 冷启动 singleflight（消除并发重复 Mint） | **已完成**：[infra PR #75](https://github.com/Idevance/infra/pull/75) squash 合并 `main` 为 `e57c3530`（2026-12-17），PR head `fd8f8192`，5/5 CI 通过；发布门槛：含新增公开变体 `ServiceJwtError::TokenServiceUnavailableMessage` 的下一次 `digua_common_jwt` 发布必须为 **2.0.0 Major** 并附迁移说明，不得按 1.x 发布 |
| SJA-02 | 后台续签正式接入（Background Service JWT Renewal Integration，P1） | [DEV-TASK-069](../tasks/DEV-TASK-069-sja-02-background-service-jwt-renewal.md) **Completed** — infra PR #76 squash-merged `879a267c`; DEV-REVIEW-069 exact-head PASS; Owner accepted 2026-12-18; no release/version bump/deployment |
| SJA-03 | HTTP 401 一次性恢复 | [DEV-TASK-070](../任务/DEV-TASK-070-sja-03-服务-jwt-401-一次性-恢复.md) **In Review** — infra PR #78 squash-merged as `9289d3da`; independent exact-head review PASS; Owner authorized merge; explicit Task acceptance pending. Design PR #77 remains OPEN / Draft |
| SJA-04 | Bootstrap 凭证轮换 | [DEV-TASK-078](../任务/DEV-TASK-078-sja-04-bootstrap-credential-rotation-audit.md) **In Progress · Phase B design candidate delivered** — Owner selected automatic rotation and authorized design; leading candidate is independent control-plane rotator + secret manager, conditional on platform capability proof; idempotency and authority decisions remain open; no implementation authorized |
| SJA-05 | JWT Provider 抽象 | 未启动 |
| SJA-06 | HTTP Client 集成 | 未启动 |
| SJA-07 | 服务迁移 | 未启动 |

执行顺序：SJA-01 → SJA-02 → SJA-03 → SJA-04 → SJA-05 → SJA-06 → SJA-07（Owner 陈述）。

## Evidence / Follow-up

- DEV-GOAL-001 / DEV-TASK-005
- 关键待核验：manifest vs Cargo.lock vs Kellnr vs deployed version、实际调用点、File Service 和 service-jwt/bootstrap 契约、LMMS 安全审计 follow-ups。
