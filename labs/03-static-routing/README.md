# Lab 03 - Static routing

## Goal

Menghubungkan dua LAN yang berbeda network lewat dua router dan link /30, hanya dengan static
route. Setelah lab ini, learner bisa membedakan connected route dan route statis.

## Topology

```text
PC1 -- SW1 -- Gi0/0 [R1 2911] Gi0/1 ===== Gi0/1 [R2 2911] Gi0/0 -- SW2 -- PC2
                                                   10.0.0.0/30
```

## Addressing

| Device | Interface | IP | Mask | Gateway |
| ------ | --------- | -- | ---- | ------- |
| R1 | Gi0/0 | 192.168.1.1 | 255.255.255.0 | - |
| R1 | Gi0/1 | 10.0.0.1 | 255.255.255.252 | - |
| R2 | Gi0/0 | 192.168.2.1 | 255.255.255.0 | - |
| R2 | Gi0/1 | 10.0.0.2 | 255.255.255.252 | - |
| PC1 | Fa0 | 192.168.1.10 | 255.255.255.0 | 192.168.1.1 |
| PC2 | Fa0 | 192.168.2.10 | 255.255.255.0 | 192.168.2.1 |

## Prompt

```text
Buat topologi dua LAN dengan static routing di Packet Tracer:
- R1 dan R2 Cisco 2911
- SW1 dan SW2 Cisco 2960-24TT
- PC1 dan PC2
- R1 Gi0/0 ke SW1 Gi0/1, PC1 ke SW1 Fa0/1
- R2 Gi0/0 ke SW2 Gi0/1, PC2 ke SW2 Fa0/1
- R1 Gi0/1 ke R2 Gi0/1

Alamat:
- LAN1 192.168.1.0/24, R1 Gi0/0 = .1, PC1 = .10
- LAN2 192.168.2.0/24, R2 Gi0/0 = .1, PC2 = .10
- Link router 10.0.0.0/30, R1 = .1, R2 = .2
- PC gateway sesuai router LAN-nya

Routing tanpa protokol dinamis:
- Di R1 tambahkan static route ke 192.168.2.0/24 lewat 10.0.0.2
- Di R2 tambahkan static route ke 192.168.1.0/24 lewat 10.0.0.1

Deploy, lalu buktikan:
1. pt_read_routes di kedua router (harus ada route S),
2. pt_verify_connectivity PC1 -> 192.168.2.10.
Tampilkan output aslinya.
```

## Expected result

- Link antar-router 10.0.0.0/30 up di kedua sisi.
- R1: connected 192.168.1.0/24, 10.0.0.0/30; static `S 192.168.2.0/24 via 10.0.0.2`.
- R2: kebalikannya.
- Ping PC1 -> PC2 berhasil 4/4.

## Verification

```text
pt_read_routes(device="R1")
pt_read_routes(device="R2")
pt_verify_connectivity(from_device="PC1", to_ip="192.168.2.10")
```

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
| ------ | ------------- | --------- |
| Ping "destination host unreachable" | Static route belum ada / next-hop salah | Cek `pt_read_routes` kedua router |
| Ping timeout | Gateway PC salah | Cek IP config PC1 dan PC2 |
| Route ada tapi ping gagal | Interface link down | Cek `pt_inspect_ports` di R1/R2 |

## Cleanup

`File -> New` sebelum lab 04.

## Challenge

Tambahkan link cadangan antar-router dan beri static route backup dengan administrative distance
254. Jelaskan kapan route backup dipakai.
