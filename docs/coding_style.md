# دليل أسلوب الكتابة (Coding Style)

## المسافات والتهيئة

- استخدم **Tabs** للمسافات البادئة (لا مسافات Spaces)
- سطر جديد بنمط LF (`\n`)
- لا تترك مسافات زائدة في نهاية السطور
- أقصى طول للسطر: **120 حرفاً**

## تنسيق GDScript

```gdscript
extends Node
class_name ExampleClass

signal example_signal(value: int)

@export var exported_var: int = 10

var _private_var: String = ""

@onready var child_node := $ChildNode as Node


func _ready() -> void:
    _setup()


func _setup() -> void:
    pass


func public_method(param: int) -> bool:
    return param > 0


func _private_helper() -> void:
    pass


func _on_signal_handler(value: int) -> void:
    pass
```

## ترتيب الدوال داخل الملف

1. `class_name` و `extends`
2. `signal` declarations
3. `enum` declarations
4. `const` definitions
5. `@export` variables
6. `static` variables
7. متغيرات عامة
8. متغيرات خاصة (بادئة `_`)
9. `@onready` variables
10. `_init()` (إن وجد)
11. `_ready()`
12. `_enter_tree()` / `_exit_tree()`
13. `_process(delta)` / `_physics_process(delta)`
14. `_input(event)` / `_unhandled_input(event)`
15. دوال عامة
16. دوال خاصة (بادئة `_`)
17. Callbacks و Signal handlers

## المتغيرات

- استخدم `@export` للمتغيرات التي تحتاج تعديلاً من المحرر
- استخدم `@onready` لربط العقد (لا تستخدم `get_node()` مباشرة)
- حدد النوع (`: int`، `: String`، `: Node`) لكل متغير
- استخدم `_` prefix للمتغيرات الخاصة
- استخدم `const` بدلاً من `var` للثوابت

## الدوال

- حدد نوع الإرجاع دائماً (`func foo() -> void`)
- اجعل الدوال قصيرة — كل دالة تؤدي مهمة واحدة
- استخدم أسماء وصفية للدوال
- فضّل الدوال `static` إذا كانت لا تعتمد على حالة الكائن

## الإشارات (Signals)

- استخدم الأسلوب الحديث: `signal_name.connect(_on_signal_name)`
- اسم دالة المعالجة: `_on_<signal_name>` أو `_on_<node>_<signal_name>`
- لا تستخدم الأسلوب القديم: `connect("signal_name", self, "_on_signal_name")`
- عرّف الإشارات في أعلى الملف بعد `class_name` و `extends`

## أفضل ممارسات Godot

### إدارة المشاهد
- استخدم `PackedScene` و `preload()` للمشاهد المستخدمة بكثرة
- استخدم `@onready` لربط العقد بدلاً من `get_node()`
- استخدم `unique_name` (`%NodeName`) للعقد المهمة
- حافظ على `scene tree` ضحلاً (shallow) قدر الإمكان

### الأداء
- استخدم `@warning_ignore` بحذر وفقط للمشاكل المعروفة
- تجنب إنشاء عقد كثيرة في `_process()`
- استخدم `Object pooling` إذا كنت تنشئ وتدمر عقداً بكثرة
- استخدم `set_process(false)` و `set_physics_process(false)` للعقد غير النشطة

### التصميم
- فضّل **Composition** على الوراثة العميقة
- استخدم Signals للتواصل بين الأنظمة المنفصلة
- استخدم Autoload للمديرين العالميين (GameManager، CheckpointManager)
- اجعل المكونات قابلة لإعادة الاستخدام (مثل `HealthComponent`)

### GDScript
- استخدم `is_instance_valid()` قبل التعامل مع عقد قد تكون محذوفة
- استخدم `@export var` بدلاً من الترميز الثابت للقيم
- استخدم النوع المناسب (`int`، `float`، `String`، `NodePath`، `PackedScene`)
- استخدم `move_toward()` للحركة السلسة بدلاً من التعيين المباشر
- استخدم `is_zero_approx()` للمقارنات مع الصفر

## تسمية الملفات

| النوع | الصيغة | مثال |
|-------|--------|------|
| السكريبتات | `snake_case.gd` | `health_component.gd` |
| المشاهد | `snake_case.tscn` | `player.tscn` |
| الموارد | `snake_case.tres` | `theme.tres` |
| الصور | `snake_case.webp` | `robot.webp` |
| الأصوات | `snake_case.wav` أو `snake_case.ogg` | `jump.wav`, `music.ogg` |

## تنسيق مشاهد Godot

- استخدم `format=3` للمشاهد الجديدة (Godot 4.x)
- استخدم `uid` لكل مشهد وموارد
- لا تعدل ملفات `.tscn` و `.tres` يدوياً إلا للضرورة

## الحفاظ على التوافق

1. **لا تحذف** دوال أو متغيرات أو إشارات موجودة
2. **لا تغير** توقيع الدوال (`function signature`)
3. **لا تغير** `class_name` لأي عقدة موجودة
4. **لا تحذف** عقداً من المشاهد الموجودة (يمكنك إضافة جديدة)
5. **لا تغير** `uid` لأي ملف موجود
6. **لا تحذف** ملفات موارد (صور، أصوات، خطوط)
7. عند إضافة شيء جديد: استخدم `@export` مع قيمة افتراضية تحافظ على السلوك القديم
8. أضف إشارات جديدة ولا تمس القديمة

## معايير الجودة

- تأكد من أن الكود يعمل قبل رفع الـ commit
- لا تترك `print()` للتصحيح في الكود النهائي
- لا تترك تعليقات في الكود ما لم يكن مطلوباً صراحةً
- حافظ على ترتيب الدوال المذكور أعلاه
