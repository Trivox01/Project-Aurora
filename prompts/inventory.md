# إضافة نظام المخزون (Inventory)

## الهدف
إنشاء نظام مخزون (Inventory) للعناصر القابلة للجمع.

## الممنوع
- ❌ لا تحذف `LootDrop` — طوّره بدلاً من ذلك
- ❌ لا تغير `Player.gd` أو `GameManager.gd`
- ❌ لا تنشئ نظام Health جديد — استخدم `HealthComponent`

## خطوات التنفيذ
1. اقرأ `docs/loot_system.md` و `docs/combat_system.md`
2. أنشئ `Inventory.gd` في جذر المشروع (أو مجلد جديد `inventory/`)
3. أضف:
   - `items: Array[InventoryItem]`
   - `add_item(item)`, `remove_item(item)`, `has_item(item)`
   - `use_item(item)` — يطبق تأثير العنصر
4. أضف Resource للعناصر:
   - `InventoryItem.gd` (extends Resource)
   - `name`, `description`, `icon`, `effect_type`, `effect_value`
5. اربط `Inventory` بـ `GameManager` عبر Signals
6. أضف واجهة UI للمخزون
7. اجعل `HealthPickup` و `RareItem` يعملان مع النظام الجديد

## الاختبارات
- [ ] `godot --headless --quit`
- [ ] إضافة عناصر
- [ ] إزالة عناصر
- [ ] استخدام العناصر
- [ ] واجهة المخزون

## Git
```bash
git add inventory/ items/ ui/
git commit -m "[جديد]: إضافة نظام المخزون"
```

## التقرير النهائي
1. الملفات الجديدة
2. بنية النظام
3. كيف يتكامل مع الأنظمة الموجودة
4. نتائج الاختبارات
