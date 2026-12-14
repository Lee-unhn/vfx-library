# 04 血符文 Blood Rune

MIT 授權，程式碼與貼圖都公開。地上畫出一個血紅法陣，符文一個一個亮起來，最後整個爆開，適合召喚陣、傳送門、Boss 登場、大招。

- 海報是 AI 生成的示意圖，真正能用的是 `assets/` 貼圖和 `godot-v2/` 範例。
- 貼圖是一張圖排成 16 格的「翻頁動畫書」：一格一格翻過去，畫面就動起來了。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `04-blood-rune-1-poster.png` — 宣傳海報（1080×1350）
- `04-blood-rune-2-what.png` — 這招是什麼
- `04-blood-rune-3-usable.png` — 真的能用
- `04-blood-rune-4-how.png` — 怎麼用
- `04-blood-rune-5-download.png` — MIT 授權說明
- `04-blood-rune-animated.mp4` — 舊版會動的預覽，約 10 秒（AI 生成、非實錄）
- `04-blood-rune-v2-prompt.mp4` — v2 會動的預覽，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環
- `assets/rune.png` — 主法陣 flipbook，512×512，4×4 共 16 格
- `assets/energy.png` — 紅色能量 flipbook，512×512，4×4 共 16 格
- `assets/burst.png` — 爆發圈 flipbook，512×512，4×4 共 16 格
- `assets/glow.png` — 光暈 flipbook，512×512，4×4 共 16 格
- `godot-v2/` — v2 Godot 4.7 範例，法師詠唱、法陣逐格亮起、整圈爆開（`godot/` 是舊版 2D 範例）

## 怎麼用

### Godot（最快）
1. 用 Godot 4.7 開啟 `godot-v2/project.godot`
2. 先裝 maneki-vfx addon（MIT）：https://github.com/francosae/maneki-vfx ，放進 `godot-v2/addons/maneki_vfx/`
3. 再下載三張 KanaWorks 手繪 flipbook 放進 `godot-v2/textures/`（見下方下載說明，本倉庫不收錄原圖）
4. 按 F5 執行，法陣會循環亮起、爆開
5. 調 `main.gd` 開頭的數字：`LOOP` 一次循環多久（v2 是 1.8 秒）、`CAST` 詠唱多久（0.6 秒）、`BURST` 爆發時刻（0.60 秒）

### Unity
1. 把 `assets/rune.png` 拖進專案，Texture Type 設 Sprite，Sprite Mode 設 Multiple
2. Sprite Editor 切成 4×4 共 16 格，拖進場景做成 Animation Clip
3. 播放速度建議 16 fps，循環播放；法陣亮完時疊加 `burst.png`，底下鋪一層 `glow.png`

### Unreal
1. 匯入貼圖，在材質裡用 Flipbook 節點，Rows 4、Columns 4
2. 接到粒子系統的 SubUV，播放 16 格循環

### Three.js / Web
1. 用 `THREE.Sprite` + 貼圖 offset 做 4×4 flipbook
2. 每格 1/16 秒切換，`rune.png` 做主體，`energy.png` 做往上飄的能量

## v2 提示詞重做（2026-12-14，v2 已通過）

v2 影片（`04-blood-rune-v2-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格重做，沿用 01 v9 驗證過的方法：詠唱 0.6 秒、爆發 0.60 秒、
1.8 秒循環。等角 2.5D 視角，法師站血法陣邊雙手聚血光，法陣 16 格 0.6 秒內一格一格亮起，
整圈爆開成手繪血爆＋血環＋血柱＋火花，地面留血印。
`godot-v2/` 是 v2 範例專案：`vfx/blood_rune.vfx.json`（18 層），
`making.json` 的 version 是 `v2-prompt`。

舊版弱點已修：舊片是 640×720 直式平面動畫，只有一個俯視法陣在黑底上亮暗，中央一個大白圓盤，
沒有場景、沒有法師、沒有爆發層次。v2 是 960×540 等角 2.5D 實景：法師站血法陣邊雙手詠唱，
法陣 16 格逐格亮起，0.6 秒整圈爆開，手繪血爆＋血環＋血柱＋火花，地面留血印。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v2 詠唱聚能、爆發本體、地面血圈用 KanaWorks 手繪 flipbook（`dark_charge_01`、`dark_impact_02`、`dark_impact_03`）。
KanaWorks 素材不是開源授權，須署名，不可當素材包再發佈、不可宣稱是自己畫的——所以三張原圖不放在本倉庫，
要跑 `godot-v2/` 範例請自行下載後放進 `godot-v2/textures/`：

- `dark_charge_01.png` ← `assets/dark/dark_charge_01/dark_charge_01.png`
- `dark_impact_02.png` ← `assets/dark/dark_impact_02/dark_impact_02.png`
- `dark_impact_03.png` ← `assets/dark/dark_impact_03/dark_impact_03.png`

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 免費，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## 授權

MIT License，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
本倉庫程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。
KanaWorks 手繪素材除外：須署名 `VFX: KanaWorks_AI (@KanaWorks_AI)`，不可當素材包再發佈（見上方 v2 說明）。
