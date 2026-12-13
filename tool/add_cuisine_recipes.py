import json, re, sys

RECIPES = 'assets/data/recipes_all.json'
INGREDIENTS = 'assets/data/ingredients.json'

NEW_INGREDIENTS = {
    'pasta_small': {'aisle': 'pantry', 'en': 'small elbow pasta', 'ar': 'مكرونة صغيرة'},
    'vinegar': {'aisle': 'pantry', 'en': 'vinegar', 'ar': 'خل'},
    'green_olives': {'aisle': 'pantry', 'en': 'green olives', 'ar': 'زيتون أخضر'},
    'couscous': {'aisle': 'pantry', 'en': 'couscous', 'ar': 'كسكس'},
    'fava_beans_dry': {'aisle': 'pantry', 'en': 'dried fava beans', 'ar': 'فول ناشف'},
    'fenugreek': {'aisle': 'spices', 'en': 'fenugreek', 'ar': 'حلبة'},
}

def R(**kw):
    return kw

RECIPES_NEW = [
    R(
        id='koshari',
        name={'en': 'Egyptian koshari', 'ar': 'كشري مصري'},
        desc={
            'en': 'Rice, lentils and small pasta under a spiced tomato sauce, with crisp onions on top.',
            'ar': 'أرز وعدس ومكرونة صغيرة تحت صلصة طماطم متبّلة، يعلوها بصل مقرمش.',
        },
        cuisine='egyptian',
        tags=['vegetarian', 'rice', 'legumes', 'budget', 'batch'],
        baseServings=6, covers=2, prepMin=20, cookMin=40, difficulty='medium',
        ingredients=[
            {'id': 'short_rice', 'qty': 300, 'unit': 'g'},
            {'id': 'lentils_brown', 'qty': 250, 'unit': 'g'},
            {'id': 'pasta_small', 'qty': 250, 'unit': 'g'},
            {'id': 'chickpeas_can', 'qty': 400, 'unit': 'g'},
            {'id': 'canned_tomatoes', 'qty': 400, 'unit': 'g'},
            {'id': 'onion', 'qty': 3, 'unit': 'piece'},
            {'id': 'garlic', 'qty': 5, 'unit': 'clove'},
            {'id': 'cumin', 'qty': 2, 'unit': 'tsp'},
            {'id': 'chili', 'qty': 1, 'unit': 'piece'},
            {'id': 'vinegar', 'qty': 3, 'unit': 'tbsp'},
            {'id': 'vegetable_oil', 'qty': 150, 'unit': 'ml'},
            {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
        ],
        steps={
            'en': [
                'Rinse the lentils and boil them in plenty of water for 20 minutes, until soft but not falling apart. Drain, keeping the water.',
                'Cook the rice in salted water until just tender, and boil the small pasta separately in salted water. Drain both.',
                'Slice two onions into thin rings and fry them in the oil over medium heat for 12 minutes, until dark gold and crisp. Lift them onto paper and keep the oil.',
                'Chop the third onion and fry it in two spoons of the same oil, add the crushed garlic, cumin and chopped chili, and stir for a minute.',
                'Add the canned tomatoes, the vinegar and a ladle of the lentil water. Simmer 15 minutes, then season with salt. It should pour like a thin sauce.',
                'Layer the rice, lentils and pasta in a wide dish, spoon the sauce over and scatter the crisp onions and the drained chickpeas on top.',
            ],
            'ar': [
                'اغسل العدس واسلقه في ماء وفير ٢٠ دقيقة حتى يلين من دون أن يتفتت. صفّه واحفظ ماء السلق.',
                'اسلق الأرز في ماء مملح حتى ينضج قليلًا، واسلق المكرونة الصغيرة على حدة في ماء مملح. صفّ الاثنين.',
                'قطّع بصلة إلى حلقات رقيقة واقلها في الزيت على نار وسط ١٢ دقيقة حتى تصبح ذهبية غامقة ومقرمشة. ارفعها على ورق واترك الزيت في المقلاة.',
                'افرم البصلة الثالثة واقلها في ملعقتين من الزيت نفسه، ثم أضف الثوم المدقوق والكمون والفلفل الحار المفروم وحرّك دقيقة.',
                'أضف الطماطم المعلبة والخل ومغرفة من ماء العدس. اتركها تغلي ١٥ دقيقة ثم تبّلها بالملح. يجب أن تُسكب كصلصة خفيفة.',
                'رتّب الأرز والعدس والمكرونة في طبق واسع، اسكب الصلصة فوقها وانثر البصل المقرمش والحمّص المصفّى على الوجه.',
            ],
        },
        tips={
            'en': 'Fry the onions while everything else cooks; they are the only part that must be crisp at the moment of serving.',
            'ar': 'اقلي البصل بينما ينضج الباقي؛ فهو الجزء الوحيد الذي يجب أن يبقى مقرمشًا وقت التقديم.',
        },
        leftover={
            'en': 'Keeps two days. Reheat the base covered and add the onions fresh, or they go soft.',
            'ar': 'يبقى يومين. سخّن الأساس مغطى وأضف البصل طازجًا، وإلا لان.',
        },
        allergens=['gluten'],
        cookSafety={
            'en': 'When reheating, bring the rice and lentils to a rolling heat all the way through, not just at the edges.',
            'ar': 'عند التسخين، سخّن الأرز والعدس جيدًا من الداخل لا من الأطراف فقط.',
        },
    ),
    R(
        id='ful_medames',
        name={'en': 'Ful medames', 'ar': 'فول مدمس'},
        desc={
            'en': 'Slow-cooked fava beans mashed rough with garlic, cumin, lemon and olive oil.',
            'ar': 'فول مطبوخ على مهل، يُهرس خشنًا مع الثوم والكمون والليمون وزيت الزيتون.',
        },
        cuisine='egyptian',
        tags=['vegetarian', 'legumes', 'budget', 'breakfast'],
        baseServings=4, covers=1, prepMin=10, cookMin=50, difficulty='easy',
        ingredients=[
            {'id': 'fava_beans_dry', 'qty': 500, 'unit': 'g'},
            {'id': 'garlic', 'qty': 5, 'unit': 'clove'},
            {'id': 'lemon', 'qty': 2, 'unit': 'piece'},
            {'id': 'cumin', 'qty': 2, 'unit': 'tsp'},
            {'id': 'olive_oil', 'qty': 6, 'unit': 'tbsp'},
            {'id': 'tomato', 'qty': 2, 'unit': 'piece'},
            {'id': 'parsley', 'qty': 1, 'unit': 'bunch'},
            {'id': 'chili_flakes', 'qty': 1, 'unit': 'tsp'},
            {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
        ],
        steps={
            'en': [
                'Soak the beans overnight in cold water, then drain them.',
                'Boil them in fresh water with half the garlic for 45 minutes, until a bean crushes under a spoon. Skim the foam in the first minutes.',
                'Keep a cup of the cooking water. Mash the beans roughly with a fork, leaving some whole.',
                'Crush the rest of the garlic with the cumin and salt, and stir it in with the lemon juice and the kept water until it is loose enough to spoon.',
                'Taste for lemon and salt, then pour over the olive oil and scatter chopped tomato, parsley and chili flakes.',
            ],
            'ar': [
                'انقع الفول ليلة كاملة في ماء بارد ثم صفّه.',
                'اسلقه في ماء جديد مع نصف كمية الثوم ٤٥ دقيقة حتى يتهرّس حبة الفول تحت الملعقة. ارفع الرغوة في الدقائق الأولى.',
                'احفظ كوبًا من ماء السلق. اهرس الفول بالشوكة هرسًا خشنًا واترك بعض الحبات صحيحة.',
                'ادق باقي الثوم مع الكمون والملح، وأضفه مع عصير الليمون وماء السلق المحفوظ حتى يصبح سائلًا يُسكب بالملعقة.',
                'تذوّقه ليمونًا وملحًا، ثم اسكب زيت الزيتون وانثر الطماطم المفرومة والبقدونس والفلفل المجروش.',
            ],
        },
        tips={
            'en': 'Old dried beans take longer and never soften fully. If the water foams hard, they are fresh enough; if nothing happens, give them another twenty minutes.',
            'ar': 'الفول الناشف القديم يحتاج وقتًا أطول ولا يلين تمامًا. إن رغا الماء بقوة فهو طازج، وإن لم يحدث شيء فأعطه عشرين دقيقة أخرى.',
        },
        leftover={
            'en': 'Better the next day. Reheat with a splash of water and add the lemon again at the table.',
            'ar': 'أطيب في اليوم التالي. سخّنه مع قليل من الماء وأعد الليمون على المائدة.',
        },
        allergens=[],
        cookSafety={
            'en': 'Dried beans must be boiled, never only soaked: raw and undercooked beans carry a toxin that boiling destroys.',
            'ar': 'الفول الناشف يجب أن يُسلق ولا يُنقع وحده: الفول النيئ أو غير الناضج يحتوي مادة ضارة يبطلها السلق.',
        },
    ),
    R(
        id='menemen',
        name={'en': 'Menemen', 'ar': 'منمن بالطماطم والفلفل'},
        desc={
            'en': 'Eggs folded into soft peppers and tomatoes, cooked just long enough to set.',
            'ar': 'بيض يُطوى في فلفل وطماطم طريّة، ويُترك على النار حتى يتماسك قليلًا.',
        },
        cuisine='turkish',
        tags=['vegetarian', 'eggs', 'quick', 'budget'],
        baseServings=4, covers=1, prepMin=8, cookMin=15, difficulty='easy',
        ingredients=[
            {'id': 'eggs', 'qty': 6, 'unit': 'piece'},
            {'id': 'tomato', 'qty': 4, 'unit': 'piece'},
            {'id': 'bell_pepper', 'qty': 2, 'unit': 'piece'},
            {'id': 'butter', 'qty': 30, 'unit': 'g'},
            {'id': 'olive_oil', 'qty': 2, 'unit': 'tbsp'},
            {'id': 'chili_flakes', 'qty': 1, 'unit': 'tsp'},
            {'id': 'parsley', 'qty': 1, 'unit': 'bunch'},
            {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
        ],
        steps={
            'en': [
                'Dice the peppers and tomatoes small, keeping them apart.',
                'Warm the butter and olive oil in a wide pan and soften the peppers for 5 minutes without colouring them.',
                'Add the tomatoes and cook 6 minutes, until they collapse and the water they give off has almost gone.',
                'Beat the eggs with the salt and pour them over the pan. Wait 30 seconds, then fold slowly with a spatula.',
                'Take the pan off the heat while the eggs still look slightly wet; they finish in their own heat.',
                'Scatter the chili flakes and chopped parsley and serve straight from the pan with bread.',
            ],
            'ar': [
                'قطّع الفلفل والطماطم مكعبات صغيرة واترك كلًّا منهما على حدة.',
                'سخّن الزبدة وزيت الزيتون في مقلاة واسعة وليّن الفلفل ٥ دقائق من دون أن يتلوّن.',
                'أضف الطماطم واطبخ ٦ دقائق حتى تذوب ويتبخّر معظم مائها.',
                'اخفق البيض مع الملح واسكبه على المقلاة. انتظر ٣٠ ثانية ثم اطوِه ببطء بملعقة مسطحة.',
                'ارفع المقلاة عن النار والبيض ما زال طريًا قليلًا؛ فحرارة المقلاة تُكمل نضجه.',
                'انثر الفلفل المجروش والبقدونس المفروم وقدّمه من المقلاة مع الخبز.',
            ],
        },
        tips={
            'en': 'A wet menemen is the point: dry eggs on a plate are a different, worse dish.',
            'ar': 'المنمن الطري هو المقصود؛ البيض الجاف على الطبق طبق آخر وأسوأ.',
        },
        leftover={
            'en': 'Not worth reheating. If it is left over, fold it into a sandwich cold.',
            'ar': 'لا يستحق التسخين. إن بقي منه شيء فاحشه في ساندويتش باردًا.',
        },
        allergens=['eggs', 'dairy'],
        cookSafety={
            'en': 'Eggs are safe when both white and yolk are set; if you serve them loose, use eggs you would eat raw.',
            'ar': 'البيض آمن عندما يتماسك البياض والصفار؛ وإن قدّمته طريًا فاستخدم بيضًا تأكله نيئًا.',
        },
    ),
    R(
        id='mercimek_corbasi',
        name={'en': 'Red lentil soup', 'ar': 'شوربة العدس الأحمر'},
        desc={
            'en': 'Smooth red lentil soup with carrot and potato, finished with lemon and melted butter.',
            'ar': 'شوربة عدس أحمر ناعمة مع الجزر والبطاطا، تُزيّن بالليمون والزبدة المذابة.',
        },
        cuisine='turkish',
        tags=['vegetarian', 'soup', 'legumes', 'budget', 'quick'],
        baseServings=6, covers=1, prepMin=10, cookMin=30, difficulty='easy',
        ingredients=[
            {'id': 'lentils_red', 'qty': 300, 'unit': 'g'},
            {'id': 'onion', 'qty': 1, 'unit': 'piece'},
            {'id': 'carrot', 'qty': 2, 'unit': 'piece'},
            {'id': 'potato', 'qty': 2, 'unit': 'piece'},
            {'id': 'butter', 'qty': 40, 'unit': 'g'},
            {'id': 'flour', 'qty': 2, 'unit': 'tbsp'},
            {'id': 'stock_cube', 'qty': 1, 'unit': 'piece'},
            {'id': 'lemon', 'qty': 1, 'unit': 'piece'},
            {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
        ],
        steps={
            'en': [
                'Rinse the lentils until the water runs clear.',
                'Chop the onion, carrot and potato and put them in a pot with the lentils, the stock cube and 1.5 litres of water.',
                'Boil, then lower the heat and simmer 25 minutes, until everything crushes easily against the side of the pot.',
                'Blend until smooth. If it is thick, loosen it with hot water.',
                'Melt the butter in a small pan, stir in the flour and cook a minute until it smells nutty, then stir it into the soup.',
                'Season with salt and serve with lemon at the table, since the soup needs it.',
            ],
            'ar': [
                'اغسل العدس حتى يصفو الماء.',
                'افرم البصلة وقطّع الجزر والبطاطا، وضعها في قدر مع العدس ومكعب المرق و١٫٥ لتر ماء.',
                'اتركه يغلي ثم خفّف النار واطبخ ٢٥ دقيقة حتى يتهرّس كل شيء بسهولة على جانب القدر.',
                'اخلط الشوربة حتى تنعم. إن كانت ثقيلة فخفّفها بماء ساخن.',
                'أذب الزبدة في مقلاة صغيرة، أضف الطحين وحرّك دقيقة حتى تفوح رائحته، ثم حرّكه في الشوربة.',
                'تبّلها بالملح وقدّمها مع الليمون على المائدة، فهي تحتاجه.',
            ],
        },
        tips={
            'en': 'The flour and butter step is what makes it taste like the soup from a lokanta rather than plain lentils.',
            'ar': 'خطوة الطحين والزبدة هي ما يجعل طعمها كشوربة اللوقانطة لا كعدس مسلوق.',
        },
        leftover={
            'en': 'Thickens in the fridge. Reheat with water and check the salt again.',
            'ar': 'تثخن في الثلاجة. سخّنها مع ماء وأعد النظر في الملح.',
        },
        allergens=['gluten', 'dairy'],
        cookSafety={
            'en': 'Blend in batches and never fill the jug more than half: hot soup in a sealed blender can lift the lid.',
            'ar': 'اخلطها على دفعات ولا تملأ الإبريق أكثر من نصفه: الشوربة الساخنة في خلاط محكم قد ترفع الغطاء.',
        },
    ),
    R(
        id='kuru_fasulye',
        name={'en': 'White beans in tomato sauce', 'ar': 'فاصولياء بيضاء بصلصة الطماطم'},
        desc={
            'en': 'Slow-cooked white beans in a thick tomato and pepper sauce, the everyday Turkish pot.',
            'ar': 'فاصولياء بيضاء مطبوخة على مهل في صلصة طماطم وفلفل ثخينة، طبق البيت التركي اليومي.',
        },
        cuisine='turkish',
        tags=['vegetarian', 'beans', 'stew', 'budget', 'batch'],
        baseServings=6, covers=2, prepMin=15, cookMin=60, difficulty='easy',
        ingredients=[
            {'id': 'white_beans_dry', 'qty': 500, 'unit': 'g'},
            {'id': 'onion', 'qty': 2, 'unit': 'piece'},
            {'id': 'tomato_paste', 'qty': 3, 'unit': 'tbsp'},
            {'id': 'bell_pepper', 'qty': 1, 'unit': 'piece'},
            {'id': 'butter', 'qty': 40, 'unit': 'g'},
            {'id': 'sugar', 'qty': 1, 'unit': 'tsp'},
            {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
        ],
        steps={
            'en': [
                'Soak the beans overnight, then boil them in fresh water for 30 minutes and drain.',
                'Soften the chopped onion in the butter for 6 minutes, then add the chopped pepper and cook 4 more.',
                'Stir in the tomato paste and cook it a full 2 minutes, until it darkens; this is where the depth comes from.',
                'Add the beans, the sugar, 600 ml hot water and the salt, and simmer covered for 40 minutes.',
                'Uncover and cook 10 minutes more, until the sauce coats the beans instead of running off them.',
                'Rest off the heat for 10 minutes before serving, with rice or bread.',
            ],
            'ar': [
                'انقع الفاصولياء ليلة كاملة ثم اسلقها في ماء جديد ٣٠ دقيقة وصفّها.',
                'ليّن البصل المفروم في الزبدة ٦ دقائق، ثم أضف الفلفل المفروم واطبخ ٤ دقائق أخرى.',
                'حرّك معجون الطماطم واطبخه دقيقتين كاملتين حتى يغمق لونه؛ من هنا يأتي عمق الطعم.',
                'أضف الفاصولياء والسكر و٦٠٠ مل ماء ساخن والملح، واطبخ مغطى ٤٠ دقيقة.',
                'ارفع الغطاء واطبخ ١٠ دقائق أخرى حتى تلتصق الصلصة بالفاصولياء بدل أن تسيل عنها.',
                'اتركها خارج النار ١٠ دقائق قبل التقديم مع الأرز أو الخبز.',
            ],
        },
        tips={
            'en': 'Salt at the start is fine with soaked beans; the old warning is about acid, so keep the tomato paste for after they soften.',
            'ar': 'الملح في البداية لا يضر الفاصولياء المنقوعة؛ التحذير القديم يخص الحموضة، لذا أضف معجون الطماطم بعد أن تلين.',
        },
        leftover={
            'en': 'Better on the second day and it freezes well. Freeze in portions with the sauce.',
            'ar': 'أطيب في اليوم الثاني وتُجمد جيدًا. جمّدها بحصص مع الصلصة.',
        },
        allergens=['dairy'],
        cookSafety={
            'en': 'Boil dried beans hard for the first ten minutes: that stage is what makes them safe to eat.',
            'ar': 'اسلق الفاصولياء الناشفة على نار قوية أول عشر دقائق؛ هذه المرحلة هي ما يجعلها آمنة للأكل.',
        },
    ),
    R(
        id='tagine_dajaj',
        name={'en': 'Chicken tagine with olives', 'ar': 'طاجين الدجاج بالزيتون'},
        desc={
            'en': 'Chicken braised with preserved lemon, green olives and a spoon of ginger and saffron.',
            'ar': 'دجاج مطهو مع الليمون المصيّر والزيتون الأخضر ومعلقة زنجبيل وزعفران.',
        },
        cuisine='maghrebi',
        tags=['chicken', 'stew', 'one-pot', 'batch'],
        baseServings=6, covers=2, prepMin=20, cookMin=55, difficulty='medium',
        ingredients=[
            {'id': 'chicken_thighs', 'qty': 1200, 'unit': 'g'},
            {'id': 'onion', 'qty': 2, 'unit': 'piece'},
            {'id': 'garlic', 'qty': 4, 'unit': 'clove'},
            {'id': 'green_olives', 'qty': 150, 'unit': 'g'},
            {'id': 'lemon', 'qty': 2, 'unit': 'piece'},
            {'id': 'ginger', 'qty': 2, 'unit': 'tsp'},
            {'id': 'turmeric', 'qty': 1, 'unit': 'tsp'},
            {'id': 'saffron', 'qty': 1, 'unit': 'pinch'},
            {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'},
            {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'},
            {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
        ],
        steps={
            'en': [
                'Rub the chicken with the ginger, turmeric, crushed garlic and salt and leave it 15 minutes.',
                'Warm the oil in a heavy pot and brown the chicken on both sides, about 4 minutes a side. Lift it out.',
                'Cook the sliced onions in the same pot for 8 minutes, then put the chicken back on top of them.',
                'Add the saffron, the zest of one lemon and 250 ml water. Cover and cook on low heat for 35 minutes.',
                'Add the olives and the juice of half a lemon and cook uncovered 8 minutes, until the sauce thickens around the chicken.',
                'Scatter the chopped cilantro and serve with bread, keeping the second lemon for the table.',
            ],
            'ar': [
                'ادعك الدجاج بالزنجبيل والكركم والثوم المدقوق والملح واتركه ١٥ دقيقة.',
                'سخّن الزيت في قدر ثقيل وحمّر الدجاج من الوجهين، نحو ٤ دقائق لكل وجه. ارفعه.',
                'اطبخ البصل المقطّع في القدر نفسه ٨ دقائق، ثم أعد الدجاج فوقه.',
                'أضف الزعفران وقشر ليمونة و٢٥٠ مل ماء. غطِّ القدر واطبخ على نار هادئة ٣٥ دقيقة.',
                'أضف الزيتون وعصير نصف ليمونة واطبخ من دون غطاء ٨ دقائق حتى تثخن الصلصة حول الدجاج.',
                'انثر الكزبرة المفرومة وقدّمه مع الخبز، واحفظ الليمونة الثانية للمائدة.',
            ],
        },
        tips={
            'en': 'If you have preserved lemons, use half of one instead of the zest and the juice, and rinse it first.',
            'ar': 'إن توفر الليمون المصيّر فاستخدم نصف حبة بدل القشر والعصير، واغسله أولًا.',
        },
        leftover={
            'en': 'Two days in the fridge and the flavour deepens. Reheat gently so the olives do not turn bitter.',
            'ar': 'يبقى يومين في الثلاجة ويزداد طعمه عمقًا. سخّنه على نار هادئة حتى لا يصير الزيتون مرًّا.',
        },
        allergens=[],
        cookSafety={
            'en': 'Check the thickest thigh at the bone reaches 74°C before you take the pot off.',
            'ar': 'تأكد أن أسمك فخذة عند العظم بلغت ٧٤°م قبل أن ترفع القدر.',
        },
    ),
    R(
        id='harira',
        name={'en': 'Harira', 'ar': 'حريرة'},
        desc={
            'en': 'Tomato, lentil and chickpea soup with lamb, herbs and thin noodles.',
            'ar': 'شوربة طماطم وعدس وحمّص مع لحم الغنم والأعشاب وشعرية رقيقة.',
        },
        cuisine='maghrebi',
        tags=['soup', 'legumes', 'lamb', 'batch', 'comfort'],
        baseServings=8, covers=2, prepMin=20, cookMin=60, difficulty='medium',
        ingredients=[
            {'id': 'lentils_brown', 'qty': 200, 'unit': 'g'},
            {'id': 'chickpeas_dry', 'qty': 150, 'unit': 'g'},
            {'id': 'lamb_mince', 'qty': 300, 'unit': 'g'},
            {'id': 'canned_tomatoes', 'qty': 400, 'unit': 'g'},
            {'id': 'celery', 'qty': 3, 'unit': 'piece'},
            {'id': 'onion', 'qty': 2, 'unit': 'piece'},
            {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'},
            {'id': 'parsley', 'qty': 1, 'unit': 'bunch'},
            {'id': 'vermicelli', 'qty': 100, 'unit': 'g'},
            {'id': 'turmeric', 'qty': 1, 'unit': 'tsp'},
            {'id': 'ginger', 'qty': 1, 'unit': 'tsp'},
            {'id': 'flour', 'qty': 2, 'unit': 'tbsp'},
            {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'},
            {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
        ],
        steps={
            'en': [
                'Soak the chickpeas overnight. Rinse the lentils.',
                'Fry the chopped onion and celery in the oil for 8 minutes, then add the lamb and brown it, breaking it up.',
                'Add the turmeric, ginger, canned tomatoes, lentils, drained chickpeas and 2 litres of water. Simmer 45 minutes.',
                'Chop the cilantro and parsley fine and add two thirds of them, keeping the rest for the top.',
                'Whisk the flour with a cup of cold water and stir it in, then add the vermicelli and cook 8 minutes.',
                'Season with salt, scatter the kept herbs and serve with lemon wedges.',
            ],
            'ar': [
                'انقع الحمّص ليلة كاملة واغسل العدس.',
                'اقلِ البصل والكرفس المفرومين في الزيت ٨ دقائق، ثم أضف لحم الغنم وحمّره مع تفريقه.',
                'أضف الكركم والزنجبيل والطماطم المعلبة والعدس والحمّص المصفّى و٢ لتر ماء. اتركه يغلي على نار هادئة ٤٥ دقيقة.',
                'افرم الكزبرة والبقدونس فرمًا ناعمًا وأضف ثلثيهما، واحفظ الباقي للوجه.',
                'اخفق الطحين في كوب ماء بارد وحرّكه في القدر، ثم أضف الشعرية واطبخ ٨ دقائق.',
                'تبّل بالملح وانثر الأعشاب المحفوظة وقدّم مع أجنحة الليمون.',
            ],
        },
        tips={
            'en': 'The flour is what gives harira its body. Add it slowly and stir, or it lands in lumps.',
            'ar': 'الطحين هو ما يعطي الحريرة قوامها. أضفه ببطء مع التحريك وإلا تكتّل.',
        },
        leftover={
            'en': 'Thickens overnight; loosen with water and it is a different, heartier soup.',
            'ar': 'تثخن ليلًا؛ خفّفها بماء فتصبح شوربة أخرى أشدّ إشباعًا.',
        },
        allergens=['gluten'],
        cookSafety={
            'en': 'Chickpeas need a hard boil for the first ten minutes, like all dried pulses.',
            'ar': 'الحمّص يحتاج سلقًا قويًا أول عشر دقائق كسائر البقول الناشفة.',
        },
    ),
    R(
        id='tashreeb_dajaj',
        name={'en': 'Iraqi chicken tashreeb', 'ar': 'تشريب دجاج'},
        desc={
            'en': 'Chicken and chickpeas in a tomato and dried lime broth, poured over bread.',
            'ar': 'دجاج وحمّص في مرق طماطم وليمون مجفف، يُسكب على الخبز.',
        },
        cuisine='iraqi',
        tags=['chicken', 'one-pot', 'bread', 'stew', 'batch'],
        baseServings=6, covers=2, prepMin=15, cookMin=50, difficulty='easy',
        ingredients=[
            {'id': 'chicken_thighs', 'qty': 1000, 'unit': 'g'},
            {'id': 'onion', 'qty': 2, 'unit': 'piece'},
            {'id': 'garlic', 'qty': 4, 'unit': 'clove'},
            {'id': 'tomato_paste', 'qty': 3, 'unit': 'tbsp'},
            {'id': 'dried_lime', 'qty': 1, 'unit': 'piece'},
            {'id': 'chickpeas_dry', 'qty': 200, 'unit': 'g'},
            {'id': 'potato', 'qty': 2, 'unit': 'piece'},
            {'id': 'taboon_bread', 'qty': 4, 'unit': 'piece'},
            {'id': 'baharat', 'qty': 2, 'unit': 'tsp'},
            {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'},
            {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
        ],
        steps={
            'en': [
                'Soak the chickpeas overnight and boil them 40 minutes, or use a can and skip this.',
                'Brown the chicken in the oil in a wide pot, then lift it out and cook the chopped onions in the same fat for 8 minutes.',
                'Stir in the garlic, the baharat and the tomato paste and cook 2 minutes.',
                'Return the chicken, add the chickpeas, the dried lime pierced once, and 1 litre of water. Simmer covered 30 minutes.',
                'Add the potatoes in chunks and cook 15 minutes more, until a knife goes through them.',
                'Tear the bread into a deep dish, ladle the broth over it, then set the chicken, chickpeas and potato on top.',
            ],
            'ar': [
                'انقع الحمّص ليلة كاملة واسلقه ٤٠ دقيقة، أو استخدم حمّصًا معلّبًا وتجاوز هذه الخطوة.',
                'حمّر الدجاج في الزيت في قدر واسع، ثم ارفعه واطبخ البصل المفروم في الدهن نفسه ٨ دقائق.',
                'حرّك معه الثوم والبهارات ومعجون الطماطم واطبخ دقيقتين.',
                'أعد الدجاج وأضف الحمّص والليمون المجفف بعد ثقبه مرة و١ لتر ماء. اطبخ مغطى ٣٠ دقيقة.',
                'أضف البطاطا مقطعة واطبخ ١٥ دقيقة أخرى حتى تدخل فيها السكين.',
                'قطّع الخبز في طبق عميق واسكب المرق عليه، ثم رتّب الدجاج والحمّص والبطاطا فوقه.',
            ],
        },
        tips={
            'en': 'One dried lime is enough. Two turns the whole pot bitter and there is no way back.',
            'ar': 'ليمونة مجففة واحدة تكفي. اثنتان تجعلان القدر كله مرًّا ولا رجعة بعدها.',
        },
        leftover={
            'en': 'Keep the broth and the bread apart; the bread softens fast once they meet.',
            'ar': 'احفظ المرق والخبز منفصلين؛ فالخبز يلين سريعًا بعد اختلاطهما.',
        },
        allergens=['gluten'],
        cookSafety={
            'en': 'The broth goes over bread that is not cooked again, so make sure the chicken reached 74°C in the pot.',
            'ar': 'المرق يُسكب على خبز لا يُطبخ مرة أخرى، فتأكد أن الدجاج بلغ ٧٤°م في القدر.',
        },
    ),
    R(
        id='saltah',
        name={'en': 'Yemeni saltah', 'ar': 'سلتة يمنية'},
        desc={
            'en': 'A bubbling lamb and potato stew topped with fenugreek froth and a sharp cilantro sauce.',
            'ar': 'يخنة لحم و بطاطا تغلي، يعلوها رغوة الحلبة وصلصة كزبرة حارة.',
        },
        cuisine='yemeni',
        tags=['lamb', 'stew', 'one-pot', 'comfort'],
        baseServings=6, covers=2, prepMin=20, cookMin=70, difficulty='hard',
        ingredients=[
            {'id': 'lamb_shoulder', 'qty': 800, 'unit': 'g'},
            {'id': 'potato', 'qty': 3, 'unit': 'piece'},
            {'id': 'tomato', 'qty': 3, 'unit': 'piece'},
            {'id': 'fenugreek', 'qty': 3, 'unit': 'tbsp'},
            {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'},
            {'id': 'garlic', 'qty': 5, 'unit': 'clove'},
            {'id': 'chili', 'qty': 2, 'unit': 'piece'},
            {'id': 'stock_cube', 'qty': 1, 'unit': 'piece'},
            {'id': 'vegetable_oil', 'qty': 4, 'unit': 'tbsp'},
            {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
        ],
        steps={
            'en': [
                'Cover the fenugreek with cold water and leave it 4 hours, then drain and beat it with a spoon until it froths. Set it aside.',
                'Brown the lamb in the oil in a heavy pot, then add the chopped onion and cook 8 minutes.',
                'Add the chopped tomatoes, the stock cube and 1 litre of water and simmer covered 45 minutes.',
                'Add the potatoes in chunks and cook 20 minutes more, until both meat and potato are tender.',
                'Make the sahawiq: pound the cilantro, garlic and chili with a pinch of salt into a rough paste.',
                'Spoon the fenugreek froth over the pot, bring it to the table still bubbling, and pass the sahawiq separately.',
            ],
            'ar': [
                'غطِّ الحلبة بماء بارد واتركها ٤ ساعات، ثم صفّها واخفقها بالملعقة حتى ترغي. اتركها جانبًا.',
                'حمّر لحم الغنم في الزيت في قدر ثقيل، ثم أضف البصل المفروم واطبخ ٨ دقائق.',
                'أضف الطماطم المفرومة ومكعب المرق و١ لتر ماء واطبخ مغطى ٤٥ دقيقة.',
                'أضف البطاطا مقطعة واطبخ ٢٠ دقيقة أخرى حتى يلين اللحم والبطاطا.',
                'اعمل السحاوق: ادق الكزبرة والثوم والفلفل الحار مع رشة ملح حتى تصير عجينة خشنة.',
                'اسكب رغوة الحلبة على وجه القدر، وقدّمه وهو يغلي، مع السحاوق على حدة.',
            ],
        },
        tips={
            'en': 'Beat the fenugreek in one direction only; changing direction breaks the froth you just built.',
            'ar': 'اخفق الحلبة في اتجاه واحد فقط؛ تغيير الاتجاه يفسد الرغوة التي بنيتها.',
        },
        leftover={
            'en': 'The stew keeps two days. Make the froth fresh, it does not survive the fridge.',
            'ar': 'اليخنة تبقى يومين. اعمل الرغوة طازجة فهي لا تصمد في الثلاجة.',
        },
        allergens=[],
        cookSafety={
            'en': 'Lamb shoulder needs to reach 74°C and pull apart with a fork; if it resists, give it another fifteen minutes.',
            'ar': 'كتف الغنم يجب أن يبلغ ٧٤°م ويتفكك بالشوكة؛ إن قاوم فأعطه خمس عشرة دقيقة أخرى.',
        },
    ),
]

def main():
    ing = json.load(open(INGREDIENTS))
    for k, v in NEW_INGREDIENTS.items():
        ing.setdefault(k, v)
    json.dump(ing, open(INGREDIENTS, 'w'), ensure_ascii=False, indent=2)
    open(INGREDIENTS, 'a').write('\n')

    rs = json.load(open(RECIPES))
    have = {r['id'] for r in rs}
    added = 0
    for r in RECIPES_NEW:
        if r['id'] in have:
            continue
        rs.append(r)
        added += 1

    problems = []
    arabic_digit_dot = re.compile(r'[\u0660-\u0669]\.[\u0660-\u0669]')
    new_ids = {r['id'] for r in RECIPES_NEW}
    for r in rs:
        # The older library predates cookSafety on every entry; the new ones
        # must be complete, and content_test covers the rest for everyone.
        fields = ('name', 'desc', 'tips', 'leftover')
        if r['id'] in new_ids:
            fields = fields + ('cookSafety',)
        for k in fields:
            for lang in ('en', 'ar'):
                if not str(r[k][lang]).strip():
                    problems.append(f'{r["id"]}: empty {k}.{lang}')
        if len(r['steps']['en']) != len(r['steps']['ar']):
            problems.append(f'{r["id"]}: step counts differ')
        if len(r['steps']['en']) < 5:
            problems.append(f'{r["id"]}: fewer than five steps')
        for item in r['ingredients']:
            if item['id'] not in ing:
                problems.append(f'{r["id"]}: unknown ingredient {item["id"]}')
            if item['qty'] <= 0:
                problems.append(f'{r["id"]}: zero qty {item["id"]}')
        for lang in ('en', 'ar'):
            for step in r['steps'][lang]:
                if arabic_digit_dot.search(step):
                    problems.append(f'{r["id"]}: Latin dot between Arabic digits')
    if problems:
        print('PROBLEMS'); print('\n'.join(problems)); sys.exit(1)

    json.dump(rs, open(RECIPES, 'w'), ensure_ascii=False, indent=2)
    open(RECIPES, 'a').write('\n')
    print('recipes', len(rs), 'added', added, 'ingredients', len(ing))

main()
