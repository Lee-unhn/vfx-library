# 06 聖光治癒 Holy Light

MIT 授權，程式碼與貼圖都公開。地上金色法陣亮起，一道暖金色光柱沖天而起，光點和羽毛般的粒子往上飄，光環溫柔擴散，適合補血技能、祝福、復活、聖光魔法。

- 海報是 AI 生成的示意圖（圖上有標示），預覽影片是用包裡貼圖實際算出來的，真正能用的是 `assets/` 貼圖和 `godot/` 範例，實際效果以貼圖和範例為準。
- 貼圖是一張圖排成 16 格的「翻頁動畫書」：一格一格翻過去，畫面就動起來了。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `06-holy-light-1-poster.png` — 宣傳海報（1080×1350，AI 生成示意）
- `06-holy-light-2-what.png` — 這招是什麼
- `06-holy-light-3-usable.png` — 真的能用
- `06-holy-light-4-how.png` — 怎麼用
- `06-holy-light-5-download.png` — MIT 授權說明
- `06-holy-light-animated.mp4` — 會動的預覽，8 秒，用包裡貼圖算出來的
- `assets/pillar.png` — 金色光柱 flipbook，512×512，4×4 共 16 格
- `assets/circle.png` — 地上法陣 flipbook，512×512，4×4 共 16 格
- `assets/sparkles.png` — 光點粒子 flipbook，512×512，4×4 共 16 格
- `assets/ring.png` — 光環擴散 flipbook，512×512，4×4 共 16 格
- `godot/` — Godot 4.7 範例，打開就能跑，聖光治癒會循環亮起

黑底 = 透明（加法混色）。

## 怎麼用

### Godot（最快）
1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 按 F5 執行，聖光治癒會循環亮起
3. 調 `main.gd` 開頭的數字：`CYCLE_TIME` 一次循環多久、`CIRCLE_SCALE` 法陣大小、`PILLAR_DELAY` 法陣亮起後多久光柱沖天

### Unity
1. 把 `assets/circle.png` 拖進專案，Texture Type 設 Sprite，Sprite Mode 設 Multiple
2. Sprite Editor 切成 4×4 共 16 格，拖進場景做成 Animation Clip
3. 播放速度建議 16 fps；法陣亮起時疊加 `pillar.png` 和 `sparkles.png`，底下鋪一層 `ring.png`

### Unreal
1. 匯入貼圖，在材質裡用 Flipbook 節點，Rows 4、Columns 4
2. 接到粒子系統的 SubUV，播放 16 格循環

### Three.js / Web
1. 用 `THREE.Sprite` + 貼圖 offset 做 4×4 flipbook
2. 每格 1/16 秒切換，`circle.png` 做主體，`sparkles.png` 做往上飄的光點

## 授權

MIT License，免費商用，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
