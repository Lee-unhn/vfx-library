# 06 聖光治癒 Holy Light

MIT 授權，程式碼與貼圖都公開。法師雙手聚起金光，一道聖光射向受傷的盟友，金色光柱從天而降罩住他，光環與光點往上飄，盟友挺直站好，適合補血技能、祝福、復活、聖光魔法。

- 海報是 AI 生成的示意圖（圖上有標示），預覽影片是用包裡貼圖實際算出來的，真正能用的是 `assets/` 貼圖和 `godot/` 範例，實際效果以貼圖和範例為準。
- 貼圖是一張圖排成 16 格的「翻頁動畫書」：一格一格翻過去，畫面就動起來了。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `06-holy-light-1-poster.png` — 宣傳海報（1080×1350，AI 生成示意）
- `06-holy-light-2-what.png` — 這招是什麼
- `06-holy-light-3-usable.png` — 真的能用
- `06-holy-light-4-how.png` — 怎麼用
- `06-holy-light-5-download.png` — MIT 授權說明
- `06-holy-light-animated.mp4` — 舊版會動的預覽，8 秒，640×720，2D 疊圖
- `06-holy-light-v2-prompt.mp4` — v2 會動的預覽，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環
- `assets/pillar.png` — 金色光柱 flipbook，512×512，4×4 共 16 格
- `assets/circle.png` — 地上法陣 flipbook，512×512，4×4 共 16 格
- `assets/sparkles.png` — 光點粒子 flipbook，512×512，4×4 共 16 格
- `assets/ring.png` — 光環擴散 flipbook，512×512，4×4 共 16 格
- `assets/rune_circle.png` — v2 法陣外環，512×512
- `assets/circle_inner_v8.png` — v2 法陣內環，512×512
- `assets/glow.png` — v2 遠景金光／手心光暈，512×512
- `godot/` — v2 Godot 4.7 範例，打開就能跑，法師會循環治癒盟友

黑底 = 透明（加法混色）。

## 怎麼用

### Godot（最快）

1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 先裝 maneki-vfx addon（MIT）：https://github.com/francosae/maneki-vfx ，放進 `godot/addons/maneki_vfx/`
3. 再下載四張 KanaWorks 手繪 flipbook 放進 `godot/textures/`（見下方下載說明，本倉庫不收錄原圖）
4. 按 F5 執行，法師會循環治癒盟友
5. 調 `main.gd` 開頭的數字：`LOOP` 循環（v2 是 1.8 秒）、`CAST` 詠唱（0.4 秒）、`RAY` 射線（0.40 秒）、`HEAL` 治癒命中（0.45 秒）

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

## v2 提示詞重做（2026-12-14，v2 已通過）

v2 影片（`06-holy-light-v2-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格重做，沿用 01 v9／02 v2 驗證過的方法：詠唱 0.4 秒、聖光射線 0.40 秒、
治癒命中 0.45 秒，1.8 秒循環不變。等角 2.5D 視角，法師站金色法陣上雙手聚金光，聖光射線直衝受傷的盟友，
金色光柱從天而降罩住他，手繪爆發＋聖光環＋擴散環＋光點上飄，盟友由前傾挺直站好。
`godot/` 是 v2 範例專案：`vfx/holy_light.vfx.json`（17 層），`making.json` 的 version 是 `v2-prompt`。

舊版弱點已修：舊 Godot 範例是 2D、640×720，黑底只有四張 flipbook 疊著播，沒有法師、沒有目標、沒有場景。
v2 四張貼圖全部進了 maneki 規格，聖光本體是 KanaWorks 手繪 light 組＋maneki straight beam。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v2 詠唱聚能、治癒光柱、命中爆發、聖光環用 KanaWorks 手繪 flipbook（`light_charge_01`、`light_column_01`、
`light_impact_01`、`light_aura_01`）。
KanaWorks 素材不是開源授權，須署名，不可當素材包再發佈、不可宣稱是自己畫的——所以四張原圖不放在本倉庫，
要跑 `godot/` 範例請自行下載後放進 `godot/textures/`：

- `light_charge_01.png` ← `assets/light/light_charge_01/light_charge_01.png`
- `light_column_01.png` ← `assets/light/light_column_01/light_column_01.png`
- `light_impact_01.png` ← `assets/light/light_impact_01/light_impact_01.png`
- `light_aura_01.png` ← `assets/light/light_aura_01/light_aura_01.png`

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 免費，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## 授權

MIT License，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
本倉庫程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。
KanaWorks 手繪素材除外：須署名 `VFX: KanaWorks_AI (@KanaWorks_AI)`，不可當素材包再發佈（見上方 v2 說明）。
