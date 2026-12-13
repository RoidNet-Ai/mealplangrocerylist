import json, collections

P = 'assets/data/recipes_all.json'
rs = json.load(open(P))
have = {r['id'] for r in rs}
ing = set(json.load(open('assets/data/ingredients.json')))
units = {'bunch', 'can', 'clove', 'g', 'ml', 'piece', 'pinch', 'tbsp', 'tsp'}
allergens_ok = {'dairy', 'eggs', 'fish', 'gluten', 'nuts', 'sesame', 'shellfish'}
tags_ok = {t for r in rs for t in r['tags']}

new = []
def R(**kw): new.append(kw)

R(
  id='samak_mashwi',
  name={'en': 'Grilled Fish with Garlic and Lemon', 'ar': 'سمك مشوي بالثوم والليمون'},
  desc={'en': 'Fish scored to the bone, rubbed with garlic and cumin, and grilled over high heat until the skin blisters.',
        'ar': 'سمك يُشرَّح حتى العظم، ويُفرك بالثوم والكمون، ويُشوى على حرارة عالية حتى تتقرح القشرة.'},
  cuisine='levantine', tags=['fish', 'grill'], baseServings=4, covers=1,
  prepMin=15, cookMin=20, difficulty='medium',
  ingredients=[{'id': 'white_fish', 'qty': 900, 'unit': 'g'}, {'id': 'garlic', 'qty': 6, 'unit': 'clove'},
               {'id': 'lemon', 'qty': 3, 'unit': 'piece'}, {'id': 'cumin', 'qty': 1, 'unit': 'tsp'},
               {'id': 'coriander_ground', 'qty': 1, 'unit': 'tsp'}, {'id': 'chili_flakes', 'qty': 1, 'unit': 'tsp'},
               {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
               {'id': 'parsley', 'qty': 1, 'unit': 'bunch'}],
  steps={'en': [
      'Score the fish three times on each side with a knife, down to the bone. That is where the marinade goes and where the heat reaches.',
      'Crush the garlic with the salt, cumin, ground coriander and chili flakes, then work in the oil and the juice of one lemon.',
      'Rub the paste into the scores and the cavity and leave it 20 minutes. Longer than that and the lemon starts to cook the flesh.',
      'Grill over high heat 8 to 10 minutes a side, starting skin side down and turning once, until the skin blisters and pulls away.',
      'Lift it onto a plate, squeeze the second lemon over while it is hot, and scatter the chopped parsley. Serve the third lemon in wedges.'],
    'ar': [
      'اشرّح السمك ثلاث مرات على كل جانب بالسكين حتى العظم. من هناك يدخل التتبيل وإليها تصل الحرارة.',
      'ادق الثوم مع الملح والكمون والكزبرة المطحونة والشطة، ثم أدخل الزيت وعصير ليمونة.',
      'افرك المعجون في الشقوق وفي جوف السمك واتركه ٢٠ دقيقة. أكثر من ذلك يبدأ الليمون في طهي اللحم.',
      'اشوِ على حرارة عالية ٨ إلى ١٠ دقائق لكل جانب، بدءًا من جهة الجلد ومرة واحدة للتقليب، حتى تتقرح القشرة وتنفصل.',
      'ارفعه إلى طبق واعصر الليمونة الثانية عليه وهو ساخن ورشّ البقدونس المفروم. وقدّم الليمونة الثالثة مقطعة.']},
  tips={'en': 'Score it deeper than looks sensible. A shallow cut steams the flesh under the skin instead of seasoning it.',
        'ar': 'اشرّحه أعمق مما يبدو معقولًا. الشق السطحي يبخّر اللحم تحت الجلد بدل أن يتبّله.'},
  leftover={'en': 'Keeps 2 days chilled. Flake it off the bone into a salad or a sandwich; reheating it whole dries it out.',
            'ar': 'يبقى يومين في الثلاجة. افتحه عن العظم في سلطة أو سندويش؛ تسخينه كاملًا يجففه.'},
  allergens=['fish'],
  cookSafety={'en': 'The fish is done at 63°C at the bone and when the flesh pulls away in flakes. If the bone still holds pink, give it three more minutes.',
              'ar': 'ينضج السمك عند ٦٣°م عند العظم وعندما يتفتت اللحم رقائق. إذا بقي العظم ورديًا فأعطه ثلاث دقائق أخرى.'},
)

R(
  id='samak_maqli',
  name={'en': 'Fried Fish with Cumin', 'ar': 'سمك مقلي بالكمون'},
  desc={'en': 'Fish dusted in flour and cumin and fried hard, with a garlic and lemon sauce poured over while it crackles.',
        'ar': 'سمك يُغبَر بالطحين والكمون ويُقلى على حرارة عالية، ثم تُسكب عليه صلصة الثوم والليمون وهو يطقطق.'},
  cuisine='egyptian', tags=['fish', 'budget', 'quick'], baseServings=4, covers=1,
  prepMin=15, cookMin=15, difficulty='easy',
  ingredients=[{'id': 'white_fish', 'qty': 800, 'unit': 'g'}, {'id': 'flour', 'qty': 100, 'unit': 'g'},
               {'id': 'cumin', 'qty': 2, 'unit': 'tsp'}, {'id': 'coriander_ground', 'qty': 1, 'unit': 'tsp'},
               {'id': 'garlic', 'qty': 5, 'unit': 'clove'}, {'id': 'lemon', 'qty': 2, 'unit': 'piece'},
               {'id': 'vegetable_oil', 'qty': 500, 'unit': 'ml'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
               {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'}],
  steps={'en': [
      'Mix the flour with the cumin, ground coriander and half the salt. Pat the fish dry and turn it in the flour until it is dusted all over, not caked.',
      'Heat the oil in a wide pan to 180°C. A pinch of flour should fizz the moment it goes in.',
      'Fry the fish 4 to 5 minutes a side, two pieces at a time. Crowding the pan drops the heat and the crust goes pale and soft.',
      'Lift onto a rack, never onto paper, and salt it while it is hot.',
      'Crush the garlic with the rest of the salt, whisk in the lemon juice and the chopped coriander, and pour it over the fish at the table so it hisses.'],
    'ar': [
      'اخلط الطحين مع الكمون والكزبرة المطحونة ونصف الملح. جفف السمك وقلّبه في الطحين حتى يُغبَر كله دون طبقة سميكة.',
      'سخّن الزيت في مقلاة واسعة إلى ١٨٠°م. رشة طحين يجب أن تفور لحظة دخولها.',
      'اقلي السمك ٤ إلى ٥ دقائق لكل جانب، قطعتين في المرة. ازدحام المقلاة يهبط بالحرارة ويجعل القشرة شاحبة وطرية.',
      'ارفعه على شبكة لا على ورق، وملّحه وهو ساخن.',
      'ادق الثوم مع بقية الملح، واخفق معه عصير الليمون والكزبرة المفرومة، واسكبه على السمك على المائدة حتى يفور.']},
  tips={'en': 'Salt after frying, not before: salt on the surface draws water and the crust steams off in the pan.',
        'ar': 'ملّح بعد القلي لا قبله: الملح على السطح يسحب الماء وتذهب القشرة بخارًا في المقلاة.'},
  leftover={'en': 'Best eaten straight away. Cold fried fish loses its crust; if you must, reheat it in a hot oven 6 minutes, never a microwave.',
            'ar': 'أفضل ما يؤكل فورًا. السمك المقلي البارد يفقد قشرته؛ إن لزم فأعد تسخينه في فرن ساخن ٦ دقائق لا في الميكروويف.'},
  allergens=['fish', 'gluten'],
  cookSafety={'en': 'Fish must reach 63°C inside. Test the thickest piece with a thermometer, and check the oil is back at 180°C before the next batch.',
              'ar': 'يجب أن يصل السمك إلى ٦٣°م من الداخل. افحص أسمك قطعة بميزان الحرارة، وتأكد أن الزيت عاد إلى ١٨٠°م قبل الدفعة التالية.'},
)

R(
  id='kofta_skewers',
  name={'en': 'Kofta Skewers', 'ar': 'كفتة مشوية'},
  desc={'en': 'Minced meat worked with grated onion and parsley until it holds, pressed onto flat skewers and grilled.',
        'ar': 'لحم مفروم يُعجن بالبصل المبشور والبقدونس حتى يتماسك، ويُضغط على أسياخ عريضة ويُشوى.'},
  cuisine='levantine', tags=['beef', 'lamb', 'grill'], baseServings=4, covers=1,
  prepMin=20, cookMin=12, difficulty='medium',
  ingredients=[{'id': 'beef_mince', 'qty': 500, 'unit': 'g'}, {'id': 'lamb_mince', 'qty': 300, 'unit': 'g'},
               {'id': 'onion', 'qty': 1, 'unit': 'piece'}, {'id': 'parsley', 'qty': 1, 'unit': 'bunch'},
               {'id': 'seven_spice', 'qty': 2, 'unit': 'tsp'}, {'id': 'black_pepper', 'qty': 1, 'unit': 'tsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'sumac', 'qty': 1, 'unit': 'tsp'},
               {'id': 'tomato', 'qty': 2, 'unit': 'piece'}, {'id': 'pita_bread', 'qty': 4, 'unit': 'piece'}],
  steps={'en': [
      'Grate the onion and squeeze out its water. Keep the pulp and throw the water away: the water makes the mix slide off the skewer.',
      'Knead the two minces with the onion pulp, chopped parsley, seven spice, pepper and salt for 5 minutes, until the mix turns pale and sticky.',
      'Chill it 30 minutes. Cold fat holds the shape; warm fat falls through the grill.',
      'Press a handful along each flat skewer in a thin even layer, and pinch ridges across the top so it catches the heat.',
      'Grill over high heat 10 to 12 minutes, turning once, until charred at the edges and cooked through.',
      'Rest 2 minutes, dust with sumac, and serve with the tomato and warm bread.'],
    'ar': [
      'ابشر البصل واعصر ماءه. احتفظ باللب وارم الماء: الماء يجعل الخليط ينزلق عن السيخ.',
      'اعجن اللحمتين مع لب البصل والبقدونس المفروم والبهارات السبع والفلفل والملح ٥ دقائق حتى يفتح لونه ويصير لزجًا.',
      'برّده ٣٠ دقيقة. الشحم البارد يحفظ الشكل؛ الشحم الدافئ يسقط من الشواية.',
      'اضغط حفنة على كل سيخ عريض في طبقة رقيقة متساوية، واقرص خطوطًا على السطح حتى تلتقط الحرارة.',
      'اشوِ على حرارة عالية ١٠ إلى ١٢ دقيقة مع تقليب واحد حتى يتقرح الحواف وينضج.',
      'اتركه دقيقتين ورشّ عليه السماق وقدّمه مع الطماطم والخبز الدافئ.']},
  tips={'en': 'Half beef, half lamb is the ratio that holds: beef alone is too lean to stay on the skewer and too dry over coals.',
        'ar': 'نصف لحم بقر ونصف غنم هي النسبة التي تتماسك: البقر وحده قليل الشحم فيسقط عن السيخ ويجف على الجمر.'},
  leftover={'en': 'Keeps 2 days chilled. Break it into a pan with tomato and onion and it becomes a second dinner.',
            'ar': 'تبقى يومين في الثلاجة. افتّتها في مقلاة مع طماطم وبصل فتصير عشاءً ثانيًا.'},
  allergens=['gluten'],
  cookSafety={'en': 'Minced meat has to reach 71°C all the way through, not just on the outside. Break the thickest one open and check it is grey, not pink.',
              'ar': 'يجب أن يصل اللحم المفروم إلى ٧١°م في كل طبقاته لا في السطح فقط. افتح أسمك واحدة وتأكد أنه رمادي لا وردي.'},
)

R(
  id='grilled_vegetables',
  name={'en': 'Grilled Vegetables with Sumac', 'ar': 'خضار مشوية بالسماق'},
  desc={'en': 'Aubergine, pepper and zucchini cut thick, oiled, grilled until the edges char, then dressed with garlic, lemon and sumac.',
        'ar': 'باذنجان وفليفلة وكوسا تُقطع سميكة وتُدهن بالزيت وتُشوى حتى تتقرح الحواف، ثم تُتبّل بالثوم والليمون والسماق.'},
  cuisine='levantine', tags=['vegetarian', 'grill', 'green', 'budget'], baseServings=4, covers=1,
  prepMin=15, cookMin=20, difficulty='easy',
  ingredients=[{'id': 'eggplant', 'qty': 2, 'unit': 'piece'}, {'id': 'zucchini', 'qty': 2, 'unit': 'piece'},
               {'id': 'bell_pepper', 'qty': 2, 'unit': 'piece'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'tomato', 'qty': 3, 'unit': 'piece'}, {'id': 'garlic', 'qty': 3, 'unit': 'clove'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}, {'id': 'olive_oil', 'qty': 5, 'unit': 'tbsp'},
               {'id': 'sumac', 'qty': 2, 'unit': 'tsp'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
               {'id': 'parsley', 'qty': 15, 'unit': 'g'}],
  steps={'en': [
      'Cut the aubergine and zucchini into 1.5 cm slices and the peppers and onion into wide pieces. Thick slices char outside and stay sweet inside; thin ones dry out.',
      'Salt the aubergine slices 15 minutes and pat them dry, so they take the oil instead of soaking it up.',
      'Brush everything with oil on both sides and lay it on a hot grill, not a warm one.',
      'Grill 4 to 6 minutes a side, turning once, until the edges blacken in places and the flesh gives when pressed.',
      'Whisk the crushed garlic with the lemon juice, the rest of the oil and the sumac, and spoon it over the vegetables while they are hot.',
      'Scatter the parsley and serve warm or at room temperature. Cold dulls the sumac.'],
    'ar': [
      'قطّع الباذنجان والكوسا إلى شرائح ١٫٥ سم والفليفلة والبصل إلى قطع عريضة. الشرائح السميكة تتقرح من الخارج وتبقى حلوة من الداخل؛ الرقيقة تجف.',
      'ملّح شرائح الباذنجان ١٥ دقيقة وجففها، حتى تأخذ الزيت بدل أن تشربه كله.',
      'ادهن كل شيء بالزيت من الوجهين وضعه على شواية ساخنة لا فاترة.',
      'اشوِ ٤ إلى ٦ دقائق لكل جانب مع تقليب واحد حتى تسود الحواف في مواضع ويلين اللب عند الضغط.',
      'اخفق الثوم المدقوق مع عصير الليمون وبقية الزيت والسماق، واسكبه على الخضار وهي ساخنة.',
      'رشّ البقدونس وقدّمها ساخنة أو بحرارة الغرفة. البرودة تُخفت السماق.']},
  tips={'en': 'Salt the aubergine first. Unsalted aubergine drinks the whole bowl of oil and the grill turns greasy.',
        'ar': 'ملّح الباذنجان أولًا. الباذنجان غير المملح يشرب الزيت كله وتصير الشواية دهنية.'},
  leftover={'en': 'Keeps 3 days chilled and makes a better sandwich than a side dish the next day, with tahini and bread.',
            'ar': 'تبقى ٣ أيام في الثلاجة وتصير في اليوم التالي سندويشًا أفضل من طبق جانبي، مع طحينة وخبز.'},
  allergens=[],
)

R(
  id='stuffed_cabbage',
  name={'en': 'Stuffed Cabbage', 'ar': 'ملفوف محشي'},
  desc={'en': 'Cabbage leaves rolled around rice and mince in a lemon and tomato broth, cooked slowly in one pot for two nights.',
        'ar': 'أوراق ملفوف ملفوفة حول الأرز واللحمة في مرق طماطم وليمون، تُطهى ببطء في طنجرة واحدة تكفي لليلتين.'},
  cuisine='levantine', tags=['beef', 'rice', 'batch', 'one-pot', 'comfort'], baseServings=6, covers=2,
  prepMin=45, cookMin=60, difficulty='hard',
  ingredients=[{'id': 'cabbage', 'qty': 1, 'unit': 'piece'}, {'id': 'short_rice', 'qty': 300, 'unit': 'g'},
               {'id': 'beef_mince', 'qty': 400, 'unit': 'g'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'tomato_paste', 'qty': 2, 'unit': 'tbsp'}, {'id': 'tomato', 'qty': 3, 'unit': 'piece'},
               {'id': 'garlic', 'qty': 6, 'unit': 'clove'}, {'id': 'lemon', 'qty': 2, 'unit': 'piece'},
               {'id': 'dried_mint', 'qty': 1, 'unit': 'tbsp'}, {'id': 'seven_spice', 'qty': 1, 'unit': 'tsp'},
               {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'}, {'id': 'salt', 'qty': 2, 'unit': 'tsp'}],
  steps={'en': [
      'Core the cabbage and lower it into boiling water for 4 minutes, then peel off the leaves as they soften and cool them flat.',
      'Rinse the rice and mix it with the mince, chopped onion, seven spice, dried mint, half the salt and 1 tbsp of the tomato paste.',
      'Cut the thick rib out of each leaf, put a spoonful of filling at the base, fold the sides in and roll tight. Loose rolls open in the pot.',
      'Line the pot with the torn outer leaves and the garlic cloves, pack the rolls in seam down in tight circles, and weight them with a plate.',
      'Mix the rest of the tomato paste with the chopped tomato, the lemon juice, the oil and 500 ml water and pour it over. It should come just to the top of the rolls.',
      'Bring to a boil, then cover and simmer 50 to 60 minutes on the lowest heat, until the rice is done and the leaves cut with a spoon.',
      'Rest 20 minutes before turning the pot out onto a tray. Serve with the broth spooned over.'],
    'ar': [
      'اقطع قلب الملفوف وأنزله في ماء مغلي ٤ دقائق، ثم انزع الأوراق كلما لانت وبرّدها مفرودة.',
      'اغسل الأرز واخلطه مع اللحمة المفرومة والبصل المفروم والبهارات السبع والنعنع المجفف ونصف الملح وملعقة كبيرة من معجون الطماطم.',
      'اقطع العرق الغليظ من كل ورقة، وضع ملعقة حشوة عند القاعدة، وأدخل الجانبين ولفّها محكمة. اللفات الرخوة تنفتح في الطنجرة.',
      'افرش الطنجرة بالأوراق الخارجية الممزقة وفصوص الثوم، ورصّ اللفات بالعرق إلى الأسفل في دوائر محكمة، وثقلها بطبق.',
      'اخلط بقية معجون الطماطم مع الطماطم المفرومة وعصير الليمون والزيت و٥٠٠ مل ماء واسكبه فوقها. يجب أن يصل إلى أعلى اللفات فقط.',
      'ارفعها للغليان ثم غطّها واتركها ٥٠ إلى ٦٠ دقيقة على أخفض نار حتى ينضج الأرز وتُقطع الورقة بالملعقة.',
      'اتركها ٢٠ دقيقة قبل قلبها في صينية. وقدّمها مع المرق مسكوبًا فوقها.']},
  tips={'en': 'Weight the rolls with a plate that fits inside the pot. Without it they float, open, and the rice washes out into the broth.',
        'ar': 'ثقل اللفات بطبق يدخل داخل الطنجرة. بدونه تطفو وتنفتح ويغسل الأرز إلى المرق.'},
  leftover={'en': 'Keeps 3 days chilled and is better the next day. Reheat in the broth, covered, on low heat so the rolls do not break.',
            'ar': 'تبقى ٣ أيام في الثلاجة وهي أفضل في اليوم التالي. سخّنها في المرق مغطاة على نار هادئة حتى لا تتفكك اللفات.'},
  allergens=[],
  cookSafety={'en': 'The mince inside the rolls must reach 71°C. Open the middle roll of the pot and check the meat is grey all the way through, not only the rice around it.',
              'ar': 'يجب أن تصل اللحمة داخل اللفات إلى ٧١°م. افتح لفّة الوسط في الطنجرة وتأكد أن اللحم رمادي من كل جهاته لا الأرز حوله فقط.'},
)

R(
  id='spinach_chickpeas',
  name={'en': 'Spinach with Chickpeas', 'ar': 'سبانخ بالحمص'},
  desc={'en': 'Spinach cooked down with onion, garlic and chickpeas, sharpened with lemon at the end: a pot that costs almost nothing.',
        'ar': 'سبانخ تُطهى مع البصل والثوم والحمص، ويحدّها الليمون في النهاية: طنجرة لا تكلف شيئًا تقريبًا.'},
  cuisine='levantine', tags=['vegetarian', 'green', 'budget', 'one-pot', 'legumes'], baseServings=4, covers=2,
  prepMin=10, cookMin=25, difficulty='easy',
  ingredients=[{'id': 'frozen_spinach', 'qty': 700, 'unit': 'g'}, {'id': 'chickpeas_can', 'qty': 400, 'unit': 'g'},
               {'id': 'onion', 'qty': 1, 'unit': 'piece'}, {'id': 'garlic', 'qty': 5, 'unit': 'clove'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}, {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'},
               {'id': 'coriander_ground', 'qty': 1, 'unit': 'tsp'}, {'id': 'cumin', 'qty': 1, 'unit': 'tsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'chili_flakes', 'qty': 1, 'unit': 'pinch'}],
  steps={'en': [
      'Soften the chopped onion in the oil over medium heat 8 minutes, then add the crushed garlic, coriander, cumin and chili flakes for 1 minute.',
      'Add the spinach straight from frozen with a splash of water. It will look like far too much; it cooks down to a third.',
      'Drain and rinse the chickpeas and add them with the salt. Simmer uncovered 15 minutes so the water cooks off.',
      'Take it off the heat and stir in the lemon juice. Lemon added while it cooks turns the leaves dull and bitter.',
      'Serve with bread, or with rice if you want it to carry two dinners.'],
    'ar': [
      'ليّن البصل المفروم في الزيت على نار متوسطة ٨ دقائق، ثم أضف الثوم المدقوق والكزبرة والكمون والشطة دقيقة واحدة.',
      'أضف السبانخ مجمدة مباشرة مع رشة ماء. ستبدو أكثر من اللازم بكثير؛ تنزل إلى الثلث.',
      'صفّ الحمص واغسله وأضفه مع الملح. اتركه ١٥ دقيقة دون غطاء حتى يتبخر الماء.',
      'ارفعه عن النار وقلّب فيه عصير الليمون. الليمون أثناء الطهي يجعل الورق باهتًا ومرًّا.',
      'قدّمها مع الخبز، أو مع الأرز إن أردتها عشاءين.']},
  tips={'en': 'Lemon at the end, always. Ten minutes of lemon in the pot turns bright green spinach into olive drab.',
        'ar': 'الليمون في النهاية دائمًا. عشر دقائق من الليمون في الطنجرة تحوّل السبانخ الخضراء الزاهية إلى زيتوني باهت.'},
  leftover={'en': 'Keeps 3 days chilled and the flavour deepens. Reheat gently; a hard boil turns it dark.',
            'ar': 'تبقى ٣ أيام في الثلاجة والطعم يزداد عمقًا. سخّنها على نار هادئة؛ الغليان القوي يغمقها.'},
  allergens=[],
)

R(
  id='knafeh',
  name={'en': 'Knafeh', 'ar': 'كنافة'},
  desc={'en': 'Shredded semolina pastry over soft white cheese, baked until the top is gold, then soaked in syrup while both are hot.',
        'ar': 'شعرية سميد فوق جبنة بيضاء طرية، تُخبز حتى يذهب وجهها، ثم تُشرَّب بالقطر وكلاهما ساخن.'},
  cuisine='levantine', tags=['baked', 'comfort', 'batch'], baseServings=8, covers=1,
  prepMin=25, cookMin=35, difficulty='hard',
  ingredients=[{'id': 'semolina', 'qty': 400, 'unit': 'g'}, {'id': 'akkawi', 'qty': 500, 'unit': 'g'},
               {'id': 'butter', 'qty': 200, 'unit': 'g'}, {'id': 'sugar', 'qty': 300, 'unit': 'g'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'},
               {'id': 'honey', 'qty': 2, 'unit': 'tbsp'}, {'id': 'almonds', 'qty': 40, 'unit': 'g'}],
  steps={'en': [
      'Grate the cheese and soak it in cold water 30 minutes, changing the water twice. This is the step that decides whether the knafeh is sweet or salty.',
      'Boil 200 g of the sugar with 200 ml water and the lemon juice 6 minutes, until it coats a spoon, and leave it warm.',
      'Rub the semolina with the melted butter between your palms until every strand is coated and the mix holds when squeezed.',
      'Press half the semolina into a buttered tray, lay the drained cheese over it, then cover with the rest and press down firmly.',
      'Bake at 190°C for 30 to 35 minutes, until the top is deep gold. If it is pale, it will fall apart when you turn it out.',
      'Turn it out onto a tray, pour the warm syrup over the hot pastry, scatter the almonds, and leave 10 minutes before cutting.'],
    'ar': [
      'ابشر الجبنة وانقعها في ماء بارد ٣٠ دقيقة مع تغيير الماء مرتين. هذه هي الخطوة التي تحدد حلوة الكنافة أو مالحة.',
      'اغلِ ٢٠٠ غ من السكر مع ٢٠٠ مل ماء وعصير الليمون ٦ دقائق حتى يغطي الملعقة، واتركه دافئًا.',
      'افرك السميد بالزبدة المذابة بين راحتيك حتى تتغطى كل خصلة ويتماسك الخليط عند ضغطه.',
      'اضغط نصف السميد في صينية مدهونة، وافرد الجبنة المصفاة فوقه، ثم غطّه بالباقي واضغط بقوة.',
      'اخبز على ١٩٠°م ٣٠ إلى ٣٥ دقيقة حتى يصير الوجه ذهبيًا غامقًا. الوجه الشاحب يتفتت عند قلبه.',
      'اقلبها في صينية واسكب القطر الدافئ على العجين الساخن ورشّ اللوز واتركها ١٠ دقائق قبل التقطيع.']},
  tips={'en': 'Soak the cheese. Unsalted akkawi still holds brine, and without the soak the syrup fights the salt and neither wins.',
        'ar': 'انقع الجبنة. الأكاوي غير المملح يبقى فيه محلول ملحي، وبدون النقع يتصارع القطر مع الملح ولا ينتصر أحدهما.'},
  leftover={'en': 'Keeps 2 days chilled. Reheat in a hot oven 8 minutes to bring the top back; a microwave leaves it rubbery.',
            'ar': 'تبقى يومين في الثلاجة. سخّنها في فرن ساخن ٨ دقائق ليعود الوجه؛ الميكروويف يجعلها مطاطية.'},
  allergens=['gluten', 'dairy', 'nuts'],
)

problems = []
for r in new:
    if r['id'] in have: problems.append(f"{r['id']} exists")
    for i in r['ingredients']:
        if i['id'] not in ing: problems.append(f"{r['id']}: unknown ingredient {i['id']}")
        if i['unit'] not in units: problems.append(f"{r['id']}: unknown unit {i['unit']}")
    dup = [k for k, v in collections.Counter(i['id'] for i in r['ingredients']).items() if v > 1]
    if dup: problems.append(f"{r['id']}: duplicate {dup}")
    if len(r['steps']['en']) != len(r['steps']['ar']): problems.append(f"{r['id']}: step counts differ")
    for a in r['allergens']:
        if a not in allergens_ok: problems.append(f"{r['id']}: allergen {a}")
    for t in r['tags']:
        if t not in tags_ok: problems.append(f"{r['id']}: new tag {t}")
    for k in ('name', 'desc', 'tips', 'leftover'):
        if not r[k]['en'] or not r[k]['ar']: problems.append(f"{r['id']}: empty {k}")

if problems:
    print('REFUSED:')
    for p in problems: print(' -', p)
    raise SystemExit(1)

rs.extend(new)
json.dump(rs, open(P, 'w'), ensure_ascii=False, indent=2)
open(P, 'a').write('\n')
print('recipes now', len(rs))
print('steps total', sum(len(r['steps']['en']) for r in rs))
print('two-night pots', [r['id'] for r in rs if r['covers'] == 2])
