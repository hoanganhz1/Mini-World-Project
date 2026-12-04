# Tài liệu cấu trúc Codebase `decompiled_pkg1`

Thư mục này là mã nguồn và tài nguyên được giải nén & decompile từ gói `script_res1.pkg` (Mini World / MiniGame client PC).

## 1. Tổng quan & Thống kê

- **Tổng số file:** `8,172` file
- **Phân bổ theo định dạng:**
  - `.lua` (`6,092`): Mã nguồn Lua 5.1 (gồm `6,089` file bytecode được decompile bằng `unluac` với bảng opcode tùy chỉnh + `3` file Lua thuần nếu có).
  - `.csv` (`1,105`): Bảng dữ liệu cấu hình game và bảng dịch đa ngôn ngữ.
  - `.xml` (`514`): Định nghĩa giao diện (UI layout, font, cursor, loading) và cấu hình.
  - `.json` (`421`): Dữ liệu cấu hình dạng JSON.
  - `.data` (`17`), `.bil` (`15`), `.toc` (`3`), `.cfg` (`3`), `.cfgd` (`1`), `.csvd` (`1`): Dữ liệu nhị phân, cấu hình font/ngôn ngữ và danh mục tài nguyên.

---

## 2. Cấu trúc thư mục

Codebase được chia thành 2 nhánh gốc chính: `commonresource/` (tài nguyên & engine dùng chung) và `script/` (logic client, UI, quản lý và bản địa hóa).

```text
decompiled_pkg1/
├── commonresource/
│   └── script/
│       ├── csvdef/          # 127 file .csv định nghĩa dữ liệu game dùng chung
│       ├── json/            # 421 file .json cấu hình dùng chung
│       ├── luascript/       # 588 file .lua (logic gameplay, AI, cutscene, UGC, services...)
│       ├── ministudio/      # 7 file .lua cho công cụ MiniStudio
│       ├── miniui/          # 1,668 file .lua framework UI (cocos, engine, fui, helper, manager, module)
│       ├── sandboxengine/   # 296 file .lua + 3 .toc (engine sandbox, actor, AI, gameplay, plugin)
│       ├── server_lua/      # 1 file .lua phía server
│       ├── startplayer/     # 15 file .bil cấu hình nhân vật khởi đầu
│       └── ui/              # 518 .lua + 187 .xml (giao diện & phím tắt)
└── script/
    ├── conf/                # Cấu hình ứng dụng (.cfgd, .csv, .csvd) và conf/10, conf/11 (.xml, .data)
    ├── csvdef/              # 43 .csv + 52 .csv trong utf8/ (bảng dữ liệu client)
    ├── language/            # Bảng dịch đa ngôn ngữ (16 ngôn ngữ: ara, en, esn, fra, ger, ind, ita, jpn, kor, msa, ptb, rus, tha, tur, tw, vie)
    ├── luascript/           # Entry point (init.lua), clientex, conf, ogcapi, res, ui
    ├── mgrs/                # Các module Manager (cmdmgr, configloader, csvloader, dynamicconfigmgr, strongpopmgr, timereqmgr)
    ├── miniui/              # 1,761 file .lua mở rộng UI phía client (helper, manager, module)
    ├── sdk/                 # 1 file .lua tích hợp SDK
    ├── tool/                # Tiện ích (3 .lua + 2 .lua trong time/)
    └── ui/
        └── mobile/          # 1,113 .lua + 308 .xml + 1 .data (giao diện mobile/PC chính: lobby, shop, sự kiện...)
```

---

## 3. Chi tiết các phân hệ chính

### `commonresource/script/`
- **`luascript/`**: Chứa các script gameplay và hệ thống cốt lõi như `api_init.lua`, `achievement.lua`, `aiconfig.lua`, `blocks.lua`, `buffdef.lua`, `common.lua`, `debugger.lua`, cùng các thư mục con `ai/`, `cutscenes/`, `services/`, `ugc/`, `ui/`.
- **`miniui/`**: Framework UI nội bộ gồm:
  - `cocos/`, `engine/`, `fui/`: Lớp trừu tượng render/UI engine.
  - `helper/`, `manager/`, `module/`: Các thành phần điều khiển, quản lý cửa sổ và widget.
  - `frameleveldef.lua`, `luarequiremgr.lua`: Định nghĩa tầng giao diện và trình nạp module.
- **`sandboxengine/`**: Hệ thống Sandbox Engine gồm `common/`, `commonbase/`, `gameactor/`, `gameai/`, `gamelogic/`, `gamemodulecfg/`, `gameplay/`, `gameruntime/`, `init/`, `module/`, `plugin/`, `scriptnode/`, `toc/`.

### `script/`
- **File gốc trong `script/`**: `fonts.cfg`, `language.cfg`, `multi_local.cfg`, `gameenum.lua`, `hotfix_temp.lua`, `httpretcache.lua`.
- **`luascript/`**:
  - `init.lua`: Trình khởi tạo chính, xử lý `LuaInterface`, nạp package và cơ chế hotfix/cache (`loadpackage`, `loadwwwcache`).
  - `clientex/`, `ogcapi/`, `res/`, `ui/`, `conf/`: Các module mở rộng client, API ngoài, tài nguyên và cấu hình.
- **`mgrs/`**: Các bộ quản lý vòng đời dữ liệu và lệnh (`cmdmgr/`, `csvloader/`, `configloader/`, `dynamicconfigmgr/`, `strongpopmgr/`, `timereqmgr/`).
- **`language/`**: Chứa 16 thư mục ngôn ngữ (mỗi thư mục khoảng 53–56 file `.csv`), bao gồm tiếng Việt (`vie/`), tiếng Anh (`en/`), tiếng Trung phồn thể (`tw/`), Nhật (`jpn/`), Hàn (`kor/`), Thái (`tha/`), v.v.
- **`ui/mobile/`**: Tập trung phần lớn giao diện tương tác người dùng (sảnh chờ `lobby.lua`, cửa hàng, hồ sơ, thông báo, v.v.) gồm cả logic `.lua` và layout `.xml`.

---

## 4. Luồng khởi tạo tiêu biểu

1. `commonresource/script/luascript/api_init.lua` nạp các thành phần UI nền (`uicommon.lua`, `http.lua`), tải các file XML cơ bản (`cursor.xml`, `Fonts.xml`, `loading.xml`) qua `GameUI:LoadXmlForLua(...)`.
2. Sau đó gọi `require("luascript/init.lua")` (`script/luascript/init.lua`) để thiết lập môi trường `LuaInterface`, nạp package (`luascript.PkgParam`) và khởi chạy các module client.

---

## 5. Ghi chú kỹ thuật giải mã

- **Định dạng nén `.pkg`:** Sử dụng nén khối LZ4 cho bảng chỉ mục (index) và từng file dữ liệu (`flag == 1`).
- **Bytecode Lua 5.1:** Sử dụng bảng opcode đã được hoán đổi vị trí trong khoảng `10..20` (`NEWTABLE` và `SELF` bị dời từ `10, 11` xuống `19, 20`; các opcode `ADD..LEN` dời lên `10..18`). Tất cả `6,089` file bytecode đều đã được `unluac` decompile thành công với bảng ánh xạ opcode tương ứng.
