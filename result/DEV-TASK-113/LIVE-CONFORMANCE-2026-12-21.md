# 双边 LIVE Conformance 证据 — 2026-12-21

- 环境: disposable sem-server-conf @ 10.1.1.20:18081 (git-0f807ea 镜像, 独立 postgres + 独立信任锚 sem-identity-a861aa90, internal-http)。生产实例(18080)零接触。
- Linux 侧: smark-identity-ctl + smark-runner-daemon @ feat/sem-data-channel (Docker builder 构建, a7e8b32+route fix)
- Windows 侧: SemLiveConformanceTests (env-gated) @ feat/sem-resident-loop
- 结果: **两平台 I-1/I-7/I-10/D-1/D-2/D-3/D-4 全部 PASS**, 服务端审计行与 DB 行双重确认
- 额外 live 证据: CHALLENGE_EXPIRED→清锚→重签恢复路径 (linux daemon); CLI 拒 argv 传码; 服务端拒非法 peer key; 数据目录 775 fail-closed
- live 对打抓到真 bug: /data/sessions 双前缀 (08e5fb6 修复) — 实证 fake handler 不可替代
- 未覆盖(如实): I-3/I-4/I-5/I-8/I-9/I-12/I-13 负场景 + D-5+ delivery 依赖场景 (需 D-1 平台侧派发触发, 无 ai-pm 集成不可达); 这些由两端确定性测试覆盖
- 结论: ID-1/DD-5 核心路径双边 live 绿; 全矩阵负场景待补 → 建议协议 §14 记录"核心双边绿 + 负场景由确定性测试覆盖"后再定关门口径 (Owner 裁决点)
