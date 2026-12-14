# 02 連鎖閃電 Chain Lightning

MIT 授權，程式碼與貼圖都公開。閃電從第一個目標跳到第二、第三個目標，適合技能、法術、連鎖攻擊。

- 海報是 AI 生成的示意圖，真正能用的是 `assets/` 貼圖和 `godot/` 範例。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `02-chain-lightning-poster.png` — 宣傳海報（1080×1350）
- `02-chain-lightning-animated.mp4` — 舊版會動的預覽，約 10 秒（AI 生成、非實錄）
- `02-chain-lightning-v2-prompt.mp4` — v2 會動的預覽，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環
- `assets/lightning.png` — 主閃電 flipbook，512×512，4×4 共 16 格
- `assets/spark.png` — 電火花 flipbook，512×512，4×4 共 16 格
- `assets/glow.png` — 光暈 flipbook，512×512，4×4 共 16 格
- `assets/impact.png` — 命中擴散圈 flipbook，512×512，4×4 共 16 格
- `assets/rune_circle_violet.png` — v2 法陣外環（紫色版），512×512
- `assets/circle_inner_violet.png` — v2 法陣內環（紫色版），512×512
- `godot/` — v2 Godot 4.7 範例，閃電會循環連鎖跳躍三個目標

## 怎麼用

### Godot（最快）

1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 先裝 maneki-vfx addon（MIT）：https://github.com/francosae/maneki-vfx ，放進 `godot/addons/maneki_vfx/`
3. 再下載三張 KanaWorks 手繪 flipbook 放進 `godot/textures/`（見下方下載說明，本倉庫不收錄原圖）
4. 按 F5 執行，閃電會在三個目標之間循環連鎖
5. 調 `main.gd` 開頭的數字：`CHAIN_TIME` 連鎖間隔（v2 是 0.5 秒）、`JUMP_COUNT` 跳躍次數（3 次）、`LOOP` 循環（1.8 秒）

### Unity

1. 把 `assets/lightning.png` 拖進專案，Texture Type 設 Sprite，Sprite Mode 設 Multiple
2. Sprite Editor 切成 4×4 共 16 格，拖進場景做成 Animation Clip
3. 播放速度建議 16 fps，循環播放；命中時疊加 `impact.png`

### Unreal

1. 匯入貼圖，在材質裡用 Flipbook 節點，Rows 4、Columns 4
2. 接到粒子系統的 SubUV，播放 16 格循環

### Three.js / Web

1. 用 `THREE.Sprite` + 貼圖 offset 做 4×4 flipbook
2. 每格 1/16 秒切換，`lightning.png` 做主體，`spark.png` 做粒子

## v2 提示詞重做（2026-12-14，v2 已通過）

v2 影片（`02-chain-lightning-v2-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格重做，沿用 01 v9 驗證過的方法：詠唱 0.3 秒、三跳各 0.5 秒、命中各 0.33／0.83／1.33 秒，
1.8 秒循環不變。等角 2.5D 視角，法師站紫色法陣上雙手聚電，電弧分叉三條連跳三個假人，每跳都有命中亮爆，第三跳再加一道落雷。
`godot/` 是 v2 範例專案：`vfx/chain_lightning.vfx.json`（49 層，底稿 `energy/chain_lightning_3d`），
`making.json` 的 version 是 `v2-prompt`。

舊版弱點已修：舊 Godot 範例只載入 `glow.png` 當三個目標光點，`lightning.png`／`spark.png`／`impact.png`
從未進範例，閃電是 Line2D 單線畫 10 段折線。v2 三張貼圖全部進了 maneki 規格，閃電本體是 maneki jagged beam（分叉 3 條）。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v2 詠唱聚能、每命中爆發、第三跳落雷用 KanaWorks 手繪 flipbook（`thunder_charge_01`、`thunder_impact_01`、`thunder_strike_01`）。
KanaWorks 素材不是開源授權，須署名，不可當素材包再發佈、不可宣稱是自己畫的——所以三張原圖不放在本倉庫，
要跑 `godot/` 範例請自行下載後放進 `godot/textures/`：

- `thunder_charge_01.png` ← `assets/thunder/thunder_charge_01/thunder_charge_01.png`
- `thunder_impact_01.png` ← `assets/thunder/thunder_impact_01/thunder_impact_01.png`
- `thunder_strike_01.png` ← `assets/thunder/thunder_strike_01/thunder_strike_01.png`

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 免費，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## 授權

MIT License，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
本倉庫程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。
KanaWorks 手繪素材除外：須署名 `VFX: KanaWorks_AI (@KanaWorks_AI)`，不可當素材包再發佈（見上方 v2 說明）。
