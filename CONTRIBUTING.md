# Contributing

Thanks for improving the lab pack. Keep changes focused and reproducible.

## Adding a lab

1. Copy `labs/_template/` to `labs/NN-short-name/`.
2. Fill every section: goal, topology, prompt, verification, cleanup.
3. Keep the prompt explicit about devices, models, ports, IPs, and masks. The agent should not have
   to guess.
4. Add the lab to the catalog table in `README.md` and to `labs/README.md`.
5. Test it on Packet Tracer 8.2+ (9.0.1 preferred). Paste the real verification output in the lab
   README only if it was actually produced.

## Rules

- Do not commit `.pkt`/`.pka` files or generated screenshots of copyrighted material.
- Do not copy code from MCP-Packet-Tracer into this repository without keeping its MIT notice.
- Prompts and docs may be in English or Indonesian; keep the language consistent within a lab.
- No secrets: tokens, personal paths, and emails must not appear in committed files.

## Commit style

Use short imperative messages, for example:

```text
labs: add OSPF + DHCP scenario
docs: fix bridge port table
```
