# Panduan Instalasi (Windows)

Panduan ini memasang **Packet Tracer MCP** sampai bridge-nya tersambung ke Packet Tracer.
Diuji pada Windows 11 + Cisco Packet Tracer 9.0.1.

## Prasyarat

- Cisco Packet Tracer 8.2 atau lebih baru.
- Python 3.11+ (dipakai otomatis oleh `uv`; tidak perlu mengubah Python sistem).
- `uv` / `uvx` dari <https://docs.astral.sh/uv/>.
- Salah satu MCP client: opencode, Claude Code, Codex, atau client lain yang mendukung stdio.

Cek versi:

```powershell
uv --version
```

Kalau belum ada:

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

Setelah instalasi, buka PowerShell baru. Kalau `uvx` tetap tidak dikenali, gunakan path lengkap
`C:\Users\<USER>\.local\bin\uvx.exe`.

## 1. Daftarkan MCP server

### opencode

Edit `%USERPROFILE%\.config\opencode\opencode.json`, gabungkan blok berikut (jangan menimpa key
lain). Ganti `YOUR_USER` dengan nama user Windows.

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

`[ui]` hanya tersedia di Windows dan diperlukan untuk membuka/menangkap jendela device Packet
Tracer. Di macOS/Linux, command-nya cukup `["uvx", "packet-tracer-mcp", "--stdio"]`.

### Claude Code

```powershell
claude mcp add --scope user --transport stdio packet-tracer "--" uvx --from "packet-tracer-mcp[ui]" packet-tracer-mcp --stdio
```

### Codex

```powershell
codex mcp add packet-tracer -- uvx --from "packet-tracer-mcp[ui]" packet-tracer-mcp --stdio
```

## 2. Pasang skill agent

Skill membuat agent tahu model device, nama port, dan API Script Engine yang benar.

```powershell
uvx --from "packet-tracer-mcp[ui]" packet-tracer-mcp install-skill
```

Lokasi default: `C:\Users\<USER>\.claude\skills\packet-tracer`. opencode dan Claude Code membaca
folder ini otomatis.

## 3. Pasang extension MCP Control Center

Extension ini yang menjadi jembatan ke Script Engine Packet Tracer.
Bukan PTBuilder, bukan extension lain.

Cek apakah sudah terpasang:

```powershell
Get-ChildItem "C:\Program Files\Cisco Packet Tracer*\extensions" -Directory |
  Where-Object Name -match 'MCP'
```

Kalau belum ada, unduh `MCP-Control-Center.pts` dari
[Releases](https://github.com/Mats2208/MCP-Packet-Tracer/releases/latest) lalu jalankan PowerShell
sebagai Administrator:

```powershell
$pt = (Get-ChildItem "C:\Program Files" -Directory -Filter "Cisco Packet Tracer*" | Select-Object -Last 1).FullName
$tmp = "$env:TEMP\MCPControlCenter.pts"
Invoke-WebRequest -OutFile $tmp https://github.com/Mats2208/MCP-Packet-Tracer/releases/latest/download/MCP-Control-Center.pts
New-Item -ItemType Directory -Force "$pt\extensions\MCPControlCenter" | Out-Null
Copy-Item $tmp "$pt\extensions\MCPControlCenter\MCPControlCenter.pts" -Force
```

Alternatif manual: di Packet Tracer buka **Extensions -> Scripting -> Configure PT Script
Modules -> Add...** lalu pilih file `.pts` dari folder Downloads.

## 4. Aktifkan di Packet Tracer

1. Tutup Packet Tracer sepenuhnya, lalu buka lagi (PT hanya memindai module saat start).
2. Saat muncul dialog *"detected a new script module"* dengan nama **MCP-Control-Center**,
   klik **Yes**.
3. Jendela **MCP Control Center** akan terbuka. Di sesi berikutnya buka lewat
   **Extensions -> MCP BUILDER**.

Jendela ini yang melakukan polling ke bridge setiap 500 ms. Biarkan tetap terbuka (atau
minimize) selama bekerja.

## 5. Restart agent

MCP dimuat saat sesi agent dimulai. Keluar dari opencode/Claude Code/Codex, lalu buka lagi.

## 6. Verifikasi

Dari folder repo ini:

```powershell
.\scripts\check-bridge.ps1
```

Output yang sehat: `uvx` ditemukan, extension terpasang, token ada, Packet Tracer berjalan, dan
port bridge `54321` mendengarkan. Port `39400` hanya muncul kalau server memakai transport HTTP;
pada opencode/Claude Code/Codex (stdio) port itu memang tertutup.

Lalu minta agent:

```text
Panggil pt_bridge_status dan laporkan hasilnya.
```

Harus muncul status bridge aktif dan terhubung. Setelah itu coba lab pertama:

```text
Buat topologi 1 switch 2960 + 2 PC (192.168.10.10/24 dan 192.168.10.11/24),
deploy, lalu ping dari PC1 ke PC2.
```

## Troubleshooting

| Gejala | Penyebab umum | Perbaikan |
| ------ | ------------- | --------- |
| Panel MCP Control Center: `HTTP bridge :54321 - offline` | MCP server belum jalan / agent belum di-restart | Restart sesi agent, cek `netstat -ano | findstr :54321`, jalankan `check-bridge.ps1` |
| `Token Loaded` tapi bridge tetap offline | Server belum pernah start setelah token dibuat | Start sesi agent (server ikut start), tutup lalu buka lagi MCP BUILDER |
| Tool `pt_*` tidak muncul di agent | Config belum terbaca / JSON tidak valid | Validasi `opencode.json`, restart total sesi |
| `uvx` not found | Shell lama setelah instalasi uv | Pakai path lengkap `%USERPROFILE%\.local\bin\uvx.exe` |
| Port 54321 atau 39400 sudah dipakai | Proses server lama masih hidup | Tutup proses `python`/`uvx` lama, restart agent |
| Tidak ada menu `Extensions -> MCP BUILDER` | Extension belum terdaftar | Ulangi langkah 3, restart PT |
| Deploy sukses tapi ping gagal di awal | STP butuh ~30 detik; PDU pertama bisa menunggu ARP | Fast-forward, tunggu, lalu ulangi ping |
| Perintah pertama lambat | `uvx` menyiapkan environment Python | Normal pada start pertama; berikutnya lebih cepat |

## Keamanan

- Bridge hanya mendengarkan di `127.0.0.1` (loopback), bukan jaringan.
- Setiap mesin punya token sendiri; extension membacanya lewat Script Engine.
- Jangan pernah commit token (`%LOCALAPPDATA%\packet-tracer-mcp\bridge_token`) atau file mailbox
  ke repository.
