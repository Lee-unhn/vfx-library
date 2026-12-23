# 09 地刺突襲 Earth Spike Ambush

MIT 授權，程式碼與貼圖都公開。法師雙手聚起金光，金色水晶地刺從地面升起刺穿木樁靶，碎石爆發，地上留下土印、水晶簇站立，適合地刺、土系、陷阱技能。

- 預覽影片是用包裡貼圖實際算出來的，真正能用的是 `assets/` 貼圖和 `godot/` 範例，實際效果以貼圖和範例為準。
- 貼圖是一張圖排成 16 格的「翻頁動畫書」：一格一格翻過去，畫面就動起來了。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `09-earth-spikes-v1-prompt.mp4` — v1 會動的預覽，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環
- `assets/earth-spikes_fog.png` — 自繪柔霧 flipbook，512×512，4×4 共 16 格
- `assets/rock_mark.png` — 自繪地面印記，512×512，單張
- `godot/` — v1 Godot 4.7 範例，打開就能跑，法師會循環對木樁靶放地刺突襲

黑底 = 透明（加法混色）。

## 怎麼用

### Godot（最快）

1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 先裝 maneki-vfx addon（MIT）：https://github.com/francosae/maneki-vfx ，放進 `godot/addons/maneki_vfx/`
3. 再下載6張 KanaWorks 手繪 flipbook 放進 `godot/textures/`（見下方下載說明，本倉庫不收錄原圖）
4. 按 F5 執行，法師會循環對木樁靶放地刺突襲
5. 調 `main.gd` 開頭的數字：`LOOP` 循環（v1 是 1.8 秒）、`CAST` 詠唱（0.4 秒）、`LAUNCH` 發射（0.40 秒）、`HIT` 命中（0.62 秒）

### Unity
1. 把 `assets/earth-spikes_fog.png` 拖進專案，Texture Type 設 Sprite，Sprite Mode 設 Multiple
2. Sprite Editor 切成 4×4 共 16 格，拖進場景做成 Animation Clip
3. 播放速度建議 16 fps；地刺突襲爆發時疊加柔霧，底下鋪 `assets/rock_mark.png` 地面印記

### Unreal
1. 匯入貼圖，在材質裡用 Flipbook 節點，Rows 4、Columns 4
2. 接到粒子系統的 SubUV，播放 16 格循環

### Three.js / Web
1. 用 `THREE.Sprite` + 貼圖 offset 做 4×4 flipbook
2. 每格 1/16 秒切換，`earth-spikes_fog.png` 做殘留柔霧，`rock_mark.png` 做地面印記

## v1 提示詞重做（2026-12-21，2026-12-23 Lee 批准過關）

v1 影片（`09-earth-spikes-v1-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格做，沿用 01 v9／02 v2／06 v2／07 驗證過的方法：詠唱 0.4 秒、地刺升起 0.22 秒、碎石命中 0.62 秒、殘留到 1.8 秒，1.8 秒循環不變。等角 2.5D 視角，法師站金色法陣上雙手聚金光，金色水晶刺從地面升起刺向木樁靶，手繪水晶地刺＋碎石爆發＋自繪塵霧＋地面土印，雙刺生命延長到循環結束。`godot/` 是 v1 範例專案：`vfx/earth-spikes.vfx.json`（11 層），`making.json` 的 version 是 `v1-prompt`。

仍粗糙之處（誠實記錄，見 `making.json`）：0.73 秒爆發中心偏亮，看起來像火焰多於岩石。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v1 詠唱聚能、飛行、命中爆發、殘留柔霧、地面印記用 KanaWorks 手繪 flipbook（`rock_charge_01`、`rock_column_01`、`rock_column_02`、`rock_impact_01`、`rock_impact_03`、`rock_aura_01`）。
KanaWorks 素材不是開源授權，須署名，不可當素材包再發佈、不可宣稱是自己畫的——所以6張原圖不放在本倉庫，
要跑 `godot/` 範例請自行下載後放進 `godot/textures/`，下載的檔名要去掉 _01／_02／_03 改名（範例程式讀的是改名後的檔名）：

- `rock_charge_01.png` ← `assets/rock/rock_charge_01/rock_charge_01.png`，下載後改名為 `rock_charge.png`
- `rock_column_01.png` ← `assets/rock/rock_column_01/rock_column_01.png`，下載後改名為 `rock_column.png`
- `rock_column_02.png` ← `assets/rock/rock_column_02/rock_column_02.png`，下載後改名為 `rock_column2.png`
- `rock_impact_01.png` ← `assets/rock/rock_impact_01/rock_impact_01.png`，下載後改名為 `rock_impact.png`
- `rock_impact_03.png` ← `assets/rock/rock_impact_03/rock_impact_03.png`，下載後改名為 `rock_impact3.png`
- `rock_aura_01.png` ← `assets/rock/rock_aura_01/rock_aura_01.png`，下載後改名為 `rock_aura.png`

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 免費，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## 授權

MIT License，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
本倉庫程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。
KanaWorks 手繪素材除外：須署名 `VFX: KanaWorks_AI (@KanaWorks_AI)`，不可當素材包再發佈（見上方 v1 說明）。
