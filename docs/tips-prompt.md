# Tips Prompt

Agent hanya sebaik instruksinya. Prompt yang eksplisit menghasilkan topologi yang benar pada
percobaan pertama.

## Sertakan lima hal ini

1. **Device dan model**: `2911`, `2960-24TT`, `PC-PT`, `Server-PT`.
2. **Jumlah dan koneksi**: siapa terhubung ke port mana (kalau penting).
3. **Pengalamatan**: IP, mask, gateway, DHCP range.
4. **Mekanisme**: static route, OSPF, VLAN, ACL — sebutkan nomor/ID-nya.
5. **Bukti keberhasilan**: ping siapa ke siapa, `show ip route`, `show vlan brief`, dan sebagainya.

## Pola yang terbukti

```text
Buat topologi: R1 (2911), SW1 (2960), 2 PC.
R1 Gi0/0 -> SW1 Gi0/1, PC1 -> Fa0/1, PC2 -> Fa0/2.
LAN: 192.168.10.0/24, gateway R1 Gi0/0 = .1, PC1 = .10, PC2 = .11.
Deploy, lalu ping PC1 -> PC2. Kalau gagal, baca pt_health_check dan jelaskan penyebabnya.
```

```text
Tambah OSPF area 0 di R1 dan R2 lewat link 10.0.0.0/30.
R1 LAN 192.168.1.0/24, R2 LAN 192.168.2.0/24.
Sertakan network yang tepat, lalu buktikan dengan pt_read_ospf dan ping end-to-end.
```

## Urutan kerja yang benar

Minta agent mengikuti urutan ini:

```text
1. pt_list_devices / pt_get_device_details  (jangan menebak model atau port)
2. pt_plan_topology -> pt_validate_plan
3. pt_live_deploy
4. pt_health_check + pt_verify_connectivity
5. pt_read_routes / pt_read_ospf / pt_read_vlans / pt_read_acl untuk bukti
```

## Minta bukti, bukan klaim

Agent bisa saja bilang "berhasil" tanpa mengecek. Tambahkan:

```text
Jangan menyimpulkan berhasil sebelum ada output ping yang benar-benar diterima.
Tampilkan hasil pt_verify_connectivity dan pt_read_routes.
```

## Kalau gagal

```text
Ping gagal. Baca pt_read_packet_trace dan pt_health_check, lalu perbaiki konfigurasi.
Jangan deploy ulang dari nol; ubah hanya yang salah.
```

## Hindari

- "Buat jaringan kantor" tanpa model, IP, atau ruang lingkup.
- Meminta VLAN di switch 2950 lama atau fitur yang tidak ada di model PT.
- Menghapus topologi setiap kali ada satu kesalahan kecil.
- Mempercayai screenshot AI; pakai output ping dan tabel routing.
