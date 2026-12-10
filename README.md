# vfx-library · LeeUnHN 特效庫

LeeUnHN 特效庫：每天一個免費可商用的遊戲技能特效。

免費下載，可商用（MIT）。

## 特效列表

- [01 烈焰火球](01-fireball/README.md) — 第 01 號技能特效：烈焰火球，免費商用（MIT），Godot 4.7 範例開箱即用，貼圖是 512×512、4×4 flipbook（16 格）。

試玩網頁版：
https://lee-unhn.github.io/ember-graveyard/

原始專案（MIT）：
https://github.com/Lee-unhn/ember-graveyard

---

# 01 烈焰火球 · LeeUnHN 特效庫

免費下載，可商用（MIT）。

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

`assets/` 裡的四張圖就是真正的特效貼圖：

- `flame.png` — 火焰，512×512
- `explosion.png` — 爆炸，512×512
- `smoke.png` — 煙霧，512×512
- `glow.png` — 光暈，512×512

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
