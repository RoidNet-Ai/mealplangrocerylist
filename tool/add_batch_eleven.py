import json, collections

P = 'assets/data/recipes_all.json'
rs = json.load(open(P))
have = {r['id'] for r in rs}
ing = set(json.load(open('assets/data/ingredients.json')))
units = {'bunch', 'can', 'clove', 'g', 'ml', 'piece', 'pinch', 'tbsp', 'tsp'}
allergens_ok = {'dairy', 'eggs', 'fish', 'gluten', 'nuts', 'sesame', 'shellfish'}
tags_ok = {t for r in rs for t in r['tags']} | {'dessert', 'shellfish'}

new = []
def R(**kw): new.append(kw)

R(
  id='masgouf',
  name={'en': 'Masgouf', 'ar': 'مسگوف'},
  desc={'en': 'Fish butterflied flat, rubbed with tamarind-sour paste, and grilled skin up over high heat until the skin blisters and the flesh steams.',
        'ar': 'سمك مفتوح مفروش، يُفرك بمعجون حامض ويُشوى على حرارة عالية حتى تتقرح القشرة ويتبخر اللب.'},
  cuisine='iraqi', tags=['fish', 'grill', 'tray'], baseServings=4, covers=1,
  prepMin=20, cookMin=25, difficulty='medium',
  ingredients=[{'id': 'white_fish', 'qty': 1000, 'unit': 'g'}, {'id': 'tomato', 'qty': 3, 'unit': 'piece'},
               {'id': 'tomato_paste', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'pomegranate_molasses', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'garlic', 'qty': 5, 'unit': 'clove'}, {'id': 'olive_oil', 'qty': 5, 'unit': 'tbsp'},
               {'id': 'cumin', 'qty': 1, 'unit': 'tsp'}, {'id': 'coriander_ground', 'qty': 1, 'unit': 'tsp'},
               {'id': 'chili_flakes', 'qty': 1, 'unit': 'tsp'}, {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
               {'id': 'lemon', 'qty': 2, 'unit': 'piece'}, {'id': 'parsley', 'qty': 1, 'unit': 'bunch'}],
  steps={'en': [
      'Ask for the fish butterflied: opened flat, skin on, backbone out. A whole fish cooks unevenly on a grill.',
      'Score the flesh side three times and salt it, then leave it 15 minutes and wipe the water off. That water is what makes the skin stick.',
      'Mix the tomato paste, pomegranate molasses, crushed garlic, cumin, ground coriander, chili flakes and oil into a thick paste.',
      'Rub the paste into the flesh side only. The skin stays bare so it can blister against the heat.',
      'Grill skin side up over high heat 18 to 22 minutes without turning, until the skin is blistered and a knife slides in at the thickest point.',
      'Squeeze the lemon over, scatter the parsley, and serve with the sliced tomato and bread.'],
    'ar': [
      'اطلب السمك مفتوحًا مفروشًا: الجلد عليه والعمود الفقري منزوع. السمك الكامل ينضج بشكل غير متساوٍ على الشواية.',
      'اشقّ جهة اللحم ثلاث مرات وملّحها، واتركها ١٥ دقيقة ثم امسح الماء. ذلك الماء يجعل الجلد يلتصق.',
      'اخلط معجون الطماطم ودبس الرمان والثوم المدقوق والكمون والكزبرة المطحونة والشطة والزيت حتى يصير معجونًا كثيفًا.',
      'افرك المعجون في جهة اللحم فقط. الجلد يبقى عاريًا حتى يتقرح من الحرارة.',
      'اشوِ من جهة الجلد على حرارة عالية ١٨ إلى ٢٢ دقيقة دون تقليب حتى تتقرح القشرة وتدخل السكين عند أسمك نقطة.',
      'اعصر الليمون فوقه ورشّ البقدونس وقدّمه مع الطماطم المشرحة والخبز.']},
  tips={'en': 'Dry skin and no turning. Masgouf is grilled from one side against a hot fire, and every time you turn it you lose the crackle.',
        'ar': 'جلد جاف وبلا تقليب. المسگوف يُشوى من جهة واحدة أمام نار عالية، وكل تقليب يفقده القصف.'},
  leftover={'en': 'Keeps 2 days chilled. The skin never comes back, so flake the flesh into rice or a salad rather than reheating it whole.',
            'ar': 'يبقى يومين في الثلاجة. الجلد لا يعود، فافتت اللحم في أرز أو سلطة بدل تسخينه كاملًا.'},
  allergens=['fish'],
  cookSafety={'en': 'Fish needs 63°C at the thickest point and must flake away from the bone. Because it is grilled from one side, check the middle rather than the surface.',
              'ar': 'يحتاج السمك ٦٣°م عند أسمك نقطة ويجب أن يتفتت عن العظم. ولأنه يُشوى من جهة واحدة فافحص الوسط لا السطح.'},
)

R(
  id='imam_bayildi',
  name={'en': 'Imam Bayildi', 'ar': 'إمام بايلدي'},
  desc={'en': 'Aubergines hollowed and stuffed with onion, garlic and tomato, then baked slowly in olive oil until they collapse.',
        'ar': 'باذنجان يُجوّف ويُحشى بالبصل والثوم والطماطم، ثم يُخبز ببطء في زيت الزيتون حتى ينهار.'},
  cuisine='turkish', tags=['vegetarian', 'baked', 'tray', 'budget'], baseServings=4, covers=1,
  prepMin=20, cookMin=50, difficulty='medium',
  ingredients=[{'id': 'eggplant', 'qty': 4, 'unit': 'piece'}, {'id': 'onion', 'qty': 2, 'unit': 'piece'},
               {'id': 'garlic', 'qty': 6, 'unit': 'clove'}, {'id': 'tomato', 'qty': 5, 'unit': 'piece'},
               {'id': 'tomato_paste', 'qty': 1, 'unit': 'tbsp'}, {'id': 'olive_oil', 'qty': 120, 'unit': 'ml'},
               {'id': 'sugar', 'qty': 1, 'unit': 'tsp'}, {'id': 'parsley', 'qty': 1, 'unit': 'bunch'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'black_pepper', 'qty': 1, 'unit': 'tsp'}],
  steps={'en': [
      'Peel the aubergines in stripes, slit each lengthways and scoop out some flesh, leaving walls thick enough to hold.',
      'Salt them and leave 15 minutes, then pat dry. This is what stops them drinking the whole bottle of oil.',
      'Soften the sliced onion in half the oil 10 minutes, add the garlic and the chopped aubergine flesh, then the tomato, tomato paste, sugar, salt and pepper, and cook 10 minutes.',
      'Fill the aubergines, lay them in a tray, and pour the rest of the oil and 100 ml water around them.',
      'Cover with foil and bake at 180°C for 30 minutes, then uncovered 15 minutes, until a knife goes through with no resistance.',
      'Cool in the tray and serve at room temperature with the parsley and bread. This dish is better cold than hot.'],
    'ar': [
      'قشّر الباذنجان خطوطًا، واشقّه طوليًا، وانزع بعض اللب مع إبقاء جدران سميكة تحفظ الحشوة.',
      'ملّحه واتركه ١٥ دقيقة ثم جففه. هذا ما يمنعه من شرب زجاجة الزيت كلها.',
      'ليّن البصل المشرح في نصف الزيت ١٠ دقائق، وأضف الثوم ولب الباذنجان المفروم، ثم الطماطم ومعجون الطماطم والسكر والملح والفلفل، واطه ١٠ دقائق.',
      'احشِ الباذنجان ورتبه في صينية، واسكب حوله بقية الزيت و١٠٠ مل ماء.',
      'غطّه بورق ألمنيوم واخبز على ١٨٠°م ٣٠ دقيقة، ثم مكشوفًا ١٥ دقيقة حتى تدخل السكين بلا مقاومة.',
      'اتركه يبرد في الصينية وقدّمه بحرارة الغرفة مع البقدونس والخبز. هذا الطبق أفضل باردًا من ساخن.']},
  tips={'en': 'The water in the tray is not a mistake. Without it the oil fries the aubergine instead of braising it.',
        'ar': 'الماء في الصينية ليس خطأ. بدونه يقلي الزيت الباذنجان بدل أن يطهوه ببطء.'},
  leftover={'en': 'Keeps 3 days chilled and is better the next day, which is how it is meant to be eaten.',
            'ar': 'يبقى ٣ أيام في الثلاجة وهو أفضل في اليوم التالي، وهكذا يُقصد أن يؤكل.'},
  allergens=[],
)

R(
  id='lentil_pasta_pot',
  name={'en': 'Lentils with Pasta', 'ar': 'عدس بالمعكرونة'},
  desc={'en': 'Brown lentils cooked with onion and cumin, small pasta dropped in at the end: the cheapest pot in the book and one of the best.',
        'ar': 'عدس بني يُطهى مع البصل والكمون، وتُضاف معكرونة صغيرة في النهاية: أرخص طنجرة في الكتاب ومن أطيبها.'},
  cuisine='levantine', tags=['vegetarian', 'legumes', 'budget', 'one-pot', 'comfort'], baseServings=6, covers=2,
  prepMin=10, cookMin=35, difficulty='easy',
  ingredients=[{'id': 'lentils_brown', 'qty': 300, 'unit': 'g'}, {'id': 'pasta_small', 'qty': 150, 'unit': 'g'},
               {'id': 'onion', 'qty': 2, 'unit': 'piece'}, {'id': 'garlic', 'qty': 4, 'unit': 'clove'},
               {'id': 'cumin', 'qty': 2, 'unit': 'tsp'}, {'id': 'tomato_paste', 'qty': 1, 'unit': 'tbsp'},
               {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'}, {'id': 'lemon', 'qty': 1, 'unit': 'piece'},
               {'id': 'salt', 'qty': 2, 'unit': 'tsp'}, {'id': 'chili_flakes', 'qty': 1, 'unit': 'pinch'}],
  steps={'en': [
      'Rinse the lentils and put them in a pot with 1.5 litres water. Boil 20 minutes, skimming the foam.',
      'While they cook, brown the chopped onion hard in the oil, 12 minutes, until the edges are dark. That browning is the flavour.',
      'Add the garlic, cumin, chili flakes and tomato paste to the onion and stir 1 minute.',
      'Tip the onion into the lentils, add the pasta and the salt, and cook 10 minutes more, until the pasta is soft and the lentils have started to break.',
      'It should be thick enough to eat with bread. If it tightens, add hot water, not cold.',
      'Squeeze the lemon in at the table, and serve with bread and raw onion if you like it sharp.'],
    'ar': [
      'اغسل العدس وضعه في طنجرة مع ١٫٥ لتر ماء. اغلِ ٢٠ دقيقة مع نزع الرغوة.',
      'أثناء ذلك، حمّر البصل المفروم بقوة في الزيت ١٢ دقيقة حتى تغمق حوافه. ذلك التحمير هو النكهة.',
      'أضف الثوم والكمون والشطة ومعجون الطماطم إلى البصل وحرّك دقيقة.',
      'اسكب البصل في العدس وأضف المعكرونة والملح واطه ١٠ دقائق أخرى حتى تلين المعكرونة ويبدأ العدس بالتفتت.',
      'يجب أن تكون كثيفة بما يكفي لأكلها بالخبز. إن ثقلت أضف ماء ساخنًا لا باردًا.',
      'اعصر الليمون على المائدة، وقدّمها مع الخبز والبصل النيء إن أحببت الحدة.']},
  tips={'en': 'Brown the onion properly. Skip that and the pot tastes like boiled lentils, which is exactly what people dislike about it.',
        'ar': 'حمّر البصل حقًا. إن تجاوزت ذلك صار طعم الطنجرة عدسًا مسلوقًا، وهو بالضبط ما يكرهه الناس فيه.'},
  leftover={'en': 'Keeps 3 days chilled and sets solid. Loosen with hot water as you reheat it, a spoonful at a time.',
            'ar': 'تبقى ٣ أيام في الثلاجة وتتماسك تمامًا. خففها بماء ساخن عند التسخين ملعقة بعد ملعقة.'},
  allergens=['gluten'],
)

R(
  id='labneh_plate',
  name={'en': 'Labneh with Zaatar', 'ar': 'لبنة بالزعتر'},
  desc={'en': 'Strained yogurt spread on a plate with zaatar, oil, cucumber, olives and bread: a breakfast that takes five minutes.',
        'ar': 'لبنة مفروشة في طبق مع زعتر وزيت وخيار وزيتون وخبز: فطور لا يستغرق خمس دقائق.'},
  cuisine='levantine', tags=['breakfast', 'no-cook', 'quick', 'vegetarian'], baseServings=2, covers=1,
  prepMin=5, cookMin=0, difficulty='easy',
  ingredients=[{'id': 'labneh', 'qty': 300, 'unit': 'g'}, {'id': 'zaatar', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'}, {'id': 'cucumber', 'qty': 1, 'unit': 'piece'},
               {'id': 'tomato', 'qty': 2, 'unit': 'piece'}, {'id': 'green_olives', 'qty': 80, 'unit': 'g'},
               {'id': 'mint_fresh', 'qty': 15, 'unit': 'g'}, {'id': 'pita_bread', 'qty': 2, 'unit': 'piece'},
               {'id': 'sumac', 'qty': 1, 'unit': 'tsp'}],
  steps={'en': [
      'Spread the labneh on a plate with the back of a spoon, leaving a hollow in the middle.',
      'Mix the zaatar with the oil and pour it into the hollow.',
      'Slice the cucumber and tomato, and put them at the edge of the plate with the olives.',
      'Scatter the mint and a pinch of sumac over the labneh.',
      'Warm the bread and serve it whole, to tear at the table.'],
    'ar': [
      'افرد اللبنة في طبق بظهر الملعقة مع ترك حفرة في الوسط.',
      'اخلط الزعتر مع الزيت واسكبه في الحفرة.',
      'اشرح الخيار والطماطم وضعهما على حافة الطبق مع الزيتون.',
      'رشّ النعنع ورشة سماق على اللبنة.',
      'سخّن الخبز وقدّمه كاملًا ليُقطع على المائدة.']},
  tips={'en': 'Zaatar in oil, not sprinkled dry on top. Dry zaatar sits on the surface; mixed with oil it coats every dip of bread.',
        'ar': 'الزعتر في الزيت لا مرشوشًا جافًا. الزعتر الجاف يبقى على السطح؛ ومخلوطًا بالزيت يغلف كل غمسة خبز.'},
  leftover={'en': 'Best straight away. Mixed zaatar and oil keeps 3 days in a jar, and the vegetables keep separately.',
            'ar': 'أفضل ما يكون فورًا. الزعتر المخلوط بالزيت يبقى ٣ أيام في مرطبان، والخضار تُحفظ منفصلة.'},
  allergens=['dairy', 'gluten', 'sesame'],
)

R(
  id='bint_al_sahn',
  name={'en': 'Bint al-Sahn', 'ar': 'بنت الصحن'},
  desc={'en': 'Yemeni layered pastry brushed with butter and honey, baked until the layers separate, then soaked in more honey.',
        'ar': 'عجين يمني مطوي يُدهن بالزبدة والعسل ويُخبز حتى تنفصل طبقاته، ثم يُشرّب بعسل أكثر.'},
  cuisine='yemeni', tags=['dessert', 'baked', 'comfort', 'batch'], baseServings=6, covers=1,
  prepMin=30, cookMin=30, difficulty='medium',
  ingredients=[{'id': 'flour', 'qty': 400, 'unit': 'g'}, {'id': 'yeast', 'qty': 7, 'unit': 'g'},
               {'id': 'eggs', 'qty': 1, 'unit': 'piece'}, {'id': 'butter', 'qty': 150, 'unit': 'g'},
               {'id': 'honey', 'qty': 200, 'unit': 'ml'}, {'id': 'sugar', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'sesame', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'cinnamon', 'qty': 1, 'unit': 'tsp'}],
  steps={'en': [
      'Mix the flour, yeast, sugar, salt, egg and 200 ml warm water into a soft dough and knead 10 minutes. Rest it 1 hour.',
      'Divide into six balls and roll each one out as thin as you can on a floured cloth. Thin is the whole dish.',
      'Brush each sheet with melted butter, fold it in thirds, then in thirds the other way, and press it flat into a buttered tray.',
      'Brush the top with butter, scatter the sesame, and score the surface in a diamond pattern.',
      'Bake at 200°C for 25 to 30 minutes, until the layers have lifted and the top is deep gold.',
      'Warm the honey with the cinnamon and pour it over the hot pastry, then leave it 15 minutes so it soaks in. Serve warm, torn by hand.'],
    'ar': [
      'اخلط الطحين والخميرة والسكر والملح والبيضة و٢٠٠ مل ماء فاتر حتى يصير عجينًا طريًا واعجن ١٠ دقائق. اتركه ساعة.',
      'اقسمه ست كرات وافرد كل واحدة رقيقة جدًا على قماش مطحون. الرقة هي الطبق كله.',
      'ادهن كل ورقة بالزبدة المذابة واطوِها ثلاثًا ثم ثلاثًا في الاتجاه الآخر، واضغطها مفرودة في صينية مدهونة.',
      'ادهن الوجه بالزبدة ورشّ السمسم واقطع السطح معينات.',
      'اخبز على ٢٠٠°م ٢٥ إلى ٣٠ دقيقة حتى ترتفع الطبقات ويصير الوجه ذهبيًا غامقًا.',
      'سخّن العسل مع القرفة واسكبه على العجين الساخن واتركه ١٥ دقيقة ليتشربه. قدّمه دافئًا مقطوعًا باليد.']},
  tips={'en': 'Butter between every fold. The layers only separate because there is butter holding them apart.',
        'ar': 'زبدة بين كل طية. الطبقات تنفصل فقط لأن هناك زبدة تفصل بينها.'},
  leftover={'en': 'Keeps 3 days in a tin and softens. Warm it in a low oven 8 minutes before serving.',
            'ar': 'يبقى ٣ أيام في علبة ويلين. سخّنه في فرن هادئ ٨ دقائق قبل التقديم.'},
  allergens=['gluten', 'dairy', 'eggs', 'sesame'],
)

R(
  id='bamia_bzeit',
  name={'en': 'Okra in Oil', 'ar': 'بامية بزيت'},
  desc={'en': 'Okra cooked with tomato, garlic and coriander in olive oil, without meat: the version that has to be good, because nothing hides behind it.',
        'ar': 'بامية تُطهى بالطماطم والثوم والكزبرة في زيت الزيتون بلا لحم: النسخة التي يجب أن تكون جيدة، لأنه لا شيء يختبئ خلفها.'},
  cuisine='levantine', tags=['vegetarian', 'green', 'budget', 'one-pot'], baseServings=4, covers=1,
  prepMin=10, cookMin=30, difficulty='easy',
  ingredients=[{'id': 'okra', 'qty': 700, 'unit': 'g'}, {'id': 'tomato', 'qty': 4, 'unit': 'piece'},
               {'id': 'tomato_paste', 'qty': 1, 'unit': 'tbsp'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'garlic', 'qty': 6, 'unit': 'clove'}, {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'},
               {'id': 'coriander_ground', 'qty': 1, 'unit': 'tsp'}, {'id': 'olive_oil', 'qty': 5, 'unit': 'tbsp'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
               {'id': 'chili_flakes', 'qty': 1, 'unit': 'pinch'}],
  steps={'en': [
      'Top and tail the okra without cutting into the pod, and wipe it dry. Wet okra turns to strings.',
      'Fry the okra in half the oil over high heat 4 minutes, then lift it out. This keeps the pods whole and takes the slime out.',
      'In the same pot, soften the onion 8 minutes, then add the garlic, ground coriander, chili flakes and tomato paste for 1 minute.',
      'Add the chopped tomato and 150 ml water and simmer 10 minutes, then return the okra and add the salt.',
      'Cook uncovered 10 minutes, no stirring: shake the pot instead. Stirring breaks the pods and releases the slime.',
      'Stir in the chopped coriander and the lemon juice off the heat, and serve with bread or rice.'],
    'ar': [
      'اقتطع طرفي البامية دون أن تقطع القرن، وامسحها جافة. البامية المبللة تصير خيوطًا.',
      'اقلي البامية في نصف الزيت على حرارة عالية ٤ دقائق ثم ارفعها. هذا يحفظ القرون ويزيل اللزوجة.',
      'في الطنجرة نفسها ليّن البصل ٨ دقائق، ثم أضف الثوم والكزبرة المطحونة والشطة ومعجون الطماطم دقيقة واحدة.',
      'أضف الطماطم المفرومة و١٥٠ مل ماء واتركها ١٠ دقائق، ثم أعد البامية وأضف الملح.',
      'اطهها ١٠ دقائق دون غطاء وبلا تحريك: حرّك الطنجرة بدلًا من ذلك. التحريك يكسر القرون ويطلق اللزوجة.',
      'قلّب فيها الكزبرة المفرومة وعصير الليمون بعيدًا عن النار، وقدّمها مع الخبز أو الأرز.']},
  tips={'en': 'Fry the okra first and do not stir the pot afterwards. Those two things are the difference between okra and slime.',
        'ar': 'اقلي البامية أولًا ولا تحرّك الطنجرة بعدها. هذان الفرق بين بامية ولزوجة.'},
  leftover={'en': 'Keeps 3 days chilled and is good cold. Reheat gently; a hard boil breaks the pods.',
            'ar': 'تبقى ٣ أيام في الثلاجة وهي جيدة باردة. سخّنها بهدوء؛ الغليان القوي يكسر القرون.'},
  allergens=[],
)

R(
  id='sambousek',
  name={'en': 'Sambousek', 'ar': 'سمبوسك'},
  desc={'en': 'Half-moon pastries filled with spiced mince and pine nuts, fried until the edges bubble: the thing that disappears first at any table.',
        'ar': 'فطائر هلالية محشوة بلحمة مفرومة مبهّرة وصنوبر، تُقلى حتى تفور حوافها: أول ما يختفي من أي مائدة.'},
  cuisine='levantine', tags=['beef', 'batch', 'bread'], baseServings=6, covers=1,
  prepMin=60, cookMin=25, difficulty='medium',
  ingredients=[{'id': 'flour', 'qty': 400, 'unit': 'g'}, {'id': 'butter', 'qty': 60, 'unit': 'g'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'beef_mince', 'qty': 400, 'unit': 'g'},
               {'id': 'onion', 'qty': 1, 'unit': 'piece'}, {'id': 'pine_nuts', 'qty': 50, 'unit': 'g'},
               {'id': 'seven_spice', 'qty': 1, 'unit': 'tsp'}, {'id': 'black_pepper', 'qty': 1, 'unit': 'tsp'},
               {'id': 'sumac', 'qty': 1, 'unit': 'tsp'}, {'id': 'lemon', 'qty': 1, 'unit': 'piece'},
               {'id': 'vegetable_oil', 'qty': 500, 'unit': 'ml'}],
  steps={'en': [
      'Rub the flour, salt and softened butter together, add 150 ml warm water and knead 8 minutes into a firm dough. Rest it 30 minutes.',
      'Brown the mince with the chopped onion, then add the seven spice, pepper and pine nuts and cook 8 minutes. Cool it completely: hot filling melts the pastry.',
      'Roll the dough thin and cut 10 cm rounds. Keep the rest covered while you work, or it dries and cracks.',
      'Put a spoonful on each round, fold into a half moon, and crimp the edge hard with a fork or your thumb.',
      'Fry in oil at 175°C, a few at a time, 3 minutes, until the edges bubble and turn gold.',
      'Drain on a rack, dust with sumac, and serve with lemon.'],
    'ar': [
      'افرك الطحين والملح والزبدة اللينة معًا، وأضف ١٥٠ مل ماء فاتر واعجن ٨ دقائق حتى يصير عجينًا متماسكًا. اتركه ٣٠ دقيقة.',
      'حمّر اللحمة مع البصل المفروم، ثم أضف البهارات السبع والفلفل والصنوبر واطه ٨ دقائق. برّده تمامًا: الحشوة الساخنة تذيب العجين.',
      'افرد العجين رقيقًا واقطع دوائر ١٠ سم. غطِّ الباقي أثناء العمل وإلا جف وتشقق.',
      'ضع ملعقة على كل دائرة واطوِها هلالًا، واضغط الحافة بقوة بالشوكة أو بالإبهام.',
      'اقلها في الزيت على ١٧٥°م، بضع حبات في المرة، ٣ دقائق حتى تفور الحواف وتصفرّ.',
      'صفّها على شبكة ورشّ السماق وقدّمها مع الليمون.']},
  tips={'en': 'Cool the filling before it meets the dough, and crimp harder than feels necessary. A loose edge opens in the oil and the pastry fills with it.',
        'ar': 'برّد الحشوة قبل أن تلتقي بالعجين، واضغط الحافة أقوى مما يبدو لازمًا. الحافة الرخوة تنفتح في الزيت وتمتلئ الفطيرة به.'},
  leftover={'en': 'Keeps 2 days chilled and 3 months frozen before frying. Reheat in a hot oven 8 minutes; they will not be as crisp as fresh.',
            'ar': 'تبقى يومين في الثلاجة و٣ أشهر مجمدة قبل القلي. سخّنها في فرن ساخن ٨ دقائق؛ لن تكون بقصف الطازجة.'},
  allergens=['gluten', 'dairy', 'nuts'],
  cookSafety={'en': 'The mince must reach 71°C while it browns, and it has to cool before filling: warm filling in raw pastry is where the risk comes back.',
              'ar': 'يجب أن تصل اللحمة إلى ٧١°م أثناء التحمير، ويجب أن تبرد قبل الحشو: الحشوة الدافئة في عجين نيء هي حيث تعود المخاطرة.'},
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
    if r['covers'] == 2 and r['baseServings'] < 6:
        problems.append(f"{r['id']}: covers 2 but only {r['baseServings']} servings")

if problems:
    print('REFUSED:')
    for p in problems: print(' -', p)
    raise SystemExit(1)

rs.extend(new)
json.dump(rs, open(P, 'w'), ensure_ascii=False, indent=2)
open(P, 'a').write('\n')
print('recipes now', len(rs))
print('steps total', sum(len(r['steps']['en']) for r in rs))
print('two-night pots', sum(1 for r in rs if r['covers'] == 2), 'of', len(rs))
