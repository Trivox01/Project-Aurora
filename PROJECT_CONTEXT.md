# وصف المشروع (Project Context)

## معلومات أساسية
- **إصدار Godot**: 4.7 (config_features = "4.7", config_version = 5)
- **نوع اللعبة**: 2D Platformer — pixel art, جانب التمرير الجانبي
- **الرندرر**: Compatibility (GL_COMPATIBILITY)
- **حجم النافذة**: 800×480 (ممدد إلى 1600×960)
- **الجاذبية**: 2100 بكسل/ثانية²
- **معدل الفيزياء**: 120 tick/sec
- **مصدر المشروع**: Godot Official Demo — "Platformer 2D"
- **اللغة**: GDScript

## بنية المجلدات
```
D:\2d game\platformer\
├── .git/                   # مستودع Git
├── .godot/                 # ملفات Godot الداخلية
├── enemy/                  # الأعداء
│   ├── base_enemy.gd       # الفئة الأساسية للأعداء
│   ├── enemy.gd / .tscn    # عدو أرضي (يمشي)
│   ├── flying_enemy.gd / .tscn  # عدو طائر (دورية/مطاردة)
│   ├── shooter_enemy.gd / .tscn # عدو رامٍ (يطلق رصاص)
│   ├── enemy_bullet.gd / .tscn  # رصاصة العدو
│   ├── hit.wav             # صوت الضربة
│   └── explode.wav         # صوت الانفجار
├── gui/                    # واجهة المستخدم (للقوائم)
│   ├── pause_menu.gd / .tscn      # قائمة الإيقاف المؤقت
│   ├── pause_menu_singleplayer.tscn
│   ├── pause_menu_splitscreen.tscn
│   ├── coins_counter.gd / .tscn    # عداد القطع النقدية
│   ├── theme.tres          # ثيم الواجهة
│   └── *.webp              # أزرار اللمس
├── items/                  # العناصر القابلة للالتقاط
│   ├── health_pickup.tscn  # عنصر الشفاء
│   └── rare_item.tscn      # عنصر نادر
├── level/                  # المستوى
│   ├── level.gd / .tscn          # سكريبت ومشهد المستوى
│   ├── coin.gd / .tscn           # القطعة النقدية
│   ├── tileset.tres               # مجموعة البلاطات
│   ├── tiles.webp                 # نسيج البلاطات
│   ├── background/                # الخلفية (parallax)
│   │   ├── parallax_background.tscn
│   │   ├── sky.webp, cloud_*.webp, distant_platforms_*.webp
│   ├── platforms/                 # المنصات
│   │   ├── platform.tscn
│   │   ├── moving_platform.webp, one_way_platform.webp
│   └── props/                     # الديكورات
│       ├── tree_*.webp, bush_1.webp, rock_1.webp
│       ├── grass_*.webp, flower_1.webp, fern_1.webp
│       └── wind_sway.tres (material)
├── player/                 # اللاعب
│   ├── player.gd / .tscn          # سكريبت ومشهد اللاعب
│   ├── bullet.gd / .tscn          # رصاصة اللاعب
│   ├── gun.gd                     # سلاح اللاعب
│   ├── robot.webp                 # سبرايت الروبوت
│   └── *.wav                      # مؤثرات صوتية
├── screenshots/            # لقطات الشاشة
│   └── platformer.webp
├── ui/                     # واجهة المستخدم (HUD)
│   ├── health_ui.gd / .tscn       # شريط الصحة
│   └── coins_ui.gd / .tscn        # عرض القطع النقدية
├── project.godot           # ملف إعدادات المشروع
├── game.gd / .uid          # سكريبت اللعبة الأساسي
├── game_singleplayer.tscn  # مشهد اللعبة (لاعب واحد)
├── game_splitscreen.gd / .tscn  # مشهد اللعبة (شاشة مقسمة)
├── health_component.gd     # مكون الصحة القابل لإعادة الاستخدام
├── loot_drop.gd            # نظام توزيع الغنائم
├── save_manager.gd         # نظام الحفظ
├── checkpoint_manager.gd   # مدير نقاط التفتيش (autoload)
├── checkpoint.gd / .tscn   # نقطة تفتيش
├── game_manager.gd         # مدير اللعبة (autoload)
├── music.tscn / music.ogg  # الموسيقى التصويرية (autoload)
├── test_save.gd            # اختبار نظام الحفظ
├── icon.webp               # أيقونة المشروع
└── opencode.json           # إعدادات opencode MCP
```

## الأنظمة الموجودة

### 1. نظام اللاعب (Player)
- **الملف**: `player/player.gd`
- **الفئة**: `Player` ← `CharacterBody2D`
- **الميزات**: حركة أفقية مع تسارع، قفز، قفز مزدوج، إطلاق نار، knockback عند الضرر، موت وإعادة ظهور
- **الصحة**: ينشئ `HealthComponent` ديناميكياً (`max_health = 5`، `invulnerability_duration = 1.0`)
- **الكاميرا**: مرفقة باللاعب كـ `Camera2D`

### 2. نظام الأعداء (Enemies)
- **الفئة الأساسية**: `BaseEnemy` ← `CharacterBody2D` في `enemy/base_enemy.gd`
- **الميزات**: صحة (HealthComponent)، غنائم (LootDrop)، بحث عن اللاعب

#### الأعداء الموجودون:
| العدو | الفئة | الملف | السلوك |
|-------|-------|-------|--------|
| Enemy (أرضي) | `Enemy` ← `BaseEnemy` | `enemy/enemy.gd` | يمشي يمنة ويسرة، يرتد عند الحوائط والحواف |
| FlyingEnemy (طائر) | `FlyingEnemy` ← `BaseEnemy` | `enemy/flying_enemy.gd` | دورية + مطاردة ضمن نطاق 120px |
| ShooterEnemy (رامٍ) | `ShooterEnemy` ← `BaseEnemy` | `enemy/shooter_enemy.gd` | يطلق رصاصاً باتجاه اللاعب ضمن نطاق 200px، معدل إطلاق 1.5 ثانية |

### 3. نظام الصحة (HealthComponent)
- **الملف**: `health_component.gd`
- **الفئة**: `HealthComponent` ← `Node`
- **الميزات**: `max_health`، `current_health`، فترة حصانة (`invulnerability_duration`)، شفاء، إشارات (`health_changed`، `damage_taken`، `healed`، `died`)
- **ملاحظة**: يُنشأ ديناميكياً في `Player` و `BaseEnemy`

### 4. نظام الغنائم (LootDrop)
- **الملف**: `loot_drop.gd`
- **الفئة**: `LootDrop` ← `Node` (static methods)
- **آلية التوزيع**: عشوائي
  - 70%: قطعة نقدية واحدة
  - 20%: قطعتان نقديتان
  - 8%: عنصر شفاء
  - 2%: عنصر نادر

### 5. نظام الحفظ (SaveManager)
- **الملف**: `save_manager.gd`
- **الفئة**: `SaveManager` ← `RefCounted`
- **الوظائف**: حفظ/تحميل/حذف/التحقق من وجود ملف الحفظ
- **التخزين**: JSON في `user://save.dat`
- **ملاحظة**: كل الدوال static، لا يحتاج إلى instantiation

### 6. نظام نقاط التفتيش (Checkpoints)
- **CheckpointManager**: Autoload (`checkpoint_manager.gd`) — يدير نقاط التفتيش
- **Checkpoint**: `Area2D` (`checkpoint.gd`) — ينشط عند ملامسة اللاعب، يغير اللون من أخضر إلى أصفر

### 7. مدير اللعبة (GameManager)
- **الملف**: `game_manager.gd`
- **النوع**: Autoload
- **المهام**: إدارة القطع النقدية (`coins`)، النقاط (`score`)، المستوى (`current_level`)، عدد الوفيات (`death_count`)، عدد الأعداء المقتولين (`enemies_killed`)

### 8. نظام اللعبة (Game)
- **الملف**: `game.gd` (الفئة: `Game` ← `Node`)
- **المشاهد**:
  - `game_singleplayer.tscn` — لاعب واحد
  - `game_splitscreen.tscn` — شاشة مقسومة للاعبين
- **الوظائف**: إنشاء UI الصحة والقطع النقدية، إدارة الشاشة الكاملة والإيقاف المؤقت

### 9. نظام الرمي (Combat)
- **Gun** (`player/gun.gd`): `Marker2D`، يطلق `Bullet` كـ `RigidBody2D` بسرعة 850px/s
- **Bullet** (`player/bullet.gd`): `RigidBody2D`، يصيب `BaseEnemy`
- **EnemyBullet** (`enemy/enemy_bullet.gd`): `Area2D`، يصيب `Player`، عمر 3.5 ثوانٍ

### 10. نظام العملات (Coins)
- **Coin** (`level/coin.gd`): `Area2D`، قيمة قابلة للتصدير، يرسل إشارة `coin_collected` ويزيد `GameManager.coins`

### 11. واجهة المستخدم (UI/HUD)
- **HealthUI** (`ui/health_ui.gd`): `CanvasLayer` مع `ProgressBar` يعرض صحة اللاعب
- **CoinsUI** (`ui/coins_ui.gd`): `CanvasLayer` مع `Label` يعرض القطع النقدية
- **PauseMenu** (`gui/pause_menu.gd`): `Control` مع رسوم متحركة fade in/out
- **CoinsCounter** (`gui/coins_counter.gd`): `Panel` يظهر ضمن قائمة الإيقاف

### 12. الموسيقى (Music)
- Autoload: `AudioStreamPlayer` في `music.tscn` يشغل `music.ogg`

### 13. المستوى (Level)
- **الملف**: `level/level.gd`
- **الحدود**: `LIMIT_LEFT = -315`, `LIMIT_TOP = -250`, `LIMIT_RIGHT = 955`, `LIMIT_BOTTOM = 690`
- **المحتوى**: TileMapLayer، ParallaxBackground، أعداء، عملات، منصات متحركة، ديكورات

## الطبقات الفيزيائية (Physics Layers)
| الرقم | الاسم |
|-------|------|
| 1 | player |
| 2 | enemies |
| 3 | coins |
| 4 | platforms |
| 5 | ground |

## الـ Autoloads
| الاسم | المصدر |
|------|--------|
| Music | `res://music.tscn` |
| GameManager | `res://game_manager.gd` |
| CheckpointManager | `res://checkpoint_manager.gd` |

## Input Map
- `jump` / `jump_p1` / `jump_p2` — قفز (Space, W, Up, Gamepad)
- `move_left` / `move_right` — حركة (A/D, ←/→, Gamepad)
- `shoot` — إطلاق نار (Space, Z, Mouse Click, Ctrl)
- `toggle_pause` — إيقاف مؤقت (Escape, Start)
- `toggle_fullscreen` — شاشة كاملة (F11, Alt+Enter)
- `splitscreen` — شاشة مقسمة (F2, Back)

## مخطط الاعتماديات (Dependency Graph)
```
Game
├── GameManager (autoload)
│   └── CoinsUI ← يستمع لإشارات coins_changed
├── CheckpointManager (autoload)
│   └── Checkpoint ← ينشط + Player ← يرجع عند الموت
├── Level
│   ├── TileMapLayer
│   ├── Coins ← Coin → Player.coin_collected + GameManager.add_coins
│   ├── Enemies
│   │   ├── Enemy ← BaseEnemy ← HealthComponent + LootDrop
│   │   ├── FlyingEnemy ← BaseEnemy
│   │   └── ShooterEnemy ← BaseEnemy → EnemyBullet → Player
│   └── ParallaxBackground
├── Player
│   ├── HealthComponent
│   ├── Gun → Bullet (RigidBody2D) → BaseEnemy.take_damage
│   └── Camera2D
├── HealthUI ← HealthComponent.health_changed
├── CoinsUI ← GameManager.coins_changed
└── PauseMenu ← GameManager
    └── CoinsCounter

SaveManager: مستقل (RefCounted, static methods)
test_save.gd: يستخدم SaveManager (SceneTree وحيد)
```

## أسلوب الكتابة والتسمية
- للتفاصيل الكاملة حول أسلوب الكتابة والتسمية، انظر `docs/coding_style.md`.

## ملاحظات فنية
- `EnemyBullet` collision_mask = 25 (الطبقات: player + platforms + ground)
- اللاعب يصطاد بالأعداء عبر `HurtBox` (Area2D يُنشأ ديناميكياً)
- `FlyingEnemy` و `ShooterEnemy` يكرران دالتي `_find_player` و `_find_player_recursive` الموجودتين أصلاً في `BaseEnemy` — هذا تكرار (مخالفة لـ DRY).
- `game_splitscreen.gd` يستخدم `SubViewport` مع `world_2d` مشترك
- جميع الكتابات باللغة الإنجليزية حالياً (الكود، README، التعليقات)
- `level.tscn` بصيغة `format=4` بينما باقي المشاهد بصيغة `format=3`
