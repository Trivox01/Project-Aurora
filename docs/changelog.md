# سجل الإصدارات (Changelog)

## القالب

```
## [الإصدار] - التاريخ

### Added (إضافات جديدة)
- ...

### Changed (تغييرات)
- ...

### Fixed (إصلاحات)
- ...

### Removed (إزالات)
- ...
```

---

## v0.1 — القالب الأساسي
**التاريخ**: غير محدد

### Added
- مشروع Godot 4.7 مع إعدادات أساسية
- Scene Tree: Game ← Level ← Player
- Autoloads: Music، GameManager، CheckpointManager
- game.gd مع دوال UI الأساسية
- game_singleplayer.tscn
- game_splitscreen.gd + game_splitscreen.tscn
- project.godot مع إعدادات الفيزياء والطبقات

---

## v0.2 — حركة اللاعب
**التاريخ**: غير محدد

### Added
- Player.gd مع حركة كاملة
- Gun.gd مع إطلاق نار
- Bullet.gd (RigidBody2D)
- Camera2D مرفقة باللاعب
- أنيماشن: idle، run، jump، fall
- نظام القفز المزدوج
- Knockback عند الضرر
- صوت القفز وإطلاق النار

### Changed
- إعدادات الفيزياء: 120 tick/sec، جاذبية 2100

---

## v0.3 — الأعداء الأساسيون
**التاريخ**: غير محدد

### Added
- BaseEnemy.gd — فئة أساسية للأعداء
- Enemy.gd — عدو أرضي مع كشف الحواف
- FlyingEnemy.gd — عدو طائر مع مطاردة
- ShooterEnemy.gd — عدو رامٍ
- EnemyBullet.gd — رصاصة العدو
- LootDrop.gd — نظام توزيع الغنائم
- level.gd مع حدود الكاميرا
- مستوى متكامل مع TileMapLayer

---

## v0.4 — القتال ونظام الصحة
**التاريخ**: غير محدد

### Added
- HealthComponent.gd — نظام صحة قابل لإعادة الاستخدام
- HurtBox في Player للكشف عن التصادم مع الأعداء
- إشارات: health_changed، damage_taken، healed، died

---

## v0.5 — نقاط التفتيش والحفظ
**التاريخ**: غير محدد

### Added
- checkpoint.gd + checkpoint.tscn
- checkpoint_manager.gd (Autoload)
- save_manager.gd (RefCounted)
- test_save.gd — اختبارات الحفظ

---

## v0.6 — واجهات المستخدم
**التاريخ**: غير محدد

### Added
- health_ui.gd + health_ui.tscn (شريط صحة)
- coins_ui.gd + coins_ui.tscn (عداد عملات)
- pause_menu.gd (قائمة إيقاف مؤقت)
- coins_counter.gd (عداد عملات في القائمة)
- ثيم وخط Kenney Mini Square
- أزرار لمس للأجهزة المحمولة (صور فقط)

### Changed
- تحسين رسوم القائمة المتحركة (Fade in/out)

---

## v0.7 — النظام الوثائقي
**التاريخ**: 2026-07-22

### Added
- AGENTS.md — قواعد عمل وكلاء AI
- PROJECT_CONTEXT.md — وصف المشروع الكامل
- DEVELOPMENT_RULES.md — دليل التطوير
- docs/ — مجلد توثيق منظم
- prompts/ — مجلد أوامر جاهزة
- 14 ملف توثيق في docs/
- 11 ملف Prompt في prompts/

---

## الإصدارات القادمة

### v0.7 — تحسين القتال ⬜
- تدمير الرصاصة بعد إصابة العدو
- إصلاح تكرار _find_player()
- تأثيرات بصرية للضرب

### v0.8 — Mini Boss ⬜
- عدو Boss متكامل
- مراحل قتال

### v0.9 — نظام XP ⬜
- خبرة ومستويات

### v1.0 — Inventory ⬜
- مخزون وعناصر
