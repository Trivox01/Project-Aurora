# نظام واجهات المستخدم (UI System)

## نظرة عامة

واجهات المستخدم مقسمة إلى قسمين: **HUD** داخل اللعبة و **GUI** للقوائم.

## مكونات HUD

### 1. HealthUI (شريط الصحة)
**الملف**: `ui/health_ui.tscn` + `ui/health_ui.gd`
**الفئة**: `HealthUI` ← `CanvasLayer`

| العقدة | النوع |
|--------|-------|
| `MarginContainer/ProgressBar` | ProgressBar |
| `MarginContainer/Label` | Label |

**السلوك**:
- يُنشأ من `Game._ready()` عبر `preload("res://ui/health_ui.tscn")`
- يستقبل مرجع `HealthComponent` عبر `setup(health_node)`
- يرتبط بإشارة `health_changed` لتحديث الشريط
- يعرض النص: `5 / 5`

**الدوال**:
| الدالة | الوصف |
|--------|-------|
| `setup(health_node)` | يربط `health_changed` ويحدث العرض |
| `_update_display()` | يقرأ `current_health` و `max_health` ويحدث `ProgressBar` و `Label` |

### 2. CoinsUI (عداد العملات)
**الملف**: `ui/coins_ui.tscn` + `ui/coins_ui.gd`
**الفئة**: `CoinsUI` ← `CanvasLayer`

| العقدة | النوع |
|--------|-------|
| `MarginContainer/HBoxContainer/Label` | Label |

**السلوك**:
- يُنشأ من `Game._ready()`
- يرتبط بإشارة `GameManager.coins_changed`
- يعرض العدد الحالي من العملات

**الدوال**:
| الدالة | الوصف |
|--------|-------|
| `_on_coins_changed(new_amount)` | يحدث الـ Label |

## مكونات GUI (القوائم)

### 3. PauseMenu (قائمة الإيقاف)
**الملف**: `gui/pause_menu.tscn` + `gui/pause_menu.gd`
**الفئة**: `PauseMenu` ← `Control`

| الخاصية | القيمة الافتراضية |
|---------|------------------|
| `fade_in_duration` | 0.3 ثانية |
| `fade_out_duration` | 0.2 ثانية |

**الأزرار**:
| الزر | الإجراء |
|------|---------|
| Resume | إغلاق القائمة واستئناف اللعبة |
| Singleplayer | العودة إلى `game_singleplayer.tscn` |
| Splitscreen | الانتقال إلى `game_splitscreen.tscn` |
| Quit | إنهاء اللعبة |

**السلوك**:
- تُفتح عند ضغط `toggle_pause` (Escape / Start)
- رسوم متحركة:
  - **فتح**: fade in مع توسع الـ `CenterContainer` من الأسفل
  - **إغلاق**: fade out مع تقلص الـ `CenterContainer` للأسفل
- عند الفتح: `resume_button.grab_focus()`

### 4. CoinsCounter (عداد العملات في القائمة)
**الملف**: `gui/coins_counter.tscn` + `gui/coins_counter.gd`
**الفئة**: `CoinsCounter` ← `Panel`

**السلوك**:
- يظهر ضمن `PauseMenu`
- يرتبط بإشارة `Player.coin_collected`
- يعرض عدد العملات المجمعة في الجلسة الحالية

### المشاهد الإضافية

| المشهد | الوصف |
|--------|-------|
| `pause_menu_singleplayer.tscn` | قائمة إيقاف للاعب واحد |
| `pause_menu_splitscreen.tscn` | قائمة إيقاف للشاشة المقسمة |

### الثيم

**الملف**: `gui/theme.tres`
**الخط**: `gui/kenney_mini_square.tff` مع Kenney Mini Square

## أزرار اللمس (Touch Controls)

في `gui/`:
| الملف | الوظيفة |
|-------|---------|
| `touch_button_fire.webp` | زر إطلاق النار |
| `touch_button_jump.webp` | زر القفز |
| `touch_button_left.webp` | زر التحرك لليسار |
| `touch_button_right.webp` | زر التحرك لليمين |

**ملاحظة**: هذه الأزرار موجودة كصور فقط — لم يتم تضمينها في مشاهد اللعبة الحالية. مخصصة للإصدارات المحمولة المستقبلية.

## تدفق الإنشاء (Creation Flow)

```
Game._ready()
    ├── _setup_health_ui()
    │   ├── preload("res://ui/health_ui.tscn")
    │   ├── instantiate()
    │   ├── add_child()
    │   └── find Player → health_ui.setup(player.health)
    │
    └── _setup_coins_ui()
        ├── preload("res://ui/coins_ui.tscn")
        ├── instantiate()
        ├── add_child()
        └── ← GameManager.coins_changed (في _ready من CoinsUI)
```

## توسعات مستقبلية

- إضافة تأثيرات انتقالية عند تغيير الصحة (مثل وميض)
- إضافة عداد score إلى HUD
- إضافة شاشة Game Over
- إضافة شاشة إعدادات
- تفعيل أزرار اللمس للأجهزة المحمولة
