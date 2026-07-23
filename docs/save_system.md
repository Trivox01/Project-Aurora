# نظام الحفظ (Save System)

## نظرة عامة

نظام الحفظ بسيط ويعتمد على ملف JSON. جميع دوال `SaveManager` هي **static**، لذا لا حاجة لإنشاء instance.

## SaveManager

**الملف**: `save_manager.gd`
**الفئة**: `SaveManager` ← `RefCounted`

**مسار الحفظ**: `user://save.dat`

### الدوال

```gdscript
static func save_game(data: Dictionary) -> bool
static func load_game() -> Dictionary
static func has_save() -> bool
static func delete_save() -> void
```

| الدالة | الإرجاع | الوصف |
|--------|---------|-------|
| `save_game(data)` | `bool` | يحفظ Dictionary إلى ملف JSON. يعيد `true` عند النجاح. |
| `load_game()` | `Dictionary` | يقرأ ملف JSON ويعيد Dictionary. يعيد `{}` عند الفشل. |
| `has_save()` | `bool` | يتحقق من وجود ملف الحفظ. |
| `delete_save()` | `void` | يحذف ملف الحفظ إذا كان موجوداً. |

### التخزين

البيانات تُحفظ بصيغة JSON مع تنسيق (tabs):
```json
{
    "coins": 50,
    "score": 1200,
    "death_count": 3,
    "current_level": 2
}
```

### معالجة الأخطاء

| المشكلة | المعالجة |
|---------|----------|
| فشل فتح الملف للكتابة | `printerr()` وإعادة `false` |
| فشل فتح الملف للقراءة | `printerr()` وإعادة `{}` |
| خطأ في تحليل JSON | `printerr()` وإعادة `{}` |
| صيغة بيانات غير صحيحة | `printerr()` وإعادة `{}` |
| الملف غير موجود | `load_game()` تعيد `{}` |

## استهلاك SaveManager

### اختبار الحفظ
**الملف**: `test_save.gd`

هذا ملف يمتد من `SceneTree` وهو مخصص للاختبار فقط. يشغّل عبر:
```bash
godot --headless --script test_save.gd --quit
```

**خطوات الاختبار**:
1. إنشاء بيانات اختبارية (coins=50, score=1200, death_count=3, current_level=2)
2. حفظ البيانات
3. التحقق من وجود ملف الحفظ
4. تحميل البيانات والتحقق من تطابق القيم
5. حذف ملف الحفظ
6. التحقق من عدم وجود الملف بعد الحذف

**ملاحظة**: الاختبارات الحالية تجرى على `SaveManager` فقط. لا يوجد اختبار لتكامل الحفظ مع `GameManager` أو أنظمة اللعبة الأخرى.

## ملاحظات فنية

- `SaveManager` هو `RefCounted` — يتم إدارته تلقائياً بواسطة Godot ولا يحتاج `add_child()`.
- جميع دوال `SaveManager` static — يمكن استخدامها من أي مكان:
  ```gdscript
  SaveManager.save_game({"coins": GameManager.coins})
  ```
- النظام الحالي لا يحفظ `CheckpointManager` أو حالة الأعداء. هذا مجال للتوسعة.
- `GameManager` لديه `coins`, `score`, `current_level`, `death_count`, `enemies_killed` — كلها قابلة للحفظ.
