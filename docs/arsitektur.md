# Arsitektur

Proyek ini tidak menulis ulang Packet Tracer. Ia memakai MCP server open-source
`packet-tracer-mcp` sebagai dependency, lalu menyediakan skenario lab dan dokumentasi.

## Komponen

```text
+-----------------------------+
|  Agent (opencode/Claude/...)|
|  memanggil tool pt_*        |
+--------------+--------------+
               | stdio (JSON-RPC)
               v
+-----------------------------+       :39400 (HTTP transport, optional)
|  packet-tracer-mcp server   |
|  - plan + validate          |
|  - generate JS + IOS CLI    |
+--------------+--------------+
               | bridge :54321 (butuh token)
               v
+-----------------------------+       file mailbox (fallback)
|  MCP Control Center         |<-------------------------+
|  (extension di dalam PT)    |                          |
+--------------+--------------+                          |
               | jalankan JS di Script Engine            |
               v                                         |
+-----------------------------+                          |
|  Cisco Packet Tracer        |                          |
|  canvas + IOS devices       |--------------------------+
+-----------------------------+
```

## Alur satu perintah

1. Agent memanggil tool, misalnya `pt_live_deploy(plan_json)`.
2. Server memvalidasi plan (model device, port, IP, kabel, routing).
3. Server menghasilkan JavaScript untuk PTBuilder API dan/atau baris IOS.
4. Perintah masuk ke antrean bridge.
5. Extension (MCP Control Center) melakukan polling setiap 500 ms, mengambil perintah, dan
   menjalankannya di Script Engine dengan `try/catch`.
6. Hasil dikembalikan ke server, lalu ke agent sebagai hasil tool.

## Dua channel

| Channel | Kapan aktif | Letak |
| ------- | ----------- | ----- |
| HTTP bridge | Jendela MCP Control Center terbuka | `127.0.0.1:54321` |
| File mailbox | Jendela ditutup/minimize tapi PT masih hidup | `%LOCALAPPDATA%\packet-tracer-mcp\bridge\` |

Server memilih satu channel per perintah supaya tidak terjadi eksekusi ganda.

## Port

| Port | Fungsi |
| ---- | ------ |
| 39400 | MCP server (streamable HTTP; tidak dipakai client stdio) |
| 54321 | HTTP bridge ke extension |

Keduanya hanya listen di loopback. opencode, Claude Code, dan Codex memakai stdio, sehingga
hanya port `54321` yang terbuka; `39400` relevan kalau server dipakai lewat HTTP.

## Token

- Dibuat server pada run pertama.
- Disimpan di `%LOCALAPPDATA%\packet-tracer-mcp\bridge_token`.
- Dibaca extension lewat Script Engine dan dikirim pada setiap request bridge.
- Request tanpa token ditolak (`401`).

Konsekuensinya: jangan bagikan file token dan jangan commit ke Git.

## Kenapa ada `[ui]` di Windows

Extra `ui` memasang dependensi Windows UI Automation. Fungsinya membuka tab/device window Packet
Tracer dan mengambil screenshot lewat MCP. Tanpa extra ini, tool tetap jalan tetapi fitur UI tidak
tersedia.

## Batasan yang perlu diketahui

- Packet Tracer bukan emulator IOS penuh; sebagian perintah/config tidak didukung.
- STP membutuhkan waktu sebelum port forwarding; ping pertama setelah deploy bisa gagal.
- Topologi besar lebih lambat karena setiap perintah tetap dieksekusi oleh Script Engine PT.
- Versi extension harus cocok dengan versi server (V5+ untuk autentikasi token).
