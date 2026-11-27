# Lab 04 - OSPF + DHCP

## Goal

Mengganti static route dengan OSPF area 0 dan memberi alamat host secara otomatis lewat DHCP pool
di masing-masing router.

## Topology

```text
PC1,PC2 -- SW1 -- Gi0/0 [R1 2911] Gi0/1 ===== Gi0/1 [R2 2911] Gi0/0 -- SW2 -- PC3,PC4
                                             10.0.0.0/30 (OSPF area 0)
```

## Addressing

| Device | Interface | IP | Mask | Keterangan |
| ------ | --------- | -- | ---- | ---------- |
| R1 | Gi0/0 | 192.168.10.1 | 255.255.255.0 | gateway LAN1 |
| R1 | Gi0/1 | 10.0.0.1 | 255.255.255.252 | link OSPF |
| R2 | Gi0/0 | 192.168.20.1 | 255.255.255.0 | gateway LAN2 |
| R2 | Gi0/1 | 10.0.0.2 | 255.255.255.252 | link OSPF |
| PC1-PC2 | DHCP | 192.168.10.10-99 | /24 | dari R1 |
| PC3-PC4 | DHCP | 192.168.20.10-99 | /24 | dari R2 |

## Prompt

```text
Buat topologi OSPF + DHCP di Packet Tracer:
- R1 dan R2 Cisco 2911
- SW1 dan SW2 Cisco 2960-24TT
- 4 PC: PC1, PC2 di SW1; PC3, PC4 di SW2
- R1 Gi0/0 ke SW1 Gi0/1, R2 Gi0/0 ke SW2 Gi0/1
- R1 Gi0/1 ke R2 Gi0/1
- PC ke Fa0/1 dan Fa0/2 di masing-masing switch

Konfigurasi:
- R1 Gi0/0 192.168.10.1/24, Gi0/1 10.0.0.1/30
- R2 Gi0/0 192.168.20.1/24, Gi0/1 10.0.0.2/30
- OSPF process 1, area 0, aktif di kedua LAN dan link antar-router
- Router-id R1 1.1.1.1, R2 2.2.2.2
- DHCP pool LAN10 di R1: network 192.168.10.0/24, gateway 192.168.10.1,
  mulai .10 sampai .99, exclude .1-.9
- DHCP pool LAN20 di R2: network 192.168.20.0/24, gateway 192.168.20.1,
  mulai .10 sampai .99, exclude .1-.9
- Keempat PC memakai DHCP (bukan statis)

Deploy, lalu buktikan:
1. pt_read_ospf di R1 dan R2: neighbor harus FULL,
2. pt_read_dhcp_leases di R1 dan R2: ada lease,
3. ping PC1 -> PC3 memakai ping nyata.
Tampilkan output aslinya.
```

## Expected result

- Neighbor OSPF FULL di kedua router.
- R1 dan R2 saling punya route `O` ke LAN seberang.
- Setiap PC mendapat IP dari pool yang benar dan gateway .1.
- Ping lintas LAN berhasil.

## Verification

```text
pt_read_ospf(device="R1")
pt_read_ospf(device="R2")
pt_read_dhcp_leases(device="R1")
pt_read_dhcp_leases(device="R2")
pt_verify_connectivity(from_device="PC1", to_ip="<IP PC3>")
```

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
| ------ | ------------- | --------- |
| Neighbor `INIT`/kosong | Network statement tidak cocok / interface down | Cek `pt_read_ospf`, samakan network dan area |
| PC tidak dapat IP | Pool salah network atau service mati | Cek lease di router, minta PC renew DHCP |
| Lease ada tapi ping gagal | Gateway PC salah | Cek IP config hasil DHCP |
| Route `O` tidak muncul | OSPF belum converged | Tunggu, lalu baca ulang `pt_read_routes` |

## Cleanup

`File -> New` sebelum lab 05.

## Challenge

Ubah cost salah satu link agar jalur OSPF lebih mahal, tambahkan router ketiga, lalu buktikan
perubahan next-hop di `pt_read_routes`.
