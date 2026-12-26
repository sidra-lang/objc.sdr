# AGENTS.md — Maintenance & PR Rules (`objc.sdr`)

Native Objective-C Runtime & Apple Blocks ABI bridge for Sidra (`macOS` / `iOS` / `iOS Simulator`).

## Branch, Worktree & Pull Request Workflow (No Direct Push to `main`)

`main` is protected on GitHub and gated by `Test & iOS Sim Check (darwin-arm64)`.

1. **Never edit or commit directly on `main` in a shared `~/code/objc.sdr` checkout**:
   - Keep `~/code/objc.sdr` strictly on clean `main` (`git pull --ff-only`).
   - Always open an isolated `git worktree` on a feature/fix branch (`git -C ~/code/objc.sdr worktree add -b <type>/<topic> <workspace>/objc-wt origin/main`).
2. **Open a Pull Request & wait for CI before merging**:
   - Push your branch (`git push -u origin <branch>`), open a PR via `gh pr create`, and merge only after `Test & iOS Sim Check (darwin-arm64)` passes (or enable `gh pr merge --squash --auto --delete-branch`).
   - Do not self-merge breaking public API changes without user review.

## Engineering Rules & Verification

- Keep `///` doc comments accurate on all `pub` items in `src/objc.sdr` (`sidra doc objc`).
- Every ObjC Block descriptor/trampoline or associated-object helper in `native/sdr_objc.c` must preserve GC root lifetime (`gc_handle_new` / `gc_handle_free`) across `extern init`, `dealloc`, and `_Block_copy` / `_Block_release`.
- Before opening a PR, run locally:
  ```sh
  MACOSX_DEPLOYMENT_TARGET=14.0 sidra check
  MACOSX_DEPLOYMENT_TARGET=14.0 sidra test
  MACOSX_DEPLOYMENT_TARGET=14.0 SIDRA_GC_HEAP_WORDS=4096 sidra test
  ```

## 纯 Sidra 工程铁律

- **纯 Sidra 铁律**：本仓库业务逻辑一律用纯 Sidra（`.sdr`）编写，只允许最小平台宿主胶水（如系统/Web/Metal/Audio API 桥接）；严禁绕道用 TS/JS/Swift/Python 等写业务逻辑。若 Sidra 语言或标准库对目标平台支持不足，优先补齐 Sidra 自身能力而非在下游绕道。
- **Verify 规范**：可判定不变量优先用 `sidra verify`（`verified def`）覆盖并接入热路径单一事实来源；严禁手写脱离生产迁移函数的独立纸面 `*_protocol.sdr` 模型。
