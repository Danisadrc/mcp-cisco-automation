# Lab 02 - VLAN + router-on-a-stick

## Goal

Memisahkan dua departemen ke VLAN berbeda dan menghubungkannya lewat satu link trunk ke router
(subinterface 802.1Q).

## Topology

```text
                 Gi0/0
        +---------+---------+
        | R1: 2911          |
        +---------+---------+
                  |
              Gi0/1 trunk
        +---------+---------+
        | SW1: 2960-24TT    |
        +--+----+----+----+-+
         Fa0/1 Fa0/2 Fa0/3 Fa0/4
           |     |     |     |
          PC1   PC2   PC3   PC4
         VLAN10 VLAN10 VLAN20 VLAN20
```

## Addressing

| Device | Interface | IP | Mask | Gateway | VLAN |
| ------ | --------- | -- | ---- | ------- | ---- |
| R1 | Gi0/0.10 | 192.168.10.1 | 255.255.255.0 | - | 10 |
| R1 | Gi0/0.20 | 192.168.20.1 | 255.255.255.0 | - | 20 |
| PC1 | Fa0 | 192.168.10.10 | 255.255.255.0 | 192.168.10.1 | 10 |
| PC2 | Fa0 | 192.168.10.11 | 255.255.255.0 | 192.168.10.1 | 10 |
| PC3 | Fa0 | 192.168.20.10 | 255.255.255.0 | 192.168.20.1 | 20 |
| PC4 | Fa0 | 192.168.20.11 | 255.255.255.0 | 192.168.20.1 | 20 |

VLAN: 10 = SALES, 20 = IT.

## Prompt

```text
Buat topologi router-on-a-stick di Packet Tracer:
- R1 Cisco 2911, SW1 Cisco 2960-24TT, 4 PC (PC1-PC4)
- R1 GigabitEthernet0/0 ke SW1 GigabitEthernet0/1 (trunk)
- PC1 ke Fa0/1, PC2 ke Fa0/2, PC3 ke Fa0/3, PC4 ke Fa0/4

Switch:
- VLAN 10 SALES, VLAN 20 IT
- Fa0/1 dan Fa0/2 access VLAN 10
- Fa0/3 dan Fa0/4 access VLAN 20
- Gi0/1 trunk 802.1Q

Router:
- subinterface Gi0/0.10, encapsulation dot1Q 10, IP 192.168.10.1/24
- subinterface Gi0/0.20, encapsulation dot1Q 20, IP 192.168.20.1/24

PC statis:
- PC1 .10, PC2 .11 (VLAN 10), PC3 .10, PC4 .11 (VLAN 20)
- gateway masing-masing .1

Deploy, fast-forward, lalu ping PC1 -> PC3 dan PC1 -> PC2.
Buktikan dengan pt_read_vlans(SW1), pt_read_routes(R1), dan hasil ping nyata.
```

## Expected result

- Dua VLAN ada di database SW1; empat port access berada di VLAN yang benar.
- Gi0/1 SW1 trunk, native VLAN 1.
- R1 punya dua connected route: 192.168.10.0/24 dan 192.168.20.0/24.
- Ping intra-VLAN (PC1 -> PC2) dan inter-VLAN (PC1 -> PC3) sama-sama berhasil.

## Verification

```text
pt_read_vlans(switch="SW1")
pt_read_routes(device="R1")
pt_verify_connectivity(from_device="PC1", to_ip="192.168.10.11")
pt_verify_connectivity(from_device="PC1", to_ip="192.168.20.10")
```

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
| ------ | ------------- | --------- |
| Ping antar-VLAN gagal | Trunk tidak terbentuk / VLAN tidak ada | Cek `pt_read_vlans(SW1)` dan status trunk |
| Ping intra-VLAN gagal | Port access salah VLAN | Cek access port di `pt_read_vlans(SW1)` |
| Router tidak punya route VLAN | Subinterface belum up atau IP salah | Cek `pt_inspect_ports(device="R1")` |

## Cleanup

`File -> New` sebelum lab 03.

## Challenge

Batasi trunk hanya mengizinkan VLAN 10 dan 20, lalu jelaskan efeknya saat VLAN 30 ditambahkan.
