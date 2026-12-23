# 13 烈焰風暴 Flame Storm

MIT 授權，程式碼與貼圖都公開。法師雙手聚起橘光，亮黃火球飛向木樁靶，日輪雙重爆發，地面火環燃燒，木樁靶踉蹌後仰、全身焦橘色，適合火球、烈焰、爆發技能。

- 預覽影片是用包裡貼圖實際算出來的，真正能用的是 `assets/` 貼圖和 `godot/` 範例，實際效果以貼圖和範例為準。
- 貼圖是一張圖排成 16 格的「翻頁動畫書」：一格一格翻過去，畫面就動起來了。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `13-flame-storm-v1-prompt.mp4` — v1 會動的預覽，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環
- `assets/flame-storm_fog.png` — 自繪柔霧 flipbook，512×512，4×4 共 16 格
- `assets/flame_mark.png` — 自繪地面印記，512×512，單張
- `godot/` — v1 Godot 4.7 範例，打開就能跑，法師會循環對木樁靶放烈焰風暴

黑底 = 透明（加法混色）。

## 怎麼用

### Godot（最快）

1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 先裝 maneki-vfx addon（MIT）：https://github.com/francosae/maneki-vfx ，放進 `godot/addons/maneki_vfx/`
3. 再下載5張 KanaWorks 手繪 flipbook 放進 `godot/textures/`（見下方下載說明，本倉庫不收錄原圖）
4. 按 F5 執行，法師會循環對木樁靶放烈焰風暴
5. 調 `main.gd` 開頭的數字：`LOOP` 循環（v1 是 1.8 秒）、`CAST` 詠唱（0.4 秒）、`LAUNCH` 發射（0.40 秒）、`HIT` 命中（0.62 秒）

### Unity
1. 把 `assets/flame-storm_fog.png` 拖進專案，Texture Type 設 Sprite，Sprite Mode 設 Multiple
2. Sprite Editor 切成 4×4 共 16 格，拖進場景做成 Animation Clip
3. 播放速度建議 16 fps；烈焰風暴爆發時疊加柔霧，底下鋪 `assets/flame_mark.png` 地面印記

### Unreal
1. 匯入貼圖，在材質裡用 Flipbook 節點，Rows 4、Columns 4
2. 接到粒子系統的 SubUV，播放 16 格循環

### Three.js / Web
1. 用 `THREE.Sprite` + 貼圖 offset 做 4×4 flipbook
2. 每格 1/16 秒切換，`flame-storm_fog.png` 做殘留柔霧，`flame_mark.png` 做地面印記

## v1 提示詞重做（2026-12-21，2026-12-23 Lee 批准過關）

v1 影片（`13-flame-storm-v1-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格做，沿用 01 v9／02 v2／06 v2／07 驗證過的方法：詠唱 0.4 秒、火球飛行 0.22 秒、日輪命中 0.62 秒、殘留到 1.8 秒，1.8 秒循環不變。等角 2.5D 視角，法師站橘色法陣上雙手聚橘光，火球沿貝茲弧線飛向木樁靶胸口，手繪火球＋日輪雙重爆發＋自繪火霧＋地面火印，火環加大到 3.0x5.2、發光 1.4、末段透明度留 0.7。`godot/` 是 v1 範例專案：`vfx/flame-storm.vfx.json`（11 層），`making.json` 的 version 是 `v1-prompt`。

仍粗糙之處（誠實記錄，見 `making.json`）：0.73 秒爆發中心偏亮、黃白感較重（火球＋雙重爆發＋光暈疊加）；0.5 秒火球本體偏黃白（KanaWorks 原畫火球中心本來就亮）。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v1 詠唱聚能、飛行、命中爆發、殘留柔霧、地面印記用 KanaWorks 手繪 flipbook（`fire_charge_01`、`fire_projectile_01`、`fire_impact_01`、`fire_impact_02`、`fire_aura_01`）。
KanaWorks 素材不是開源授權，須署名，不可當素材包再發佈、不可宣稱是自己畫的——所以5張原圖不放在本倉庫，
要跑 `godot/` 範例請自行下載後放進 `godot/textures/`，下載的檔名要去掉 _01／_02／_03 改名（範例程式讀的是改名後的檔名）：

- `fire_charge_01.png` ← `assets/fire/fire_charge_01/fire_charge_01.png`，下載後改名為 `fire_charge.png`
- `fire_projectile_01.png` ← `assets/fire/fire_projectile_01/fire_projectile_01.png`，下載後改名為 `fire_projectile.png`
- `fire_impact_01.png` ← `assets/fire/fire_impact_01/fire_impact_01.png`，下載後改名為 `fire_impact.png`
- `fire_impact_02.png` ← `assets/fire/fire_impact_02/fire_impact_02.png`，下載後改名為 `fire_impact2.png`
- `fire_aura_01.png` ← `assets/fire/fire_aura_01/fire_aura_01.png`，下載後改名為 `fire_aura.png`

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 免費，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## 授權

MIT License，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
本倉庫程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。
KanaWorks 手繪素材除外：須署名 `VFX: KanaWorks_AI (@KanaWorks_AI)`，不可當素材包再發佈（見上方 v1 說明）。
