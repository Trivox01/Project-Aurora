# نظام الغنائم (Loot System)

## نظرة عامة

نظام الغنائم مسؤول عن إسقاط العناصر عند موت الأعداء. يستخدم آلية عشوائية بسيطة لتحديد العنصر المسقط.

## LootDrop

**الملف**: `loot_drop.gd`
**الفئة**: `LootDrop` ← `Node`

فئة **static** بالكامل — لا تحتاج إلى instantiation. جميع الدوال تُستدعى مباشرة:

```gdscript
LootDrop.spawn(position, parent)
```

### آلية التوزيع

```gdscript
const COIN_1_CHANCE := 70    # 70%
const COIN_2_CHANCE := 20    # 20%
const HEALTH_CHANCE := 8     # 8%
# النسبة المتبقية 2% → rare_item
```

| النتيجة | الاحتمال | العنصر |
|---------|----------|--------|
| قطعة نقدية واحدة | 70% | `res://level/coin.tscn` (value=1) |
| قطعتان نقديتان | 20% | `res://level/coin.tscn` (value=2) |
| عنصر شفاء | 8% | `res://items/health_pickup.tscn` |
| عنصر نادر | 2% | `res://items/rare_item.tscn` |

### المشاهد المسقطة

#### Coin (قطعة نقدية)
**الملف**: `level/coin.tscn`
**السكريبت**: `level/coin.gd`
**الفئة**: `Coin` ← `Area2D`

| الخاصية | الوصف |
|---------|-------|
| `value` | قيمة العملة (قابلة للتصدير) |

**السلوك**:
- عند لمس اللاعب: تشغيل `picked` أنيماشن
- إرسال `coin_collected` signal (للاعب)
- استدعاء `GameManager.add_coins(value)`

#### HealthPickup (عنصر شفاء)
**الملف**: `items/health_pickup.tscn`

**الوصف**:
- `Area2D` مع `CircleShape2D`
- يُظهر علامة "+" خضراء
- **ملاحظة**: لا يوجد سكريبت مخصص — يحتاج إلى سكريبت ليعمل (لم يتم تنفيذه بعد)

#### RareItem (عنصر نادر)
**الملف**: `items/rare_item.tscn`

**الوصف**:
- `Area2D` مع `CircleShape2D`
- يُظهر علامة "*" ذهبية
- **ملاحظة**: لا يوجد سكريبت مخصص — يحتاج إلى سكريبت ليعمل (لم يتم تنفيذه بعد)

## كيفية إضافة عنصر جديد إلى LootDrop

1. أنشئ المشهد في `items/` (Area2D مع CollisionShape2D)
2. اربط سكريبتاً أو استخدم سكريبتاً موجوداً
3. أضف منطق الالتقاط في إشارة `body_entered`
4. أضف الثابت والمشهد في `loot_drop.gd`:
   ```gdscript
   const MY_ITEM_SCENE = preload("res://items/my_item.tscn")
   const MY_ITEM_CHANCE := 5
   ```
5. عدّل `spawn()` لإضافة الاحتمال الجديد

## استدعاء LootDrop

يُستدعى `LootDrop.spawn()` من `BaseEnemy._on_base_health_depleted()`:

```gdscript
func _on_base_health_depleted() -> void:
    if enable_loot:
        _do_loot_drop()
    died.emit()
    _on_death()

func _do_loot_drop() -> void:
    _LootDrop.spawn(global_position, get_parent())
```

يمكن تعطيل إسقاط الغنائم لأي عدو عبر `@export var enable_loot: bool = true`.

## ملاحظات

- عنصري `HealthPickup` و `RareItem` ليس لهما سكريبتات بعد — هما مجرد مشاهد جاهزة للاستخدام المستقبلي.
- العملات تستخدم سكريبت `Coin` الموجود في `level/coin.gd`.
- `LootDrop` يضع العناصر في `get_parent()` للعدو (عادةً عقدة `Enemies` في المستوى).
