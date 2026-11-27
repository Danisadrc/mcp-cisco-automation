# MCP Cisco Automation

AI-assisted Cisco Packet Tracer labs for practicing CCNA-style networking with an MCP agent.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Cisco Packet Tracer](https://img.shields.io/badge/Packet%20Tracer-8.2%2B-blue)](https://www.netacad.com/)
[![MCP](https://img.shields.io/badge/MCP-stdio-8A2BE2)](https://modelcontextprotocol.io/)

> **Attribution:** this repository is a lab pack built on top of the open-source
> [MCP-Packet-Tracer](https://github.com/Mats2208/MCP-Packet-Tracer) project by Mateo (Mats2208).
> The MCP server is installed as a dependency; the lab scenarios, Indonesian setup documentation,
> prompt playbook, and bridge health-check script in this repo were written for this project.

## What this is

A repeatable lab pack that lets an AI agent build, configure, and verify Packet Tracer topologies
from natural-language prompts. Each lab contains a goal, an ASCII topology, a copy-paste prompt,
and the exact checks that prove the lab works.

It is useful if you want to:

- practice CCNA topics without wiring every device by hand;
- learn how MCP servers, local bridges, and Packet Tracer's Script Engine fit together;
- give a class or study group a consistent set of Packet Tracer exercises.

## Lab catalog

| # | Lab | Topics | Level |
| - | --- | ------ | ----- |
| 01 | [Dua PC, satu switch](labs/01-dua-pc-satu-switch/README.md) | access ports, same-subnet connectivity, ping | beginner |
| 02 | [VLAN + router-on-a-stick](labs/02-vlan-router-on-a-stick/README.md) | 802.1Q trunks, subinterfaces, inter-VLAN routing | intermediate |
| 03 | [Static routing](labs/03-static-routing/README.md) | routed link, static routes, verification | intermediate |
| 04 | [OSPF + DHCP](labs/04-ospf-dhcp/README.md) | OSPF area 0, DHCP pools, leases | intermediate |
| 05 | [ACL: block HTTP](labs/05-acl-http/README.md) | extended ACLs, server access, counters | advanced |

Start with the [lab index](labs/README.md) and the [lab template](labs/_template/README.md).

## How it works

```text
AI agent (opencode / Claude Code / Codex / ...)
   |  MCP stdio: pt_* tools
   v
packet-tracer-mcp server (stdio; HTTP transport :39400 optional)
   |  authenticated HTTP bridge (:54321) or file mailbox
   v
MCP Control Center (Packet Tracer extension)
   |  runs JavaScript in PT's Script Engine
   v
Cisco Packet Tracer: devices, links, IOS configs, verification
```

The agent plans and validates a topology, generates JavaScript and IOS commands, and sends them
through the bridge. The extension polls the bridge and executes the commands inside Packet Tracer.
See [docs/arsitektur.md](docs/arsitektur.md) for the full flow and the token model.

## Requirements

- Windows 10/11 (the `[ui]` extra used for window capture is Windows-only)
- Cisco Packet Tracer 8.2+ (tested on 9.0.1)
- Python 3.11+ and [uv](https://docs.astral.sh/uv/)
- An MCP client: opencode, Claude Code, Codex, or any stdio-capable client
- The **MCP Control Center** Packet Tracer extension (see the setup guide)

## Quick start

1. **Install uv** (if missing):

   ```powershell
   powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
   ```

2. **Register the MCP server.** For opencode, merge this into
   `%USERPROFILE%\.config\opencode\opencode.json`:

   ```json
   {
     "mcp": {
       "packet-tracer": {
         "type": "local",
         "command": [
           "C:\\Users\\YOUR_USER\\.local\\bin\\uvx.exe",
           "--from",
           "packet-tracer-mcp[ui]",
           "packet-tracer-mcp",
           "--stdio"
         ],
         "enabled": true
       }
     }
   }
   ```

   Claude Code (PowerShell):

   ```powershell
   claude mcp add --scope user --transport stdio packet-tracer "--" uvx --from "packet-tracer-mcp[ui]" packet-tracer-mcp --stdio
   ```

3. **Install the agent skill** (recommended; it teaches the agent the real PT API):

   ```powershell
   uvx --from "packet-tracer-mcp[ui]" packet-tracer-mcp install-skill
   ```

4. **Install the Packet Tracer extension** and enable it. Full walkthrough:
   [docs/panduan-instalasi.md](docs/panduan-instalasi.md).

5. **Restart your agent**, open Packet Tracer, and open `Extensions -> MCP BUILDER`.

6. **Verify the bridge:**

   ```powershell
   .\scripts\check-bridge.ps1
   ```

   Then ask the agent to call `pt_bridge_status`. It should report an active, connected bridge.

## Example prompt

```text
Buat topologi: 1 switch Cisco 2960 dan 2 PC.
PC1 = 192.168.10.10/24, PC2 = 192.168.10.11/24, terhubung ke switch.
Deploy ke Packet Tracer, lalu ping dari PC1 ke PC2 dan laporkan hasilnya.
```

The agent should call `pt_list_devices` first, then plan, deploy, and verify with a real ping.
More examples: [docs/tips-prompt.md](docs/tips-prompt.md).

## Repository layout

```text
mcp-cisco-automation/
  README.md
  LICENSE                  MIT (this repo's content)
  NOTICE                   attribution and trademark notes
  CONTRIBUTING.md          how to add a lab
  docs/
    panduan-instalasi.md   Indonesian setup guide (Windows)
    arsitektur.md          bridge, token, and execution flow
    tips-prompt.md         prompt patterns that work
  labs/
    _template/             blank lab skeleton
    01...05/               lab scenarios with prompts + verification
  scripts/
    check-bridge.ps1       local health check (ports, token, extension)
```

## Credits

- [Mats2208/MCP-Packet-Tracer](https://github.com/Mats2208/MCP-Packet-Tracer) — the MCP server and
  Packet Tracer extension this project depends on (MIT).
- Cisco Packet Tracer is a trademark of Cisco Systems, Inc. This project is not affiliated with,
  sponsored by, or endorsed by Cisco.

## License

The content of this repository is released under the [MIT License](LICENSE).
The dependency remains under its own MIT license; see [NOTICE](NOTICE).
