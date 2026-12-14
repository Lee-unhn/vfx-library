# 03 隕石雨 Meteor Rain

MIT 授權，程式碼與貼圖都公開。隕石從天上斜斜掉下來，落地炸出火坑，適合大招、法術、範圍攻擊。

- 海報是 AI 生成的示意圖，真正能用的是 `assets/` 貼圖和 `godot/` 範例。
- 預覽影片是用包裡的貼圖實際算出來的，不是另外畫的。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library
- 原出處：https://lee-unhn.github.io/ember-graveyard/（四招裡的其中一招）

## 檔案

- `03-meteor-rain-poster.png` — 宣傳海報（1080×1350）
- `03-meteor-rain-animated.mp4` — 舊版會動的預覽，約 8 秒（AI 生成、非實錄）
- `03-meteor-rain-v2-prompt.mp4` — v2 會動的預覽，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環
- `assets/meteor.png` — 主隕石 flipbook，512×512，4×4 共 16 格
- `assets/impact.png` — 落地爆炸 flipbook，512×512，4×4 共 16 格
- `assets/smoke.png` — 煙塵 flipbook，512×512，4×4 共 16 格
- `assets/glow.png` — 光暈 flipbook，512×512，4×4 共 16 格
- `assets/meteor_a.png` — `meteor.png` 亮度轉 alpha 的衍生檔（v2 streak sheet 用）
- `assets/impact_a.png` — `impact.png` 亮度轉 alpha 的衍生檔（v2 命中擴散環用）
- `assets/rune_circle.png` — v2 法陣外環（01 自繪）
- `assets/circle_inner_v8.png` — v2 法陣內環（01 自繪）
- `godot/` — v2 Godot 4.7 範例，法師詠唱後三顆隕石斜落、各砸中一個假人（舊 2D 範例已由 `godot-v2/` 取代，見下方 v2 說明）

## 怎麼用

### Godot（最快）

1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 先裝 maneki-vfx addon（MIT）：https://github.com/francosae/maneki-vfx ，放進 `godot/addons/maneki_vfx/`
3. 再下載五張 KanaWorks 手繪 flipbook 放進 `godot/textures/`（見下方下載說明，本倉庫不收錄原圖）
4. 按 F5 執行，法師詠唱 0.3 秒後，三顆隕石斜落、各砸中一個假人，第三顆再加晶柱噴發
5. 調 `main.gd` 開頭的數字：`LOOP` 循環（1.8 秒）、`LAUNCHES` 三顆發射時刻（0.30／0.55／0.80 秒）、`HIT_TIMES` 三命中時刻（0.75／1.00／1.25 秒）、`FLIGHT` 飛行時間（0.45 秒）

### Unity
1. 把 `assets/meteor.png` 拖進專案，Texture Type 設 Sprite，Sprite Mode 設 Multiple
2. Sprite Editor 切成 4×4 共 16 格，拖進場景做成 Animation Clip
3. 播放速度建議 16 fps，循環播放；落地時疊加 `impact.png` 和 `smoke.png`

### Unreal
1. 匯入貼圖，在材質裡用 Flipbook 節點，Rows 4、Columns 4
2. 接到粒子系統的 SubUV，播放 16 格循環

### Three.js / Web
1. 用 `THREE.Sprite` + 貼圖 offset 做 4×4 flipbook
2. 每格 1/16 秒切換，`meteor.png` 做主體，落地時換 `impact.png`

## v2 提示詞重做（2026-12-14，v2 已通過）

v2 影片（`03-meteor-rain-v2-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格重做，沿用 01 v9／02 v2 驗證過的方法：詠唱 0.3 秒、三顆隕石各飛 0.45 秒、命中各 0.75／1.00／1.25 秒，
1.8 秒循環不變。等角 2.5D 視角，法師站橘色法陣上雙手聚火，三顆燃燒岩石隕石斜落、各砸中一個假人，每命中都有手繪星芒爆、擴散環、火花和焦痕，第三顆再加岩爆與金色晶柱噴發。
`godot/` 是 v2 範例專案：`vfx/meteor_rain.vfx.json`（36 層，`gen_vfx.py` 生成），
`making.json` 的 version 是 `v2-prompt`。

舊版弱點已修：舊 Godot 範例是 2D（720x720），隕石是單張 `meteor.png` 在隨機 x 掉落，無施法者、無命中目標、無焦痕，`smoke.png` 從未進範例。
v2 是 3D 等角舞台：法師詠唱→三顆隕石斜落、各砸中一個假人；`meteor.png`／`impact.png` 兩張黑底貼圖進了 maneki 規格（streak sheet、命中擴散環），黑底以亮度轉 alpha 另存 `meteor_a.png`／`impact_a.png`（衍生檔，不動原檔）。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v2 詠唱聚能、隕石頭、每命中爆發、m3 岩爆與晶柱噴發用 KanaWorks 手繪 flipbook（`fire_charge_01`、`fire_projectile_03`、`fire_impact_01`、`rock_impact_01`、`rock_column_01`）。
KanaWorks 素材不是開源授權，須署名，不可當素材包再發佈、不可宣稱是自己畫的——所以五張原圖不放在本倉庫，
要跑 `godot/` 範例請自行下載後放進 `godot/textures/`：

- `fire_charge_01.png` ← `assets/fire/fire_charge_01/fire_charge_01.png`
- `fire_projectile_03.png` ← `assets/fire/fire_projectile_03/fire_projectile_03.png`
- `fire_impact_01.png` ← `assets/fire/fire_impact_01/fire_impact_01.png`
- `rock_impact_01.png` ← `assets/rock/rock_impact_01/rock_impact_01.png`
- `rock_column_01.png` ← `assets/rock/rock_column_01/rock_column_01.png`

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 免費，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## 授權

MIT License，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
本倉庫程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。
KanaWorks 手繪素材除外：須署名 `VFX: KanaWorks_AI (@KanaWorks_AI)`，不可當素材包再發佈（見上方 v2 說明）。
