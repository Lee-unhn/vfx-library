# 14 治療之雨 Healing Rain

MIT 授權，程式碼與貼圖都公開。法師雙手聚起金光，金光雨落在受傷盟友身上，治癒光柱升起、手繪爆發＋回復光圈包住盟友，金色光點往上飄，盟友挺直、全身轉暖金色，適合治療、回復、祝福技能。

- 預覽影片是用包裡貼圖實際算出來的，真正能用的是 `assets/` 貼圖和 `godot/` 範例，實際效果以貼圖和範例為準。
- 貼圖是一張圖排成 16 格的「翻頁動畫書」：一格一格翻過去，畫面就動起來了。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `14-healing-rain-v1-prompt.mp4` — v1 會動的預覽，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環
- `assets/healing-rain_rain.png` — 自繪金光雨 flipbook，512×512，4×4 共 16 格
- `assets/healing_mark.png` — 自繪地面治癒印記，512×512，單張
- `godot/` — v1 Godot 4.7 範例，打開就能跑，法師會循環對盟友放治療之雨

黑底 = 透明（加法混色）。

## 怎麼用

### Godot（最快）

1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 先裝 maneki-vfx addon（MIT）：https://github.com/francosae/maneki-vfx ，放進 `godot/addons/maneki_vfx/`
3. 再下載5張 KanaWorks 手繪 flipbook 放進 `godot/textures/`（見下方下載說明，本倉庫不收錄原圖）
4. 按 F5 執行，法師會循環對盟友放治療之雨
5. 調 `main.gd` 開頭的數字：`LOOP` 循環（v1 是 1.8 秒）、`CAST` 詠唱（0.4 秒）、`LAUNCH` 金光雨（0.40 秒）、`HIT` 治癒（0.45 秒）

### Unity
1. 把 `assets/healing-rain_rain.png` 拖進專案，Texture Type 設 Sprite，Sprite Mode 設 Multiple
2. Sprite Editor 切成 4×4 共 16 格，拖進場景做成 Animation Clip
3. 播放速度建議 16 fps；治療命中時疊加金光雨，底下鋪 `assets/healing_mark.png` 地面治癒印記

### Unreal
1. 匯入貼圖，在材質裡用 Flipbook 節點，Rows 4、Columns 4
2. 接到粒子系統的 SubUV，播放 16 格循環

### Three.js / Web
1. 用 `THREE.Sprite` + 貼圖 offset 做 4×4 flipbook
2. 每格 1/16 秒切換，`healing-rain_rain.png` 做金光雨，`healing_mark.png` 做地面治癒印記

## v1 提示詞重做（2026-12-25，等 Lee 批准）

v1 影片（`14-healing-rain-v1-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格做，沿用 01 v9／02 v2／06 v2／07 驗證過的方法：詠唱 0.4 秒、金光雨 0.40 秒、治癒命中 0.45 秒、殘留到 1.8 秒，1.8 秒循環不變。等角 2.5D 視角，法師站金色法陣上雙手聚金光，金光雨落在盟友身上、治癒光柱升起、手繪雙重爆發＋回復光圈＋自繪金光雨＋地面治癒印記，盟友由前傾挺直、全身轉暖金色。`godot/` 是 v1 範例專案：`vfx/healing-rain.vfx.json`（16 層），`making.json` 的 version 是 `v1-prompt`。

仍粗糙之處（誠實記錄，見 `making.json`）：0.73 秒爆發中心偏亮、黃白感較重（光柱＋雙重爆發＋光暈疊加，爆發瞬間盟友被擋住）；0.2 秒聚能球比 06 的金光球小一圈；法師仍是幾何剪影。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v1 詠唱聚能、治癒光柱、治癒爆發、回復光圈用 KanaWorks 手繪 flipbook（`light_charge_01`、`light_column_01`、`light_impact_01`、`light_impact_02`、`light_aura_01`）。
KanaWorks 素材不是開源授權，須署名，不可當素材包再發佈、不可宣稱是自己畫的——所以5張原圖不放在本倉庫，
要跑 `godot/` 範例請自行下載後放進 `godot/textures/`，下載的檔名要去掉 _01／_02 改名（範例程式讀的是改名後的檔名）：

- `light_charge_01.png` ← `assets/light/light_charge_01/light_charge_01.png`，下載後改名為 `light_charge.png`
- `light_column_01.png` ← `assets/light/light_column_01/light_column_01.png`，下載後改名為 `light_column.png`
- `light_impact_01.png` ← `assets/light/light_impact_01/light_impact_01.png`，下載後改名為 `light_impact.png`
- `light_impact_02.png` ← `assets/light/light_impact_02/light_impact_02.png`，下載後改名為 `light_impact2.png`
- `light_aura_01.png` ← `assets/light/light_aura_01/light_aura_01.png`，下載後改名為 `light_aura.png`

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 免費，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## 授權

MIT License，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
本倉庫程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。
KanaWorks 手繪素材除外：須署名 `VFX: KanaWorks_AI (@KanaWorks_AI)`，不可當素材包再發佈（見上方 v1 說明）。
