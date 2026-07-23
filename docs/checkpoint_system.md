# نظام نقاط التفتيش (Checkpoint System)

## نظرة عامة

نظام نقاط التفتيش يسمح للاعب بإعادة الظهور عند آخر نقطة تفتيش نشطة بدلاً من إعادة تحميل المستوى بالكامل عند الموت.

## المكونات

### 1. CheckpointManager (Autoload)
**الملف**: `checkpoint_manager.gd`
**الفئة**: `CheckpointManager` ← `Node` (Autoload)

| المتغير | النوع | القيمة الافتراضية |
|---------|-------|-------------------|
| `_checkpoint_position` | `Vector2` | `Vector2.ZERO` |
| `_has_checkpoint` | `bool` | `false` |

**الإشارات**:
```gdscript
signal checkpoint_activated(position: Vector2)
```

**الدوال**:

| الدالة | الوصف |
|--------|-------|
| `activate(position: Vector2)` | يخزن موقع نقطة التفتيش ويُعلم |
| `get_respawn_position()` | يعيد آخر موقع مسجل |
| `has_checkpoint()` | هل هناك نقطة تفتيش نشطة؟ |
| `clear()` | يعيد تعيين النظام |

### 2. Checkpoint (Area2D)
**الملف**: `checkpoint.gd`
**الفئة**: `Checkpoint` ← `Area2D`

| الخاصية | الوصف |
|---------|-------|
| `_visual` | `ColorRect` — يُظهر لون نقطة التفتيش |
| `COLOR_INACTIVE` | `Color(0.0, 0.8, 0.0, 0.6)` — أخضر شفاف |
| `COLOR_ACTIVE` | `Color(1.0, 0.8, 0.0, 0.9)` — أصفر |

**الإشارات**:
```gdscript
signal activated()
```

## تدفق العمل

### تفعيل نقطة تفتيش
```
Player touches Checkpoint (Area2D.body_entered)
    ↓
Checkpoint._on_body_entered(body)
    ├── if body is Player:
    │   ├── if not CheckpointManager.has_checkpoint() OR
    │   │      position != current_position:
    │   │   └── _activate()
    └──
_activate()
    ├── CheckpointManager.activate(global_position)
    ├── _visual.color = COLOR_ACTIVE (أصفر)
    └── activated.emit()
```

### إعادة الظهور بعد الموت
```
Player health = 0
    ↓
Player._on_player_died()
    ├── _is_dead = true
    ├── velocity = Vector2.ZERO
    ├── تشغيل أنيماشن الموت
    ├── انتظار 1 ثانية
    │
    ├── if CheckpointManager.has_checkpoint():
    │   ├── global_position = CheckpointManager.get_respawn_position()
    │   ├── health.reset()  ← health = max_health
    │   └── _is_dead = false
    │
    └── else:
        └── get_tree().reload_current_scene()
```

## ملاحظات

- `CheckpointManager` هو **Autoload** — متاح من أي مكان في المشروع.
- `Checkpoint` يتحقق من أن اللاعب لم يمر على نفس النقطة مسبقاً (يقارن المواضع).
- لا يوجد حد أقصى لعدد نقاط التفتيش في المستوى.
- النظام الحالي لا يحفظ نقاط التفتيش عبر جلسات اللعبة (يُعاد تعيينها عند بدء اللعبة).
- `CheckpointManager` لديه إشارة `checkpoint_activated` جاهزة للاستخدام المستقبلي (مثل تشغيل تأثيرات أو حفظ اللعبة تلقائياً).
