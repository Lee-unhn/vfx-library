# 02 連鎖閃電 Chain Lightning

MIT 授權，程式碼與貼圖都公開。閃電從第一個目標跳到第二、第三個目標，適合技能、法術、連鎖攻擊。

- 海報是 AI 生成的示意圖，真正能用的是 `assets/` 貼圖和 `godot/` 範例。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `02-chain-lightning-poster.png` — 宣傳海報（1080×1350）
- `02-chain-lightning-animated.mp4` — 會動的預覽，約 10 秒
- `assets/lightning.png` — 主閃電 flipbook，512×512，4×4 共 16 格
- `assets/spark.png` — 電火花 flipbook，512×512，4×4 共 16 格
- `assets/glow.png` — 光暈 flipbook，512×512，4×4 共 16 格
- `assets/impact.png` — 命中擴散圈 flipbook，512×512，4×4 共 16 格
- `godot/` — Godot 4.7 範例，打開就能跑，閃電會循環連鎖跳躍

## 怎麼用

### Godot（最快）
1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 按 F5 執行，閃電會在三個目標之間循環連鎖
3. 調 `main.gd` 開頭的數字：`CHAIN_TIME` 連鎖間隔、`JUMP_COUNT` 跳躍次數、`BOLT_SCALE` 閃電大小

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

## 授權

MIT License，免費商用，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
