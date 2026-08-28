# Contributing

This template accepts project-independent improvements to FPGA engineering structure, documentation, validation, and tooling.

## Before changing files

1. Read `CLAUDE.md`.
2. Read `PROJECT.yaml` and preserve unknown project facts as empty values.
3. For RTL or constraints, read `doc/architecture/SPEC.md` and `doc/guides/PITFALLS.md`.
4. For documentation, read `doc/standards/DOC_MAINTENANCE.md`.

## Change boundaries

- Production RTL uses Verilog / IEEE 1364-2001 and `.v` files.
- Do not add project-specific devices, boards, pins, clocks, protocols, or test evidence to the template.
- Do not commit generated Vivado, simulator, Verilator, Python, report, or bitstream outputs.
- Keep scripts and Makefiles ASCII-only, without BOM or non-ASCII comments.
- Keep each fact or rule in its designated single source of truth.
- Add reusable negative knowledge to `doc/guides/PITFALLS.md` using its four-part format.

## Verification

Run the complete template gate before submitting a change:

```bash
bash scripts/check_template.sh
```

The command must exit with status 0 and end with `GATE: PASS` and `ALL PASS`. Update `CHANGELOG.md` with the reason, scope, and verification evidence for the change.
