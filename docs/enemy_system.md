# نظام الأعداء (Enemy System)

## BaseEnemy — الفئة الأساسية

**الملف**: `enemy/base_enemy.gd`
**الفئة**: `BaseEnemy` ← `CharacterBody2D`

### الخصائص
```gdscript
@export var max_health: int = 1
@export var invulnerability_duration: float = 0.0
@export var enable_loot: bool = true
```

### الإشارات
```gdscript
signal died()
```

### المكونات
- **HealthComponent**: يُنشأ ديناميكياً في `_ready()`
- **LootDrop**: يُستدعى عند الموت

### الدوال الأساسية
| الدالة | الوصف |
|--------|-------|
| `_ready()` | ينشئ `HealthComponent` ويربط إشارة `died` |
| `take_damage(amount)` | يمرر الضرر إلى `HealthComponent` |
| `_on_base_health_depleted()` | يُسقط الغنائم، يرسل `died.emit()`، يستدعي `_on_death()` |
| `_do_loot_drop()` | يستدعي `LootDrop.spawn()` |
| `_find_player()` | يبحث عن عقدة `Player` في Scene Tree (بحث متكرر) |
| `_on_death()` | `queue_free()` — يمكن تجاوزها |

## الأعداء الموجودون

### 1. Enemy (عدو أرضي)
**الملف**: `enemy/enemy.gd` / `enemy/enemy.tscn`
**الفئة**: `Enemy` ← `BaseEnemy`

**السلوك**:
- يمشي بسرعة 22px/s
- يرتد عند اصطدامه بالحوائط (`is_on_wall()`)
- يكشف الحواف بـ `FloorDetectorLeft` و `FloorDetectorRight`
- إذا لم يجد الأرض يتجه للاتجاه المعاكس

**الدوال الخاصة**:
| الدالة | الوصف |
|--------|-------|
| `_on_death()` | يستدعي `destroy()` → يوقف الحركة |
| `get_new_animation()` | يختار الأنيماشن حسب الحالة (idle/walk/destroy) |

### 2. FlyingEnemy (عدو طائر)
**الملف**: `enemy/flying_enemy.gd` / `enemy/flying_enemy.tscn`
**الفئة**: `FlyingEnemy` ← `BaseEnemy`

**الحالات**:
- `PATROL`: دورية ضمن نطاق 40px من نقطة البداية
- `CHASE`: مطاردة اللاعب ضمن نطاق 120px
- `DEAD`: توقف تام

**السلوك**:
- يطير بسرعة 40px/s في وضع الدورية
- يتسارع إلى 55px/s في وضع المطاردة
- لا يتأثر بالجاذبية (`velocity.y = 0.0`)
- يرسم نفسه عبر `_draw()` (مضلع أخضر)

### 3. ShooterEnemy (عدو رامٍ)
**الملف**: `enemy/shooter_enemy.gd` / `enemy/shooter_enemy.tscn`
**الفئة**: `ShooterEnemy` ← `BaseEnemy`

**السلوك**:
- ثابت لا يتحرك (لا `_physics_process` مخصص للحركة)
- يطلق رصاصة `EnemyBullet` باتجاه اللاعب كل 1.5 ثانية
- نطاق الرؤية: 200px
- الرصاصة: `Area2D` تتحرك بسرعة 150px/s لمدة 3.5 ثوانٍ

## EnemyBullet

**الملف**: `enemy/enemy_bullet.gd` / `enemy/enemy_bullet.tscn`
**الفئة**: `EnemyBullet` ← `Area2D`

**الخصائص**:
- سرعة: 150px/s
- عمر: 3.5 ثوانٍ
- collision_mask = 25 (يكشف اللاعب والمنصات والأرض)
- يسبب 1 ضرر للاعب عند التصادم

## كيفية إضافة عدو جديد

### الخطوات
1. **أنشئ ملف السكريبت** في `enemy/`:
   ```gdscript
   class_name NewEnemy
   extends "res://enemy/base_enemy.gd"
   ```

2. **أنشئ المشهد** في `enemy/`:
   - عقدة جذر: `CharacterBody2D`
   - اربط السكريبت
   - أضف `CollisionShape2D` و `Sprite2D`
   - أضف `AnimationPlayer` إذا لزم الأمر
   - رايات التصادم: `PlatformDetector`، `FloorDetectorLeft/Right` حسب الحاجة

3. **تجاوز الدوال**:
   ```gdscript
   func _ready() -> void:
       max_health = 3
       invulnerability_duration = 0.5
       super()  # مهم: استدعِ super بعد تعيين القيم

   func _physics_process(delta: float) -> void:
       # سلوك العدو
       move_and_slide()

   func _on_death() -> void:
       # سلوك الموت المخصص
       queue_free()
   ```

4. **أضف العدو إلى المستوى** عبر `level.tscn` في عقدة `Enemies`.

## أفضل الممارسات

1. **استخدم `BaseEnemy` دائماً**: لا تنشئ عدواً من `CharacterBody2D` مباشرة.
2. **لا تنشئ `HealthComponent`**: استخدم الموجود في `BaseEnemy`.
3. **اضبط `max_health` قبل استدعاء `super()`** في `_ready()`.
4. **استخدم `_on_death()`** لتخصيص سلوك الموت ولا تستدع `queue_free()` بنفسك — `BaseEnemy` يتولى ذلك.
5. **تجنب تكرار `_find_player()`**: الدالة موجودة في `BaseEnemy` — استخدم `_find_player()` مباشرة.
6. **استخدم `@export`** للقيم القابلة للتعديل.
7. **استخدم الحالات (State machine)** للسلوك المعقد.
8. **أضف `CollisionShape2D`** للمشهد وليس عبر الكود (للحفاظ على التحرير المرئي).

## ملاحظات

- `FlyingEnemy` و `ShooterEnemy` يكرران دالتي `_find_player()` و `_find_player_recursive()` الموجودتين أصلاً في `BaseEnemy` — هذا تكرار يحتاج إصلاحاً مستقبلياً.
