# 05 冰霜新星 Frost Nova

MIT 授權，程式碼與貼圖都公開。一圈冰環從腳下炸開往外擴散，冰刺跟著竄起，雪霧散開，三個目標同時凍結，適合範圍凍結、法師大招、Boss 技能、控場。

- 海報是 AI 生成的示意圖（圖上有標示），真正能用的是 `assets/` 貼圖和 `godot/` 範例。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `05-frost-nova-v2-prompt.mp4` — v2 會動的預覽，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環
- `assets/nova.png` — 冰環擴散 flipbook，512×512，4×4 共 16 格
- `assets/shards.png` — 冰刺竄起 flipbook，512×512，4×4 共 16 格
- `assets/frost.png` — 雪霧 flipbook，512×512，4×4 共 16 格
- `assets/glow.png` — 光暈 flipbook，512×512，4×4 共 16 格
- `assets/rune_circle_ice.png` — v2 法陣外環（冰藍色版），512×512
- `assets/circle_inner_ice.png` — v2 法陣內環（冰藍色版），512×512
- `godot/` — v2 Godot 4.7 範例，新星會循環引爆、三假人同時凍結（舊版 2D 範例不在此包內）

黑底 = 透明（加法混色）。

## 怎麼用

### Godot（最快）

1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 先裝 maneki-vfx addon（MIT）：https://github.com/francosae/maneki-vfx ，放進 `godot/addons/maneki_vfx/`
3. 再下載四張 KanaWorks 手繪 flipbook 放進 `godot/textures/`（見下方下載說明，本倉庫不收錄原圖）
4. 按 F5 執行，冰霜新星會循環引爆、三假人同時凍結
5. 調 `main.gd` 開頭的數字：`LOOP` 循環（1.8 秒）、`NOVA` 引爆時刻（0.30 秒）、`FREEZE` 凍結時刻（0.33 秒）

### Unity

1. 把 `assets/nova.png` 拖進專案，Texture Type 設 Sprite，Sprite Mode 設 Multiple
2. Sprite Editor 切成 4×4 共 16 格，拖進場景做成 Animation Clip
3. 播放速度建議 16 fps；冰環擴散時疊加 `shards.png` 和 `frost.png`，底下鋪一層 `glow.png`

### Unreal

1. 匯入貼圖，在材質裡用 Flipbook 節點，Rows 4、Columns 4
2. 接到粒子系統的 SubUV，播放 16 格循環

### Three.js / Web

1. 用 `THREE.Sprite` + 貼圖 offset 做 4×4 flipbook
2. 每格 1/16 秒切換，`nova.png` 做主體，`frost.png` 做散開的雪霧

## v2 提示詞重做（2026-12-14，v2 已通過）

v2 影片（`05-frost-nova-v2-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格重做，沿用 01 v9 驗證過的方法：詠唱 0.3 秒、新星 0.30 秒引爆、
三假人 0.33 秒同時凍結，1.8 秒循環不變。等角 2.5D 視角，法師站中央冰藍法陣上雙手聚冰，
新星以法師為中心炸開，手繪冰刺環＋地面冰環擴散，三假人同時手繪冰爆、冰刺竄起、傾倒凍住直到循環重置。
`godot/` 是 v2 範例專案：`vfx/frost_nova.vfx.json`（33 層，自寫），
`making.json` 的 version 是 `v2-prompt`。

舊版弱點已修：舊 Godot 範例是 2D 四張 Sprite2D 疊加（nova／shards／frost／glow），黑底 RGB 貼圖靠加法混色，
沒有法師、沒有目標、沒有凍結感。v2 三張舊貼圖全部進了 maneki 規格（地面冰環、命中冰刺、雪霧），
轉成 RGBA（亮度當 alpha），新星本體是 KanaWorks ice_impact_02 手繪冰刺環。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v2 詠唱聚能、新星本體、每假人凍結、凍結光環用 KanaWorks 手繪 flipbook（`ice_charge_01`、`ice_impact_01`、`ice_impact_02`、`ice_aura_01`）。
KanaWorks 素材不是開源授權，須署名，不可當素材包再發佈、不可宣稱是自己畫的——所以四張原圖不放在本倉庫，
要跑 `godot/` 範例請自行下載後放進 `godot/textures/`：

- `ice_charge_01.png` ← `assets/ice/ice_charge_01/ice_charge_01.png`
- `ice_impact_01.png` ← `assets/ice/ice_impact_01/ice_impact_01.png`
- `ice_impact_02.png` ← `assets/ice/ice_impact_02/ice_impact_02.png`
- `ice_aura_01.png` ← `assets/ice/ice_aura_01/ice_aura_01.png`

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 可用，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## 授權

MIT License，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
本倉庫程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。
KanaWorks 手繪素材除外：須署名 `VFX: KanaWorks_AI (@KanaWorks_AI)`，不可當素材包再發佈（見上方 v2 說明）。
