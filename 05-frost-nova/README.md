# 05 冰霜新星 Frost Nova

MIT 授權，程式碼與貼圖都公開。一圈冰環從腳下炸開往外擴散，冰刺跟著竄起，雪霧散開，適合範圍凍結、法師大招、Boss 技能、控場。

- 海報是 AI 生成的示意圖（圖上有標示），預覽影片是用包裡貼圖實際算出來的，真正能用的是 `assets/` 貼圖和 `godot/` 範例，實際效果以貼圖和範例為準。
- 貼圖是一張圖排成 16 格的「翻頁動畫書」：一格一格翻過去，畫面就動起來了。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `05-frost-nova-1-poster.png` — 宣傳海報（1080×1350，AI 生成示意）
- `05-frost-nova-2-what.png` — 這招是什麼
- `05-frost-nova-3-usable.png` — 真的能用
- `05-frost-nova-4-how.png` — 怎麼用
- `05-frost-nova-5-download.png` — MIT 授權說明
- `05-frost-nova-animated.mp4` — 會動的預覽，8 秒，用包裡貼圖算出來的
- `assets/nova.png` — 冰環擴散 flipbook，512×512，4×4 共 16 格
- `assets/shards.png` — 冰刺竄起 flipbook，512×512，4×4 共 16 格
- `assets/frost.png` — 雪霧 flipbook，512×512，4×4 共 16 格
- `assets/glow.png` — 光暈 flipbook，512×512，4×4 共 16 格
- `godot/` — Godot 4.7 範例，打開就能跑，冰霜新星會循環炸開

黑底 = 透明（加法混色）。

## 怎麼用

### Godot（最快）
1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 按 F5 執行，冰霜新星會循環炸開
3. 調 `main.gd` 開頭的數字：`CYCLE_TIME` 一次循環多久、`NOVA_SCALE` 冰環大小、`SHARD_DELAY` 冰環炸開後多久冰刺竄起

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

## 授權

MIT License，免費商用，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
