# Labs

Each lab is self-contained: goal, topology, copy-paste prompt, and verification. Run them in order;
later labs assume the earlier ones are understood, not that they are still deployed.

| # | Lab | Topics |
| - | --- | ------ |
| 01 | [Dua PC, satu switch](01-dua-pc-satu-switch/README.md) | access ports, same-subnet ping |
| 02 | [VLAN + router-on-a-stick](02-vlan-router-on-a-stick/README.md) | 802.1Q trunk, subinterfaces |
| 03 | [Static routing](03-static-routing/README.md) | routed link, static routes |
| 04 | [OSPF + DHCP](04-ospf-dhcp/README.md) | OSPF area 0, DHCP pools |
| 05 | [ACL: block HTTP](05-acl-http/README.md) | extended ACL, server access |

## Before you start

- Agent sudah tersambung ke Packet Tracer (`pt_bridge_status` aktif).
- Jendela **MCP BUILDER** terbuka.
- Mulai dari workspace kosong: `File -> New` di Packet Tracer, atau hapus device dari lab sebelumnya.

## Verification standard

Gunakan bukti nyata, bukan klaim agent:

- `pt_verify_connectivity(from_device, to_ip)` untuk ping.
- `pt_read_routes`, `pt_read_ospf`, `pt_read_vlans`, `pt_read_acl` untuk konfigurasi.
- `pt_health_check` untuk link down atau IP duplikat.

Setelah deploy, tunggu STP (sekitar 30 detik) atau minta agent melakukan fast-forward sebelum
menyimpulkan ping gagal.

## Adding your own lab

Copy [`_template/`](_template/README.md) and follow [CONTRIBUTING.md](../CONTRIBUTING.md).
