# معمارية المشروع (Architecture)

## نظرة عامة

المشروع مبني على Godot 4.7 ويستخدم نمط **Scene Tree** مع **Autoloads** للمديرين العالميين و **Composition** للمكونات القابلة لإعادة الاستخدام.

## المكونات الأساسية

| المكون | النوع | الوظيفة |
|--------|-------|---------|
| `Game` | Node (مشهد) | الجذر الرئيسي، يدير UI والمدخلات |
| `Player` | CharacterBody2D | اللاعب، يتحكم بالحركة والقتال |
| `HealthComponent` | Node (Component) | نظام الصحة القابل لإعادة الاستخدام |
| `BaseEnemy` | CharacterBody2D | الفئة الأساسية للأعداء |
| `Gun` | Marker2D | سلاح اللاعب |
| `LootDrop` | Node (static) | توزيع الغنائم |
| `SaveManager` | RefCounted (static) | حفظ وتحميل اللعبة |
| `CheckpointManager` | Node (Autoload) | إدارة نقاط التفتيش |
| `GameManager` | Node (Autoload) | إدارة حالة اللعبة العالمية |
| `Checkpoint` | Area2D | نقطة تفتيش في المستوى |

## مخطط الاعتماديات

```
                    ┌─────────────────────────────────┐
                    │          Autoloads               │
                    │  ┌──────────┐  ┌──────────────┐  │
                    │  │  Music   │  │  GameManager  │  │
                    │  └──────────┘  └──────┬───────┘  │
                    │  ┌────────────────┐   │           │
                    │  │CheckpointMgr   │   │           │
                    │  └───────┬────────┘   │           │
                    └──────────┼────────────┼───────────┘
                               │            │
    ┌──────────────────────────┼────────────┼──────────────────────────┐
    │                    Game  │            │                          │
    │                          │            │                          │
    │  ┌─────────────────┐     │            │                          │
    │  │     Level        │     │            │                          │
    │  │  ┌────────────┐  │     │            │                          │
    │  │  │ TileMapLayer│  │     │            │                          │
    │  │  ├────────────┤  │     │            │                          │
    │  │  │   Coins    │──┼─────┼────────────┼──→ Coin → GameManager    │
    │  │  ├────────────┤  │     │            │                          │
    │  │  │  Enemies   │  │     │            │                          │
    │  │  │ ┌────────┐ │  │     │            │                          │
    │  │  │ │Enemy   │─┼──┼─────┼────────────┼──→ BaseEnemy             │
    │  │  │ │Flying  │─┼──┼─────┼────────────┼──→ BaseEnemy             │
    │  │  │ │Shooter │─┼──┼─────┼────────────┼──→ BaseEnemy             │
    │  │  │ └────────┘ │  │     │    EnemyBullet → Player               │
    │  │  ├────────────┤  │     │            │                          │
    │  │  │ ParallaxBg │  │     │            │                          │
    │  │  └────────────┘  │     │            │                          │
    │  └─────────────────┘     │            │                          │
    │                          │            │                          │
    │  ┌─────────────────┐     │            │                          │
    │  │     Player       │     │            │                          │
    │  │  ┌──────────────────┐ │            │                          │
    │  │  │ HealthComponent  │ │            │                          │
    │  │  ├──────────────────┤ │            │                          │
    │  │  │  Gun → Bullet   ─┼─┼────────────┼──→ BaseEnemy.take_damage │
    │  │  ├──────────────────┤ │            │                          │
    │  │  │  Camera2D        │ │            │                          │
    │  │  └──────────────────┘ │            │                          │
    │  └─────────────────┘     │            │                          │
    │                          │            │                          │
    │  ┌─────────────────┐     │            │                          │
    │  │    Checkpoint    │─────┼────────────┼──→ CheckpointManager     │
    │  └─────────────────┘     │            │                          │
    │                          │            │                          │
    │  ┌─────────────────┐     │            │                          │
    │  │  HealthUI        │←────┼────────────┼── HealthComponent        │
    │  ├─────────────────┤     │            │                          │
    │  │  CoinsUI         │←────┼────────────┼── GameManager            │
    │  ├─────────────────┤     │            │                          │
    │  │  PauseMenu       │     │            │                          │
    │  │  └ CoinsCounter  │     │            │                          │
    │  └─────────────────┘     │            │                          │
    └──────────────────────────┼────────────┼──────────────────────────┘
                               │            │
                    ┌──────────┴────────────┴──────────────────┐
                    │           SaveManager (RefCounted)        │
                    │           مستقل عن Scene Tree             │
                    └──────────────────────────────────────────┘
```

## تدفق التحكم (Control Flow)

### حلقة اللعبة الرئيسية
```
Input (Keyboard/Gamepad)
    ↓
Player._physics_process(delta)
    ├── Input.get_axis("move_left", "move_right") ← حركة
    ├── Input.is_action_just_pressed("jump") ← قفز
    ├── Input.is_action_just_pressed("shoot") ← إطلاق
    │   └── Gun.shoot() → Bullet (RigidBody2D)
    └── move_and_slide()
```

### تدفق الضرر
```
Bullet collides with BaseEnemy
    ↓
Bullet._on_body_entered(enemy)
    ↓
enemy.take_damage(1)
    ↓
HealthComponent.take_damage()
    ├── health_changed.emit()
    ├── damage_taken.emit()
    └── if current_health ≤ 0 → died.emit()
        ↓
BaseEnemy._on_base_health_depleted()
    ├── LootDrop.spawn()
    ├── died.emit()
    └── _on_death() → queue_free()
```

### تدفق الموت وإعادة الظهور
```
Player health = 0
    ↓
HealthComponent.died.emit()
    ↓
Player._on_player_died()
    ├── _is_dead = true
    ├── velocity = Vector2.ZERO
    ├── انتظار 1 ثانية
    ├── if CheckpointManager.has_checkpoint():
    │   └── global_position = respawn_position
    │   └── health.reset()
    └── else:
        └── get_tree().reload_current_scene()
```

## تدفق الإشارات (Signal Flow)

| الإشارة | المرسل | المستقبل (المستمعون) |
|---------|--------|---------------------|
| `health_changed` | HealthComponent | HealthUI (تحديث الشريط) |
| `damage_taken` | HealthComponent | (محمية للاستخدام المستقبلي) |
| `died` | HealthComponent | Player / BaseEnemy |
| `coin_collected` | Player | PauseMenu.CoinsCounter |
| `coins_changed` | GameManager | CoinsUI |
| `checkpoint_activated` | CheckpointManager | (محمية للاستخدام المستقبلي) |
| `died` (enemy) | BaseEnemy | (محمية للاستخدام المستقبلي) |

## الأنواع الأساسية (Core Types)

- `CharacterBody2D`: Player, BaseEnemy, Enemy, FlyingEnemy, ShooterEnemy
- `RigidBody2D`: Bullet (رصاصة اللاعب)
- `Area2D`: EnemyBullet, Coin, Checkpoint, HealthPickup, RareItem
- `CanvasLayer`: HealthUI, CoinsUI
- `Control`: PauseMenu
- `Panel`: CoinsCounter
- `Marker2D`: Gun
- `RefCounted`: SaveManager

## الطبقات الفيزيائية

| الرقم | الاسم | الاستخدام |
|-------|-------|-----------|
| 1 | player | اللاعب، EnemyBullet (افتراضي) |
| 2 | enemies | الأعداء |
| 3 | coins | العملات |
| 4 | platforms | المنصات |
| 5 | ground | الأرض |

## الـ Autoloads

| الاسم | المصدر | الوظيفة |
|-------|--------|---------|
| Music | `res://music.tscn` | تشغيل الموسيقى التصويرية |
| GameManager | `res://game_manager.gd` | إدارة العملات والنقاط والمستويات |
| CheckpointManager | `res://checkpoint_manager.gd` | إدارة نقاط التفتيش ومواقع إعادة الظهور |
