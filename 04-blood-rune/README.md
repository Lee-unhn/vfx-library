# 04 血符文 Blood Rune

MIT 授權，程式碼與貼圖都公開。地上畫出一個血紅法陣，符文一個一個亮起來，最後整個爆開，適合召喚陣、傳送門、Boss 登場、大招。

- 海報是 AI 生成的示意圖，預覽影片是海報動起來的版本，真正能用的是 `assets/` 貼圖和 `godot/` 範例。
- 貼圖是一張圖排成 16 格的「翻頁動畫書」：一格一格翻過去，畫面就動起來了。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `04-blood-rune-1-poster.png` — 宣傳海報（1080×1350）
- `04-blood-rune-2-what.png` — 這招是什麼
- `04-blood-rune-3-usable.png` — 真的能用
- `04-blood-rune-4-how.png` — 怎麼用
- `04-blood-rune-5-download.png` — MIT 授權說明
- `04-blood-rune-animated.mp4` — 會動的預覽，約 10 秒
- `assets/rune.png` — 主法陣 flipbook，512×512，4×4 共 16 格
- `assets/energy.png` — 紅色能量 flipbook，512×512，4×4 共 16 格
- `assets/burst.png` — 爆發圈 flipbook，512×512，4×4 共 16 格
- `assets/glow.png` — 光暈 flipbook，512×512，4×4 共 16 格
- `godot/` — Godot 4.7 範例，打開就能跑，法陣會循環亮起、爆開

## 怎麼用

### Godot（最快）
1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 按 F5 執行，法陣會循環亮起、爆開
3. 調 `main.gd` 開頭的數字：`CYCLE_TIME` 一次循環多久、`RUNE_SCALE` 法陣大小、`BURST_DELAY` 亮完後多久爆開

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

## 授權

MIT License，免費商用，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
