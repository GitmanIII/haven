# _swarm — how this swarm coordinates

One job: keep the lead and workers on Haven off each other's files, with all state on disk. The ownership map (single home) is `_shared/contracts/MODEL.md`.

- Runtime: herdr/hc (`hc --skill`, `herdr-app --skill`)
- Lead: see [lead.md](lead.md) — one lead integrates; update it on handoff
- Workers: one per workstream (`workstreams/01_core`, `02_ui_shell`, `03_ui_cards`); integration is the lead's (`workstreams/04_integration`)
- Current state: `README.md`, `workstreams/*/check.md`, `shots/`, `bin/haven`

## Ownership

Ownership and frozen files live in `_shared/contracts/MODEL.md`. Rule: one owner per file at a time. Never edit another owner's files or a frozen file; message the lead.

Frozen (lead only): `src/model.blood`, `src/ui/theme.blood`, `src/ui/msg.blood`, `src/ui/vm.blood`; lead also owns `AGENTS.md`, `CONTEXT.md`, `_shared/**`, `_tools/**`, `workstreams/**`, `main.blood`, `package.*`, `assets/**`, `README.md` per MODEL.md.

## Reporting

- Durable results: `workstreams/NN_*/check.md` first line `pass` or `fail: <why>`, with evidence there. No work pool is active; if one starts, use `_swarm/board/`.
- Short status to the lead: read [lead.md](lead.md) for the current address, then `hc send <address> "<status; evidence; open issues>"` (≤ 15 lines).
- Worker done means: check passes, `check.md` written, lead messaged. A worker `pass` is a claim until the lead re-runs the check.
- Worker blocked means: `check.md` first line `fail: <why>`, and the lead messaged with what is missing.
- Workers do not spawn sub-agents unless this contract explicitly says so.
- Lead handoff: the outgoing lead stops dispatching; the new lead writes its `$HC_TERMINAL_ID` to [lead.md](lead.md), tells live workers if any, and reads state from disk. No other file needs to change.

## Check

`python3 -I _tools/links.py` passes; every workstream check names a concrete command or act; the ownership map covers every file.
