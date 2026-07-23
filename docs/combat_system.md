# نظام القتال (Combat System)

## نظرة عامة

نظام القتال بسيط: اللاعب يطلق رصاصات تصيب الأعداء، والأعداء يسببون ضرراً عند التصادم أو عبر إطلاق رصاصاتهم الخاصة.

## مكونات القتال

### 1. Gun (سلاح اللاعب)
**الملف**: `player/gun.gd`
**الفئة**: `Gun` ← `Marker2D`

| الخاصية | القيمة |
|---------|--------|
| سرعة الرصاصة | 850px/s |
| مشهد الرصاصة | `res://player/bullet.tscn` |
| مؤقت التبريد | `Cooldown` (يمنع الإطلاق المتكرر) |

**السلوك**:
- يستدعيه `Player._physics_process()` عند ضغط زر `shoot`
- يُنشئ `Bullet` ويضعه كطفل للـ `Gun` (`add_child`)
- يجعل الرصاصة `set_as_top_level(true)` لتتحرك بحرية
- يُشغل صوت إطلاق النار

### 2. Bullet (رصاصة اللاعب)
**الملف**: `player/bullet.gd`
**الفئة**: `Bullet` ← `RigidBody2D`

**السلوك**:
- تتحرك كجسم فيزيائي صلب (RigidBody2D) بسرعة 850px/s
- عند التصادم مع `BaseEnemy`: تستدعي `enemy.take_damage(1)`
- أنيماشن التدمير: `animation_player.play("destroy")`

**آلية التصادم**:
```gdscript
func _on_body_entered(body: Node) -> void:
    if body is _BaseEnemy:
        (body as _BaseEnemy).take_damage(1)
```

### 3. EnemyBullet (رصاصة العدو)
**الملف**: `enemy/enemy_bullet.gd`
**الفئة**: `EnemyBullet` ← `Area2D`

| الخاصية | القيمة |
|---------|--------|
| السرعة | 150px/s |
| العمر | 3.5 ثوانٍ |
| الضرر | 1 نقطة |
| collision_mask | 25 (player + platforms + ground) |

**السلوك**:
- تتحرك في اتجاه محدد عند الإنشاء
- عند التصادم مع `Player`: تستدعي `player.take_damage(1)`
- تنتهي تلقائياً بعد 3.5 ثوانٍ

### 4. Player Knockback
عند اصطدام اللاعب بعدو:
```gdscript
func _on_hurt_box_body_entered(body: Node) -> void:
    if body is _BaseEnemy:
        var enemy := body as _BaseEnemy
        var knockback_dir = (global_position - enemy.global_position).normalized()
        velocity = knockback_dir * KNOCKBACK_FORCE  # 400px
        take_damage(1)
```

### 5. HealthComponent
**الملف**: `health_component.gd`
**الفئة**: `HealthComponent` ← `Node`

| الخاصية | القيمة الافتراضية |
|---------|------------------|
| `max_health` | 3 |
| `current_health` | = max_health (عند البدء) |
| `invulnerability_duration` | 0.5 ثانية |
| `is_invulnerable` | false |
| `is_dead` | false |

**الإشارات**:
```gdscript
signal health_changed(current_value: int)
signal damage_taken(amount: int)
signal healed(amount: int)
signal died()
```

**القيم في اللعبة الحالية**:
| الكيان | max_health | invulnerability_duration |
|--------|------------|-------------------------|
| Player | 5 | 1.0 ثانية |
| BaseEnemy (جميع الأعداء) | 1 | 0.0 ثانية |

## تدفق القتال

### اللاعب ← عدو
```
Input → Gun.shoot() → Bullet → collision with BaseEnemy
    ↓
BaseEnemy.take_damage(1)
    ↓
HealthComponent.take_damage(1)
    ├── current_health = 0
    ├── died.emit()
    └── _on_base_health_depleted()
        ├── LootDrop.spawn()
        └── queue_free()
```

### عدو ← لاعب
```
EnemyBullet or Enemy body collision with Player
    ↓
Player._on_hurt_box_body_entered(body)
    ├── velocity = knockback_dir * 400
    └── Player.take_damage(1)
        ↓
HealthComponent.take_damage(1)
    ├── current_health -= 1
    ├── health_changed.emit() → HealthUI
    └── if current_health ≤ 0:
        └── died.emit() → _on_player_died()
```

## إصلاحات مستقبلية محتملة

1. **تدمير الرصاصة**: `Bullet` لا يُدمر نفسه بعد إصابة العدو — قد يستمر في الحركة ويصيب أعداء آخرين.
2. **تكرار `_find_player()`**: دالة البحث عن اللاعب مكررة في `FlyingEnemy` و `ShooterEnemy`.
3. **EnemyBullet collision_layer**: يستخدم الطبقة الافتراضية (player layer 1) بدلاً من layer 2 (enemies).
