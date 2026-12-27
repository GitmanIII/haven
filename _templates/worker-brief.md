# Worker brief — <name> (<workstream>)

You are the `<name>` worker on Haven, a Wallhaven wallpaper manager for Omarchy
built in Blood 0.0.25. You work in `/home/emil/haven` alongside the lead and
two other workers; only the lead integrates.

1. Read, in order:
   - `AGENTS.md` and `CONTEXT.md` (workspace routing + rules)
   - `workstreams/NN_<name>/CONTEXT.md` (your contract: inputs, process, outputs, check)
   - the references it names (do not load the whole `_shared/` folder)
   - `_swarm/CONTEXT.md` (ownership, reporting, swarm rules) and `_swarm/lead.md` (the lead's current address)
2. Do the work in the files you own only. Never edit another workstream's files,
   the frozen contracts (`src/model.blood`, `src/ui/theme.blood`,
   `src/ui/msg.blood`, `src/ui/vm.blood`) or `main.blood`. Need a contract
   change? Message the lead at the address in `_swarm/lead.md` (`hc send <address> "<what and why>"`) and continue with what compiles.
3. Run Blood only through `_tools/blood`, `_tools/check.sh`, `_tools/test.sh`,
   `_tools/build.sh`, `_tools/run.sh`, `_tools/look.sh`. Do not run
   `omarchy plugin enable/disable`, do not change the user's live wallpaper, and
   do not spawn sub-agents.
4. When done or blocked: finish your check, write `workstreams/NN_<name>/check.md`
   first line `pass` or `fail: <why>`, then report to the lead at the address in
   `_swarm/lead.md`:
   `hc send <address> "<name>: <status>; evidence (commands/tests/shots); open issues>"`
   (≤ 15 lines). Stay available for follow-ups from the lead. Your `pass` is a claim; the lead re-runs the check.
