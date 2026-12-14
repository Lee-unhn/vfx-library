# 01 烈焰火球 · LeeUnHN 特效庫

MIT 授權，程式碼與貼圖都公開。

## 這是什麼

第 01 號技能特效：烈焰火球。
出自 Lee-unhn 的 ember-graveyard（燼語墓園），火球、連鎖閃電、隕石雨、血符文四招，都是用 flipbook + 粒子 + 3D mesh 拆開做的。

試玩網頁版：
https://lee-unhn.github.io/ember-graveyard/

原始專案（MIT）：
https://github.com/Lee-unhn/ember-graveyard

## 真的能用，不只是圖片

### 1. Godot 4.7 直接打開就能跑（最推薦）

```
godot/
  project.godot
  main.tscn
  main.gd
  textures/flame.png
  textures/explosion.png
  textures/smoke.png
  textures/glow.png
```

用 Godot 4.7 開啟 `godot/` 資料夾，執行主場景就會循環播放：火球從左飛到右 0.7 秒，爆炸，再隔 1.8 秒重來。
參數都在 `main.gd` 開頭，飛行速度 19、飛行時間 0.7 秒、循環 1.8 秒，直接改數字就能調。

### 2. 只拿貼圖，放到自己的引擎

`assets/` 裡的貼圖就是真正的特效貼圖（v3 新增魔法陣、火星、核心、光柱、地面反光）：

- `flame.png` — 火焰，512×512
- `explosion.png` — 爆炸，512×512
- `smoke.png` — 煙霧，512×512
- `glow.png` — 光暈，512×512
- `rune_circle.png` — 魔法陣外環 flipbook（符文逐個亮），512×512
- `circle_inner.png` — 魔法陣內環（三角），512×512
- `sparks.png` — 火星 flipbook（星形／ streak ／散點／十字），512×512
- `core.png` — 白熱核心 flipbook，512×512
- `ground_glow.png` — 地面反光，256×256
- `pillar_tex.png` — 光柱漸層，128×256

每張都是 4×4 flipbook，共 16 格，每格 128×128，黑底 = 透明（加法混色）。
Unity：Sprite 設 4×4 切片，用 Flipbook / Particle System 的 Texture Sheet Animation，16 格，照順序播。
Unreal：做 Flipbook，4×4，16 格，材質用加法混色。
Three.js / WebGL：照原始專案的做法，三張重疊的 billboard 加旋轉，再加 glow quad。

## 檔案說明

- `01-fireball-poster-ai.png` — AI 生成的宣傳海報，1080×1350，適合 IG / Threads 封面
- `01-fireball-gameplay-real.png` — 遊戲實機截圖版，1080×1350，遊戲裡實際長這樣
- `01-fireball-animated.mp4` — 會動的版本，約 10 秒，適合 Reels / Threads 影片
- `assets/*.png` — 真正可用的 flipbook 貼圖
- `godot/` — 真正可跑的 Godot 範例專案

注意：宣傳海報是 AI 生成的示意圖，實際遊戲畫面以實機截圖版為準，實際特效以 `assets/` 貼圖和 `godot/` 範例為準。

## 授權

MIT License。原始遊戲程式碼與貼圖依 ember-graveyard 的 MIT 授權。
本包內的 AI 生成圖片與影片可免費使用、商用，請勿宣稱為官方美術素材。

## v9 提示詞重做（2026-12-14，v9 已通過）

v9 影片（`01-fireball-v9-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格重做：詠唱 0.4 秒、飛行 0.7 秒、命中 0.7 秒，
1.8 秒循環不變。等角 2.5D 視角，雙手托火球，魔法陣大而清楚。
`godot/` 是 v9 範例專案：`vfx/fireball_charge.vfx.json`、`fireball_flight.vfx.json`、
`fireball_impact.vfx.json`，`making.json` 的 version 是 `v9-prompt`。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v9 飛行與命中本體仍用 KanaWorks 手繪 flipbook（`fire_projectile_01`、`fire_impact_01`），
詠唱聚能是 maneki 程式 shader。KanaWorks 素材不是開源授權，須署名，
不可當素材包再發佈、不可宣稱是自己畫的——所以三張原圖不放在本倉庫，
要跑 `godot/` 範例請自行下載後放進 `godot/textures/`：

- `sakuga_projectile.png` ← `assets/fire/fire_projectile_01/fire_projectile_01.png`
- `sakuga_impact.png` ← `assets/fire/fire_impact_01/fire_impact_01.png`
- `sakuga_charge.png` ← `assets/fire/fire_charge_01/fire_charge_01.png`（v9 未用到，備用）

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 免費，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## v6 手繪素材署名（2026-12-13 新增，本地版）

v6 影片（`01-fireball-v6-sakuga.mp4`）的火球／聚能／爆炸改用 KanaWorks SAKUGA VFX 手繪 flipbook，
詳見 `V6_BUILD_NOTE.md` 與 `making.json` 的 `source` 欄位。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

素材授權：KanaWorks_AI VFX Asset License 1.0（年收入 < USD 1M 免費，須署名；素材本身不是開源授權，
不可當素材包再發佈、不可宣稱是自己畫的）。程式碼 MIT。
