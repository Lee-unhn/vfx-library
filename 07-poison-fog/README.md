# 07 毒霧爆發 Poison Fog

MIT 授權，程式碼與貼圖都公開。法師雙手聚起綠紫毒光，毒球飛向木樁靶，爆開成一大團毒霧，地上留下綠紫毒池，木樁靶全身病態綠、踉蹌後仰，適合中毒、毒霧、瘟疫、刺客技能。

- 預覽影片是用包裡貼圖實際算出來的，真正能用的是 `assets/` 貼圖和 `godot/` 範例，實際效果以貼圖和範例為準。
- 貼圖是一張圖排成 16 格的「翻頁動畫書」：一格一格翻過去，畫面就動起來了。
- 試玩 / 來源：https://github.com/Lee-unhn/vfx-library

## 檔案

- `07-poison-fog-v2-prompt.mp4` — v2 會動的預覽，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環
- `assets/poison_fog_burst.png` — 自繪毒霧 flipbook，512×512，4×4 共 16 格
- `assets/poison_pool.png` — 自繪地面毒池 flipbook，512×512，4×4 共 16 格
- `godot/` — v2 Godot 4.7 範例，打開就能跑，法師會循環對木樁靶放毒霧

黑底 = 透明（加法混色）。

## 怎麼用

### Godot（最快）

1. 用 Godot 4.7 開啟 `godot/project.godot`
2. 先裝 maneki-vfx addon（MIT）：https://github.com/francosae/maneki-vfx ，放進 `godot/addons/maneki_vfx/`
3. 再下載五張 KanaWorks 手繪 flipbook 放進 `godot/textures/`（見下方下載說明，本倉庫不收錄原圖）
4. 按 F5 執行，法師會循環對木樁靶放毒霧
5. 調 `main.gd` 開頭的數字：`LOOP` 循環（v2 是 1.8 秒）、`CAST` 詠唱（0.4 秒）、`LAUNCH` 發射（0.40 秒）、`HIT` 命中（0.62 秒）

### Unity
1. 把 `assets/poison_pool.png` 拖進專案，Texture Type 設 Sprite，Sprite Mode 設 Multiple
2. Sprite Editor 切成 4×4 共 16 格，拖進場景做成 Animation Clip
3. 播放速度建議 16 fps；毒霧爆發時疊加 `poison_fog_burst.png`，底下鋪毒池

### Unreal
1. 匯入貼圖，在材質裡用 Flipbook 節點，Rows 4、Columns 4
2. 接到粒子系統的 SubUV，播放 16 格循環

### Three.js / Web
1. 用 `THREE.Sprite` + 貼圖 offset 做 4×4 flipbook
2. 每格 1/16 秒切換，`poison_fog_burst.png` 做爆發，`poison_pool.png` 做地面殘留

## v2 提示詞重做（2026-12-20，2026-12-21 Lee 批准過關）

v2 影片（`07-poison-fog-v2-prompt.mp4`，Godot 4.7 實錄，960×540、30fps、7.2 秒、4 個循環）
用 maneki-vfx 的提示詞驅動 JSON 規格做，沿用 01 v9／02 v2／06 v2 驗證過的方法：詠唱 0.4 秒、毒球飛行 0.22 秒、毒霧命中 0.62 秒、殘留到 1.8 秒，1.8 秒循環不變。等角 2.5D 視角，法師站綠色法陣上雙手聚綠紫毒光，毒球沿貝茲弧線飛向木樁靶胸口，手繪爆發＋毒霧雲＋自繪柔霧＋地面毒池，木樁靶中毒後全身病態綠、踉蹌後仰。
`godot/` 是 v2 範例專案：`vfx/poison_fog.vfx.json`（16 層），`making.json` 的 version 是 `v2-prompt`。

v2 只修 Lee 批准的兩處：1.5 秒殘留毒霧太尖刺，改成自繪圓潤綠紫柔霧團主導殘留期（查過 KanaWorks `poison_impact_03` 全部 64 格都是放射狀尖刺，換格解決不了）；0.8 秒爆發中心太白，白核拿掉，爆發全程綠紫色。兩處都逐格對照 v1 驗過。

仍粗糙之處（誠實記錄，見 `making.json`）：0.2 秒聚能球比 06 的金光球小一圈；法師仍是幾何剪影；0.4 秒詠唱柱像光劍；1.8 秒循環接點右下角有幾顆毒點餘燼；毒球飛行中段本體偏小。

**VFX: KanaWorks_AI (@KanaWorks_AI)** — https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx

v2 詠唱聚能、飛行毒球、命中爆發、殘留毒霧、毒氣環用 KanaWorks 手繪 flipbook（`poison_charge_01`、`poison_projectile_01`、`poison_impact_01`、`poison_impact_03`、`poison_aura_01`）。
KanaWorks 素材不是開源授權，須署名，不可當素材包再發佈、不可宣稱是自己畫的——所以五張原圖不放在本倉庫，
要跑 `godot/` 範例請自行下載後放進 `godot/textures/`：

- `poison_charge_01.png` ← `assets/poison/poison_charge_01/poison_charge_01.png`
- `poison_projectile_01.png` ← `assets/poison/poison_projectile_01/poison_projectile_01.png`
- `poison_impact_01.png` ← `assets/poison/poison_impact_01/poison_impact_01.png`
- `poison_impact_03.png` ← `assets/poison/poison_impact_03/poison_impact_03.png`
- `poison_aura_01.png` ← `assets/poison/poison_aura_01/poison_aura_01.png`

下載來源：https://github.com/kanaworksai-hue/kanaworks-sakuga-vfx
（KanaWorks_AI VFX Asset License 1.0，年收入 < USD 1M 免費，須署名）。
本倉庫其餘程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。

## 授權

MIT License，可修改、可再發佈，保留授權聲明即可。詳見 `LICENSE`。
本倉庫程式碼與自繪貼圖皆為 MIT 授權，程式碼與貼圖都公開。
KanaWorks 手繪素材除外：須署名 `VFX: KanaWorks_AI (@KanaWorks_AI)`，不可當素材包再發佈（見上方 v2 說明）。
