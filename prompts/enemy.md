# إضافة عدو جديد (New Enemy)

## الهدف
إضافة عدو جديد إلى اللعبة باتباع بنية `BaseEnemy`.

## الممنوع
- ❌ لا تنشئ `HealthComponent` جديداً — استخدم الموجود في `BaseEnemy`
- ❌ لا تنشئ نظام `LootDrop` جديد
- ❌ لا تعدل أي ملف برمجي أو مشهد خارج نطاق العدو الجديد
- ❌ لا تكرر دالتي `_find_player()` و `_find_player_recursive()` — موجودتان في `BaseEnemy`

## خطوات التنفيذ
1. اقرأ `docs/enemy_system.md` و `enemy/base_enemy.gd` لفهم البنية
2. أنشئ ملف سكريبت جديد في `enemy/`:
   - `class_name NewEnemy`
   - `extends "res://enemy/base_enemy.gd"`
3. أضف المتغيرات:
   - `@export` للقيم القابلة للتعديل
   - `enum State` للحالات إن وجدت
4. تجاوز `_ready()`:
   - اضبط `max_health` و `invulnerability_duration`
   - استدع `super()`
5. أضف سلوك العدو في `_physics_process(delta)`
6. تجاوز `_on_death()` إذا لزم الأمر
7. أنشئ مشهد `tscn`:
   - عقدة جذر: `CharacterBody2D` مع السكريبت
   - `CollisionShape2D` و `Sprite2D`
   - `AnimationPlayer` إن لزم
   - `RayCast2D` للمنصات والحواف إن لزم
8. أضف العدو إلى `level.tscn` في عقدة `Enemies`

## الاختبارات
- [ ] `godot --headless --quit` — لا أخطاء في السكريبت
- [ ] اختبار يدوي: العدو يظهر في المستوى
- [ ] اختبار يدوي: العدو يتصرف كما هو متوقع
- [ ] اختبار يدوي: العدو يموت ويسقط غنائم
- [ ] اختبار يدوي: العدو يسبب ضرراً للاعب

## Git
```bash
git add enemy/new_enemy.gd enemy/new_enemy.tscn
git commit -m "[جديد]: إضافة عدو [الاسم]"
```

## التقرير النهائي
1. الملفات الجديدة
2. الملفات المعدلة
3. ملخص سلوك العدو
4. نتائج الاختبارات
5. أي ملاحظات
