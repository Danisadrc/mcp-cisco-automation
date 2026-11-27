# Lab 05 - ACL: block HTTP

## Goal

Mengizinkan semua trafik antar-LAN, tetapi memblokir HTTP dari LAN user ke server internal.
Melatih extended ACL, arah binding, urutan rule, dan pembacaan counter.

## Topology

```text
PC1,PC2 -- SW1 -- Gi0/0 [R1 2911] Gi0/1 -- SW2 -- SRV1
                     Gi0/0 = 192.168.10.1     Gi0/1 = 192.168.20.1
```

## Addressing

| Device | Interface | IP | Mask | Gateway |
| ------ | --------- | -- | ---- | ------- |
| R1 | Gi0/0 | 192.168.10.1 | 255.255.255.0 | - |
| R1 | Gi0/1 | 192.168.20.1 | 255.255.255.0 | - |
| PC1 | Fa0 | 192.168.10.10 | 255.255.255.0 | 192.168.10.1 |
| PC2 | Fa0 | 192.168.10.11 | 255.255.255.0 | 192.168.10.1 |
| SRV1 | Fa0 | 192.168.20.10 | 255.255.255.0 | 192.168.20.1 |

SRV1 adalah Server-PT dengan service HTTP aktif.

## Prompt

```text
Buat topologi ACL di Packet Tracer:
- R1 Cisco 2911
- SW1 dan SW2 Cisco 2960-24TT
- PC1 dan PC2 di SW1; SRV1 (Server-PT) di SW2
- R1 Gi0/0 ke SW1 Gi0/1, R1 Gi0/1 ke SW2 Gi0/1
- PC1 dan PC2 ke Fa0/1 dan Fa0/2

Alamat:
- LAN user 192.168.10.0/24, R1 Gi0/0 = .1
- LAN server 192.168.20.0/24, R1 Gi0/1 = .1
- PC1 = .10, PC2 = .11, gateway .1
- SRV1 = .10, gateway .1, service HTTP aktif

Extended ACL 100 di R1, diterapkan inbound di Gi0/0:
1. deny tcp 192.168.10.0 0.0.0.255 host 192.168.20.10 eq 80
2. permit ip any any

Deploy, lalu buktikan:
- ping PC1 -> 192.168.20.10 tetap berhasil,
- browser PC1 ke http://192.168.20.10 gagal/timeout,
- pt_read_acl(R1) menunjukkan ACL 100 terpasang inbound di Gi0/0.
Terakhir, hapus ACL dan buktikan HTTP kembali terbuka.
```

## Expected result

- ACL 100 ada dan hanya memiliki dua statement (deny 80 ke SRV1, permit ip any any).
- Binding inbound Gi0/0 ke ACL 100.
- ICMP tetap jalan; HTTP dari PC1 ke SRV1 gagal.
- Setelah ACL dihapus, HTTP kembali berhasil.
- Counter deny bertambah setelah percobaan browser.

## Verification

```text
pt_read_acl(device="R1")
pt_verify_connectivity(from_device="PC1", to_ip="192.168.20.10")
pt_web_browser(device="PC1", url="http://192.168.20.10")
```

Ulangi `pt_web_browser` setelah `pt_remove_acl` untuk membandingkan.

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
| ------ | ------------- | --------- |
| HTTP tetap terbuka | Arah ACL salah / ACL tidak terpasang | Cek binding di `pt_read_acl` |
| Ping ikut gagal | `permit ip any any` hilang (implicit deny) | Pastikan rule permit ada di akhir |
| Browser menampilkan halaman lama | Cache browser PT | Buka ulang URL / reset halaman |
| Server tidak merespons HTTP | Service HTTP mati | Aktifkan lewat `pt_server_http` |

## Cleanup

`pt_remove_acl(router="R1", name_or_number="100", binding_interface="GigabitEthernet0/0")` lalu
reset workspace.

## Challenge

Ubah ACL agar hanya PC1 (host 192.168.10.10) yang boleh membuka HTTP, PC2 tetap diblokir.
Ingat urutan rule: permit host sebelum deny subnet.
