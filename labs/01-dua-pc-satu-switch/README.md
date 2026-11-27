# Lab 01 - Dua PC, satu switch

## Goal

Membuktikan konektivitas dua host di subnet yang sama lewat satu switch access layer, tanpa router
dan tanpa gateway. Ini fondasi untuk semua lab berikutnya.

## Topology

```text
PC1 --- Fa0/1 [ SW1: 2960-24TT ] Fa0/2 --- PC2
```

## Addressing

| Device | Interface | IP | Mask | Gateway |
| ------ | --------- | -- | ---- | ------- |
| PC1 | FastEthernet0 | 192.168.10.10 | 255.255.255.0 | - |
| PC2 | FastEthernet0 | 192.168.10.11 | 255.255.255.0 | - |
| SW1 | VLAN 1 | unassigned | - | - |

## Prompt

```text
Buat topologi di Packet Tracer:
- 1 switch Cisco 2960-24TT bernama SW1
- 2 PC bernama PC1 dan PC2
- PC1 FastEthernet0 ke SW1 FastEthernet0/1
- PC2 FastEthernet0 ke SW1 FastEthernet0/2

Konfigurasi statis:
- PC1: 192.168.10.10/24
- PC2: 192.168.10.11/24
- tanpa gateway dan tanpa DNS

Deploy, fast-forward STP, lalu uji ping PC1 -> PC2 memakai alat verifikasi nyata.
Tampilkan hasil ping dan tabel MAC switch. Jangan menyimpulkan berhasil tanpa output ping.
```

## Expected result

- Dua kabel straight terpasang, port switch berstatus up.
- PC1 dan PC2 berada di VLAN 1.
- Ping 192.168.10.11 dari PC1 berhasil (4/4).
- MAC table SW1 berisi dua MAC dinamis di VLAN 1.

## Verification

Minta agent menjalankan:

```text
pt_verify_connectivity(from_device="PC1", to_ip="192.168.10.11")
pt_read_mac_table(switch="SW1", vlan=1)
```

Yang diharapkan: ping diterima dan dua entry MAC di VLAN 1. Kalau ping gagal, cek:

```text
pt_health_check()
pt_inspect_ports(device="SW1", only_linked=True)
```

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
| ------ | ------------- | --------- |
| Ping 0/4 di percobaan pertama | Port switch masih STP listening/learning | Fast-forward, tunggu ~30 detik, ulangi ping |
| Link down | Port atau kabel salah | Cek `pt_inspect_ports(SW1)` dan perbaiki link |
| Ping hanya satu arah | IP/mask salah di salah satu host | Baca `pt_read_device_panel` untuk kedua PC |

## Cleanup

Hapus semua device atau `File -> New` sebelum lab 02.

## Challenge

Ganti salah satu PC ke 192.168.11.10/24 (subnet berbeda) tanpa gateway. Jelaskan mengapa ping gagal
meskipun kabel dan switch benar.
