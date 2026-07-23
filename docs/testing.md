# دليل الاختبارات (Testing Guide)

## أنواع الاختبارات

### 1. اختبار Godot Headless
التحقق الأساسي من أن المشروع لا يحتوي على أخطاء في السكريبتات أو المشاهد.

```bash
godot --headless --quit
```

**ماذا يختبر**: تحميل جميع السكريبتات والمشاهد، التحقق من عدم وجود syntax errors أو مراجع مكسورة.

### 2. اختبار الحفظ (Save Test)
اختبار `SaveManager` بشكل مستقل.

```bash
godot --headless --script test_save.gd --quit
```

**ماذا يختبر**:
- حفظ البيانات إلى ملف
- تحميل البيانات من الملف
- التحقق من وجود الملف
- حذف الملف

## كيفية تشغيل الاختبارات

### Windows (CMD)
```cmd
"C:\Path\To\Godot_v4.7-stable_win64.exe" --headless --quit
"C:\Path\To\Godot_v4.7-stable_win64.exe" --headless --script test_save.gd --quit
```

### Windows (PowerShell)
```powershell
& "C:\Path\To\Godot_v4.7-stable_win64.exe" --headless --quit
& "C:\Path\To\Godot_v4.7-stable_win64.exe" --headless --script test_save.gd --quit
```

### Linux / macOS
```bash
./Godot_v4.7-stable_linux.x86_64 --headless --quit
./Godot_v4.7-stable_linux.x86_64 --headless --script test_save.gd --quit
```

## كيفية إضافة اختبار جديد

### هيكل ملف الاختبار
```gdscript
extends SceneTree

func _init() -> void:
    # 1. تهيئة
    print("=== اختبار: اسم النظام ===")

    # 2. تحميل السكريبت
    var script = preload("res://path/to/script.gd")

    # 3. إنشاء كائن الاختبار
    var instance = script.new()

    # 4. تنفيذ الاختبارات
    var result = instance.some_method()
    assert(result == expected_value, "الرسالة: توقع X لكن حصل Y")

    # 5. تنظيف
    instance.queue_free()

    print("=== الاختبار passed! ===")
    quit()
```

### أفضل الممارسات
1. استخدم `assert()` للتحقق — التوقف عند أول فشل يسهل التصحيح
2. استخدم `print()` لتوضيح كل خطوة
3. اختبر دالة واحدة لكل اختبار
4. نظف الموارد بعد الاختبار (`queue_free` للعقد)
5. اختبر الحالات الطبيعية والحالات الحدية

### مثال: اختبار HealthComponent
```gdscript
extends SceneTree

func _init() -> void:
    print("=== اختبار HealthComponent ===")

    var health = preload("res://health_component.gd").new()
    health.max_health = 5
    add_child(health)

    # اختبار القيم الابتدائية
    assert(health.current_health == 5, "current_health should be 5")
    assert(health.is_alive() == true, "is_alive should be true")

    # اختبار الضرر
    health.take_damage(2)
    assert(health.current_health == 3, "current_health should be 3")

    # اختبار الموت
    health.take_damage(3)
    assert(health.is_dead == true, "is_dead should be true")

    # اختبار عدم الضرر بعد الموت
    health.take_damage(1)
    assert(health.current_health == 0, "current_health should remain 0")

    # اختبار إعادة التعيين
    health.reset()
    assert(health.current_health == 5, "current_health should reset to 5")
    assert(health.is_dead == false, "is_dead should reset to false")

    health.queue_free()
    print("=== جميع اختبارات HealthComponent passed! ===")
    quit()
```

## أوامر الاختبار السريعة

| الاختبار | الأمر |
|----------|-------|
| أساسي (تحميل المشروع) | `godot --headless --quit` |
| اختبار الحفظ | `godot --headless --script test_save.gd --quit` |
| اختبار مخصص | `godot --headless --script path/to/test.gd --quit` |

## استراتيجية الاختبار

### قبل كل Commit
1. تشغيل `godot --headless --quit`
2. تشغيل `godot --headless --script test_save.gd --quit`
3. فحص Warnings في Godot Editor

### قبل كل Release
1. جميع الاختبارات أعلاه
2. اختبار يدوي لكل نظام
3. فحص الأداء
4. فحص مراجع الملفات

### لأنظمة جديدة
- أضف ملف اختبار لكل نظام جديد
- اختبر:
  - القيم الافتراضية
  - الحالات الطبيعية
  - الحالات الحدية
  - الأخطاء المتوقعة
