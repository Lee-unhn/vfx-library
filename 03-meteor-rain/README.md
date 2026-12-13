# 03 隕石雨 Meteor Rain

MIT 授權，程式碼與貼圖都公開。隕石從天上斜斜掉下來，一次掉 10 顆，落地炸出火坑，適合大招、法術、範圍攻擊。

- 海報是 AI 生成的示意圖，真正能用的是 `assets/` 貼圖和 `godot/` 範例。
- 預覽影片是用包裡的貼圖實際算出來的，不是另外畫的。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library
- 原出處：https://lee-unhn.github.io/ember-graveyard/（四招裡的其中一招）

## 檔案

- `03-meteor-rain-poster.png` — 宣傳海報（1080×1350）
- `03-meteor-rain-animated.mp4` — 會動的預覽，約 8 秒
- `assets/meteor.png` — 主隕石 flipbook，512×512，4×4 共 16 格
- `assets/impact.png` — 落地爆炸 flipbook，512×512，4×4 共 16 格
- `assets/smoke.png` — 煙塵 flipbook，512×512，4×4 共 16 格
- `assets/glow.png` — 光暈 flipbook，512×512，4×4 共 16 格
- `godot/` — Godot 4.7 範例，打開就能跑，隕石會一波一波掉下來

## 怎麼用

### Godot（最快）
1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 按 F5 執行，隕石會一波一波從天上掉下來
3. 調 `main.gd` 開頭的數字：`METEOR_COUNT` 一波幾顆、`FALL_SPEED` 掉落速度、`SPAWN_INTERVAL` 每顆間隔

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

## 授權

MIT License，免費商用，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
