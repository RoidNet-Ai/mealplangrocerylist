#!/usr/bin/env python3
"""The store set's copy, in one place a gate can read.

Every word drawn into the frames lives here: the ten Play slots per locale, the
header, the search banner and the feature graphic. store/make_store_images.py
imports this file and draws from it, so the pixels and this text cannot drift
apart - and price_gate.py can read the copy without a render.

Converted from module-level EN/AR lists inside the composer on 2026-12-25. The
re-render after the move wrote all 62 frames byte-identically, which is what
says the move changed no pixel.

Arabic strings are the shipped ones, including the Arabic-Indic digits; do not
transliterate them to ASCII. A line is a list of (text, accent) spans, so an
accent can colour one part of a line rather than a whole line.
"""

CONFIG = {'brand': {'en': ('MEAL PLAN & GROCERY LIST',
                  "Plan the week's dinners. Shop one list.",
                  ['105 recipes', '4 dinners a week', 'Offline']),
           'ar': ('خطة الوجبات وقائمة التسوق',
                  'خطّط عشاء الأسبوع، وتسوّق بقائمة واحدة',
                  ['١٠٥ وصفة', '٤ عشاءات أسبوعيًا', 'دون إنترنت'])},
 'header_title': {'en': ['Meal Plan &', 'Grocery List'],
                  'ar': ['خطة الوجبات', 'وقائمة التسوق']},
 'search_title': {'en': 'Dinner planned. List ready.',
                  'ar': 'العشاء مخطّط… والقائمة جاهزة'},
 'search': {'en': '105 recipes · one list · works offline',
            'ar': '١٠٥ وصفة · قائمة واحدة · يعمل دون إنترنت'},
 'feature_title': {'en': ['Meal Plan &', 'Grocery List'],
                   'ar': ['خطة الوجبات', 'وقائمة التسوق']},
 'feature': {'en': '105 recipes · one list · offline',
             'ar': '١٠٥ وصفة · قائمة واحدة · دون إنترنت'},
 'feature_sub': {'en': '105 recipes · one list · offline',
                 'ar': '١٠٥ وصفة · قائمة واحدة · دون إنترنت'},
 'frames': {'en': [{'lines': [[['Your whole week', False]],
                              [['of dinners, planned', False]]],
                    'sub': '105 recipes, each with its cost'},
                   {'lines': [[['Dinners sized', False]], [['for your family', False]]],
                    'sub': 'Servings and times at a glance'},
                   {'lines': [[['One grocery list', False]],
                              [['for the whole week', False]]],
                    'sub': 'Grouped by aisle, pantry first'},
                   {'lines': [[['Shop only', False]], [["what's missing", False]]],
                    'sub': 'Pantry packs check what you have'},
                   {'lines': [[['Your plans stay', False]], [['on your phone', False]]],
                    'sub': 'The last 10 weeks, saved on-device'},
                   {'lines': [[['Quantities scale', False]], [['to your table', False]]],
                    'sub': 'Every amount follows your headcount'},
                   {'lines': [[['Chicken, fish or', False]],
                              [['vegetarian — your call', False]]],
                    'sub': 'Cook once, eat twice if you like'},
                   {'lines': [[['105 recipes.', False]], [['Every one costed.', False]]],
                    'sub': 'Works fully offline'},
                   {'lines': [[["Don't like it?", False]], [['Shuffle it.', False]]],
                    'sub': 'Swap any dinner in one tap'},
                   {'lines': [[['Share the list', False]], [['in one tap', False]]],
                    'sub': 'Copy it or send it to the shopper'}],
            'ar': [{'lines': [[['عشاء أسبوعك', False]], [['مخطّط بالكامل', False]]],
                    'sub': '١٠٥ وصفة، كل واحدة بتكلفتها'},
                   {'lines': [[['وجبات على مقاس', False]], [['عائلتك', False]]],
                    'sub': 'الحصص والأوقات بنظرة واحدة'},
                   {'lines': [[['قائمة تسوّق واحدة', False]], [['للأسبوع كله', False]]],
                    'sub': 'مرتّبة حسب القسم، والمؤونة أولًا'},
                   {'lines': [[['يعمل دون إنترنت', False]], [['بالكامل', False]]],
                    'sub': 'خططك محفوظة على جهازك'},
                   {'lines': [[['١٠٥ وصفة', False]], [['جاهزة لأسبوعك', False]]],
                    'sub': 'مصنّفة حسب النوع والوقت'},
                   {'lines': [[['الكميات على عدد', False]], [['أفراد عائلتك', False]]],
                    'sub': 'كل مقدار يتبع عدد الأشخاص'},
                   {'lines': [[['دجاج، سمك، أو نباتي', False]], [['— اختيارك أنت', False]]],
                    'sub': 'اطبخ مرة وكُل مرتين إن أردت'},
                   {'lines': [[['عربي وإنجليزي', False]], [['في تطبيق واحد', False]]],
                    'sub': 'بدّل اللغة في أي وقت'},
                   {'lines': [[['ما عجبتك الوجبة؟', False]], [['بدّلها', False]]],
                    'sub': 'استبدل أي عشاء بضغطة واحدة'},
                   {'lines': [[['شارك القائمة', False]], [['بضغطة واحدة', False]]],
                    'sub': 'انسخها أو أرسلها لمن يتسوّق'}]}}
