import json, collections

P = 'assets/data/recipes_all.json'
rs = json.load(open(P))
have = {r['id'] for r in rs}
ing = set(json.load(open('assets/data/ingredients.json')))
units = {'bunch', 'can', 'clove', 'g', 'ml', 'piece', 'pinch', 'tbsp', 'tsp'}
allergens_ok = {'dairy', 'eggs', 'fish', 'gluten', 'nuts', 'sesame', 'shellfish'}
# Two tags this batch adds on purpose: the library had no dessert and no
# seafood tag, and search reads tags, so a sweet dish or a shrimp dish was
# unfindable by category. Named here rather than widened silently.
tags_ok = {t for r in rs for t in r['tags']} | {'dessert', 'shellfish'}

new = []
def R(**kw): new.append(kw)

R(
  id='shrimp_tomato_pot',
  name={'en': 'Shrimp in Tomato', 'ar': 'جمبري بالطماطم'},
  desc={'en': 'Shrimp turned in garlic and chili, then simmered five minutes in tomato: long enough to cook, short enough to stay tender.',
        'ar': 'جمبري يُقلّب بالثوم والشطة ثم يُترك خمس دقائق في الطماطم: وقت يكفي للنضج ولا يزيد فيقسو.'},
  cuisine='levantine', tags=['shellfish', 'quick', 'one-pot'], baseServings=4, covers=1,
  prepMin=10, cookMin=15, difficulty='easy',
  ingredients=[{'id': 'shrimp', 'qty': 600, 'unit': 'g'}, {'id': 'tomato', 'qty': 5, 'unit': 'piece'},
               {'id': 'garlic', 'qty': 5, 'unit': 'clove'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'tomato_paste', 'qty': 1, 'unit': 'tbsp'}, {'id': 'chili_flakes', 'qty': 1, 'unit': 'tsp'},
               {'id': 'cumin', 'qty': 1, 'unit': 'tsp'}, {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}, {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}],
  steps={'en': [
      'Peel the shrimp if they are not peeled, and dry them. Wet shrimp steam instead of searing.',
      'Soften the chopped onion in the oil 6 minutes, then add the garlic, chili flakes and cumin for 1 minute.',
      'Add the chopped tomato and the tomato paste and simmer 10 minutes, until the sauce is thick and no longer watery.',
      'Add the shrimp and cook 4 to 5 minutes only, until they curl and turn opaque. Every extra minute makes them rubbery.',
      'Stir in the coriander and the lemon juice off the heat, and serve with rice or bread.'],
    'ar': [
      'انزع قشر الجمبري إن لم يكن مقشرًا وجففه. الجمبري المبلل يتبخر بدل أن يتحمّر.',
      'ليّن البصل المفروم في الزيت ٦ دقائق، ثم أضف الثوم والشطة والكمون دقيقة واحدة.',
      'أضف الطماطم المفرومة ومعجون الطماطم واتركها ١٠ دقائق حتى تتكاثف الصلصة ولا تبقى مائية.',
      'أضف الجمبري واطهه ٤ إلى ٥ دقائق فقط حتى يلتوي ويصير معتمًا. كل دقيقة زائدة تجعله مطاطيًا.',
      'قلّب فيه الكزبرة وعصير الليمون بعيدًا عن النار، وقدّمه مع الأرز أو الخبز.']},
  tips={'en': 'The sauce goes on first and the shrimp go in last. A shrimp cooked in a thin sauce turns to rubber while the sauce reduces.',
        'ar': 'الصلصة أولًا والجمبري آخرًا. الجمبري المطبوخ في صلصة رقيقة يصير مطاطيًا قبل أن تتكاثف الصلصة.'},
  leftover={'en': 'Keeps 1 day chilled, and reheating tightens the shrimp: eat it cold with bread rather than heating it again.',
            'ar': 'يبقى يومًا في الثلاجة، والتسخين يشد الجمبري: كله باردًا مع الخبز بدل إعادة تسخينه.'},
  allergens=['shellfish'],
  cookSafety={'en': 'Shrimp are done when they are opaque all the way through and curl into a C. Keep them chilled until the moment they go in the pan.',
              'ar': 'ينضج الجمبري عندما يصير معتمًا من كل جهاته ويلتوي على شكل حرف C. أبقِه مبردًا حتى لحظة دخوله المقلاة.'},
)

R(
  id='grilled_chicken_thighs',
  name={'en': 'Grilled Chicken Thighs', 'ar': 'فخاد دجاج مشوية'},
  desc={'en': 'Thighs left in yogurt, garlic and paprika for a few hours, then grilled skin down until the fat runs and the skin crackles.',
        'ar': 'فخاد تُترك في اللبن والثوم والبابريكا ساعات، ثم تُشوى من جهة الجلد حتى يسيل الشحم ويتقصف الجلد.'},
  cuisine='levantine', tags=['chicken', 'grill', 'batch'], baseServings=4, covers=1,
  prepMin=15, cookMin=30, difficulty='easy',
  ingredients=[{'id': 'chicken_thighs', 'qty': 900, 'unit': 'g'}, {'id': 'yogurt', 'qty': 200, 'unit': 'g'},
               {'id': 'garlic', 'qty': 4, 'unit': 'clove'}, {'id': 'paprika', 'qty': 2, 'unit': 'tsp'},
               {'id': 'cumin', 'qty': 1, 'unit': 'tsp'}, {'id': 'seven_spice', 'qty': 1, 'unit': 'tsp'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}, {'id': 'olive_oil', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'black_pepper', 'qty': 1, 'unit': 'tsp'}],
  steps={'en': [
      'Mix the yogurt, crushed garlic, paprika, cumin, seven spice, lemon juice, oil, salt and pepper.',
      'Slash each thigh twice through the thickest part, so the marinade reaches the meat and not only the skin.',
      'Turn the thighs in the marinade, cover, and leave 3 hours in the fridge or overnight. Yogurt tenderises; two days makes the meat soft and chalky.',
      'Grill skin side down over medium heat 15 minutes, then turn and give it another 12 to 15 minutes.',
      'Finish skin side up over higher heat for 3 minutes to crisp, and rest 5 minutes before serving.'],
    'ar': [
      'اخلط اللبن والثوم المدقوق والبابريكا والكمون والبهارات السبع وعصير الليمون والزيت والملح والفلفل.',
      'اشقّ كل فخدة شقين في أسمك جزء، حتى يصل التتبيل إلى اللحم لا إلى الجلد فقط.',
      'قلّب الفخاد في التتبيلة وغطّها واتركها ٣ ساعات في الثلاجة أو ليلة كاملة. اللبن يطرّي؛ ويومان يجعلان اللحم طريًا وطباشيريًا.',
      'اشوِ من جهة الجلد على نار متوسطة ١٥ دقيقة، ثم اقلب وأعطها ١٢ إلى ١٥ دقيقة أخرى.',
      'أنهِ من جهة الجلد على نار أعلى ٣ دقائق ليتقصف، واتركها ٥ دقائق قبل التقديم.']},
  tips={'en': 'Skin down first, on medium. Starting skin up curls the thigh and the skin never touches the grill, so it never crisps.',
        'ar': 'الجلد أولًا على نار متوسطة. البدء بالجلد لأعلى يلوّي الفخدة فلا يلمس الجلد الشواية ولا يتقصف أبدًا.'},
  leftover={'en': 'Keeps 3 days chilled and slices into sandwiches better than it reheats. Hot oven 6 minutes if you want it warm.',
            'ar': 'تبقى ٣ أيام في الثلاجة وتُقطع في السندويش أفضل من إعادة تسخينها. فرن ساخن ٦ دقائق إن أردتها دافئة.'},
  allergens=['dairy'],
  cookSafety={'en': 'Chicken must reach 74°C at the bone. Check the thickest thigh, not the smallest, and never judge by colour alone.',
              'ar': 'يجب أن يصل الدجاج إلى ٧٤°م عند العظم. افحص أسمك فخدة لا أصغرها، ولا تحكم باللون وحده.'},
)

R(
  id='chicken_lentil_pot',
  name={'en': 'Chicken and Lentil Pot', 'ar': 'دجاج وعدس'},
  desc={'en': 'Chicken thighs and brown lentils cooked down with onion and cumin until the lentils fall apart: one pot, two nights.',
        'ar': 'فخاد دجاج وعدس بني تُطهى مع البصل والكمون حتى يتفتت العدس: طنجرة واحدة وليلتان.'},
  cuisine='levantine', tags=['chicken', 'legumes', 'one-pot', 'budget', 'comfort'], baseServings=6, covers=2,
  prepMin=15, cookMin=50, difficulty='easy',
  ingredients=[{'id': 'chicken_thighs', 'qty': 800, 'unit': 'g'}, {'id': 'lentils_brown', 'qty': 300, 'unit': 'g'},
               {'id': 'onion', 'qty': 2, 'unit': 'piece'}, {'id': 'garlic', 'qty': 4, 'unit': 'clove'},
               {'id': 'carrot', 'qty': 2, 'unit': 'piece'}, {'id': 'celery', 'qty': 2, 'unit': 'piece'},
               {'id': 'cumin', 'qty': 2, 'unit': 'tsp'}, {'id': 'bay_leaf', 'qty': 2, 'unit': 'piece'},
               {'id': 'tomato_paste', 'qty': 1, 'unit': 'tbsp'}, {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}, {'id': 'salt', 'qty': 2, 'unit': 'tsp'}],
  steps={'en': [
      'Rinse the lentils and pick them over. A stone in a bowl of lentils is the one thing nobody forgives.',
      'Brown the chicken thighs in the oil, skin side down, 8 minutes, then lift them out. That browning is the whole flavour of the pot.',
      'Soften the chopped onion, carrot and celery in the same pot 8 minutes, then add the garlic, cumin and tomato paste for 1 minute.',
      'Add the lentils, bay leaves, the chicken and 1.5 litres water. Simmer 35 to 40 minutes, until the lentils are soft and the chicken is cooked through.',
      'Lift the chicken out, pull the meat off the bones and return it, or leave the thighs whole if you are eating them tonight.',
      'Salt at the end, squeeze in the lemon, and serve with bread or rice.'],
    'ar': [
      'اغسل العدس وافرزه. حجر في طبق عدس هو الشيء الوحيد الذي لا يُغتفر.',
      'حمّر الفخاد في الزيت من جهة الجلد ٨ دقائق ثم ارفعها. ذلك التحمير هو كل نكهة الطنجرة.',
      'ليّن البصل والجزر والكرفس المفروم في الطنجرة نفسها ٨ دقائق، ثم أضف الثوم والكمون ومعجون الطماطم دقيقة واحدة.',
      'أضف العدس وورق الغار والدجاج و١٫٥ لتر ماء. اتركها ٣٥ إلى ٤٠ دقيقة حتى يلين العدس وينضج الدجاج.',
      'ارفع الدجاج وافصل اللحم عن العظم وأعده، أو اترك الفخاد كاملة إن كنت ستأكلها الليلة.',
      'ملّح في النهاية واعصر الليمون وقدّمها مع الخبز أو الأرز.']},
  tips={'en': 'Salt the lentils at the end. Salt early and the skins stay tough however long you cook them.',
        'ar': 'ملّح العدس في النهاية. الملح المبكر يبقي القشور قاسية مهما طالت الطهي.'},
  leftover={'en': 'Keeps 3 days chilled and thickens to a stew. Loosen with water when reheating; the lentils keep drinking it.',
            'ar': 'تبقى ٣ أيام في الثلاجة وتثقل كاليخنة. خففها بماء عند التسخين؛ العدس يواصل شرب الماء.'},
  allergens=[],
  cookSafety={'en': 'Chicken must reach 74°C at the bone before you pull it off. If you shred the meat back into the pot, it has to be cooked through first, not after.',
              'ar': 'يجب أن يصل الدجاج إلى ٧٤°م عند العظم قبل رفعه. وإذا فتّتت اللحم في الطنجرة فيجب أن يكون ناضجًا قبل ذلك لا بعده.'},
)

R(
  id='cauliflower_tahini',
  name={'en': 'Cauliflower with Tahini', 'ar': 'زهرة بالطحينة'},
  desc={'en': 'Cauliflower roasted until the edges brown, then covered in a lemon tahini sauce and returned to the oven to set.',
        'ar': 'قرنبيط يُشوى حتى تتحمّر حوافه، ثم يُغطى بصلصة طحينة وليمون ويعود إلى الفرن ليتماسك.'},
  cuisine='levantine', tags=['vegetarian', 'baked', 'tray'], baseServings=4, covers=1,
  prepMin=15, cookMin=35, difficulty='easy',
  ingredients=[{'id': 'cauliflower', 'qty': 1, 'unit': 'piece'}, {'id': 'tahini', 'qty': 100, 'unit': 'g'},
               {'id': 'garlic', 'qty': 3, 'unit': 'clove'}, {'id': 'lemon', 'qty': 2, 'unit': 'piece'},
               {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'}, {'id': 'cumin', 'qty': 1, 'unit': 'tsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'parsley', 'qty': 1, 'unit': 'bunch'},
               {'id': 'pine_nuts', 'qty': 30, 'unit': 'g'}],
  steps={'en': [
      'Cut the cauliflower into florets the size of a walnut, toss with 2 tbsp of the oil and the salt, and spread them on a tray with room between them.',
      'Roast at 220°C for 20 minutes, until the edges are brown. Cauliflower boiled first never browns; it only softens.',
      'Whisk the tahini with the crushed garlic, the lemon juice, the cumin and cold water a spoon at a time until it pours.',
      'Pour the sauce over the hot cauliflower, scatter the pine nuts, and return to the oven 12 minutes, until the sauce sets and darkens at the edges.',
      'Scatter the parsley and the last of the oil, and serve warm with bread.'],
    'ar': [
      'قطّع القرنبيط زهرات بحجم الجوزة، وقلّبها مع ملعقتين من الزيت والملح، وافردها في صينية مع مسافة بينها.',
      'اشوِ على ٢٢٠°م ٢٠ دقيقة حتى تتحمّر الحواف. القرنبيط المسلوق أولًا لا يتحمّر أبدًا، بل يلين فقط.',
      'اخفق الطحينة مع الثوم المدقوق وعصير الليمون والكمون وماء بارد ملعقة بعد ملعقة حتى تسيل.',
      'اسكب الصلصة على القرنبيط الساخن ورشّ الصنوبر وأعدها إلى الفرن ١٢ دقيقة حتى تتماسك الصلصة وتغمق عند الحواف.',
      'رشّ البقدونس وبقية الزيت وقدّمها ساخنة مع الخبز.']},
  tips={'en': 'Dry florets and a hot tray. Wet cauliflower steams in its own water and never takes colour.',
        'ar': 'زهرات جافة وصينية ساخنة. القرنبيط المبلل يتبخر في مائه ولا يأخذ لونًا أبدًا.'},
  leftover={'en': 'Keeps 2 days chilled. The sauce thickens; loosen with a spoonful of water and eat it at room temperature.',
            'ar': 'يبقى يومين في الثلاجة. الصلصة تثقل؛ خففها بملعقة ماء وكله بحرارة الغرفة.'},
  allergens=['sesame', 'nuts'],
)

R(
  id='hummus',
  name={'en': 'Hummus', 'ar': 'حمص بالطحينة'},
  desc={'en': 'Chickpeas blended hot with tahini, lemon and ice water until pale and light, with a well of oil on top.',
        'ar': 'حمص يُخفق ساخنًا مع الطحينة والليمون وماء مثلج حتى يفتح ويخف، مع حفرة زيت في وسطه.'},
  cuisine='levantine', tags=['vegetarian', 'no-cook', 'legumes', 'budget'], baseServings=4, covers=1,
  prepMin=15, cookMin=0, difficulty='easy',
  ingredients=[{'id': 'chickpeas_can', 'qty': 800, 'unit': 'g'}, {'id': 'tahini', 'qty': 120, 'unit': 'g'},
               {'id': 'garlic', 'qty': 2, 'unit': 'clove'}, {'id': 'lemon', 'qty': 2, 'unit': 'piece'},
               {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'}, {'id': 'cumin', 'qty': 1, 'unit': 'tsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'paprika', 'qty': 1, 'unit': 'tsp'},
               {'id': 'parsley', 'qty': 15, 'unit': 'g'}],
  steps={'en': [
      'Drain the chickpeas and rub them in a towel: the loose skins come away and the hummus turns smooth instead of grainy.',
      'Warm the chickpeas in a pan of water for 5 minutes, or microwave them. Hot chickpeas take the tahini; cold ones leave it in streaks.',
      'Blend the tahini, lemon juice, garlic and cumin first, alone, for a full minute. It thickens, then loosens.',
      'Add the hot chickpeas and the salt and blend 3 minutes, adding ice water a spoon at a time, until it is pale and light.',
      'Spread on a plate, make a well in the middle, pour the oil into it, and dust with paprika and parsley.'],
    'ar': [
      'صفّ الحمص وافركه في منشفة: القشور السائبة تنفصل ويصير الحمص ناعمًا لا حبيبيًا.',
      'سخّن الحمص في طنجرة ماء ٥ دقائق أو في الميكروويف. الحمص الساخن يأخذ الطحينة؛ البارد يتركها خطوطًا.',
      'اخفق الطحينة وعصير الليمون والثوم والكمون أولًا وحدها دقيقة كاملة. تثقل أولًا ثم تفتح.',
      'أضف الحمص الساخن والملح واخفق ٣ دقائق مع إضافة ماء مثلج ملعقة بعد ملعقة حتى يفتح لونه ويخف.',
      'افرده في طبق واعمل حفرة في الوسط واسكب الزيت فيها ورشّ البابريكا والبقدونس.']},
  tips={'en': 'Blend the tahini with the lemon before the chickpeas go in. Tahini needs the acid first; added together it seizes.',
        'ar': 'اخفق الطحينة مع الليمون قبل إضافة الحمص. الطحينة تحتاج الحمض أولًا؛ وإضافتهما معًا تكتلها.'},
  leftover={'en': 'Keeps 3 days chilled with a film of oil. It firms up; stir in a spoonful of cold water before serving.',
            'ar': 'يبقى ٣ أيام في الثلاجة تحت طبقة زيت. يتماسك؛ حرّك فيه ملعقة ماء بارد قبل التقديم.'},
  allergens=['sesame'],
)

R(
  id='yogurt_cucumber_salad',
  name={'en': 'Cucumber in Yogurt', 'ar': 'خيار بلبن'},
  desc={'en': 'Cucumber, yogurt, garlic and dried mint, salted and left ten minutes so the water comes out and the salad thickens.',
        'ar': 'خيار ولبن وثوم ونعنع مجفف، يُملّح ويُترك عشر دقائق حتى يخرج ماؤه ويثقل السلطة.'},
  cuisine='levantine', tags=['vegetarian', 'no-cook', 'quick', 'yogurt'], baseServings=4, covers=1,
  prepMin=10, cookMin=0, difficulty='easy',
  ingredients=[{'id': 'yogurt', 'qty': 500, 'unit': 'g'}, {'id': 'cucumber', 'qty': 2, 'unit': 'piece'},
               {'id': 'garlic', 'qty': 1, 'unit': 'clove'}, {'id': 'dried_mint', 'qty': 1, 'unit': 'tbsp'},
               {'id': 'mint_fresh', 'qty': 15, 'unit': 'g'}, {'id': 'olive_oil', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}],
  steps={'en': [
      'Grate the cucumber coarsely, salt it in a sieve, and leave 10 minutes. Press the water out: that water would thin the yogurt.',
      'Crush the garlic with a pinch of the salt so it does not bite raw.',
      'Stir the yogurt with the garlic and the dried mint until it is smooth and pourable.',
      'Fold in the drained cucumber, taste for salt, and chill 20 minutes.',
      'Finish with the oil and the fresh mint leaves, and serve with bread or beside a rice dish.'],
    'ar': [
      'ابشر الخيار بشرة خشنة وملّحه في مصفاة واتركه ١٠ دقائق. اضغط الماء: ذلك الماء يخفف اللبن.',
      'ادق الثوم مع رشة ملح حتى لا يلسع نيئًا.',
      'حرّك اللبن مع الثوم والنعنع المجفف حتى يصير ناعمًا سائلًا.',
      'أضف الخيار المصفى وتذوق الملح وبرّده ٢٠ دقيقة.',
      'أنهه بالزيت وأوراق النعنع الطازج وقدّمه مع الخبز أو بجانب طبق أرز.']},
  tips={'en': 'Salt the cucumber, always. Unsalted cucumber gives you a bowl of yogurt and water by the time it reaches the table.',
        'ar': 'ملّح الخيار دائمًا. الخيار غير المملح يعطيك طبق لبن وماء قبل أن يصل إلى المائدة.'},
  leftover={'en': 'Keeps 2 days chilled, and it separates: stir it back together and add fresh mint.',
            'ar': 'يبقى يومين في الثلاجة وينفصل: حرّكه من جديد وأضف نعنعًا طازجًا.'},
  allergens=['dairy'],
)

R(
  id='rice_pudding',
  name={'en': 'Rice Pudding', 'ar': 'رز بلبن'},
  desc={'en': 'Short rice cooked slowly in milk until it collapses, sweetened at the end and served warm or cold with cinnamon.',
        'ar': 'أرز مصري يُطهى ببطء في الحليب حتى يتفتت، ويُحلّى في النهاية ويُقدّم دافئًا أو باردًا بالقرفة.'},
  cuisine='egyptian', tags=['dessert', 'comfort', 'budget'], baseServings=6, covers=1,
  prepMin=5, cookMin=45, difficulty='easy',
  ingredients=[{'id': 'short_rice', 'qty': 150, 'unit': 'g'}, {'id': 'milk', 'qty': 1500, 'unit': 'ml'},
               {'id': 'sugar', 'qty': 120, 'unit': 'g'}, {'id': 'cream', 'qty': 100, 'unit': 'ml'},
               {'id': 'cinnamon', 'qty': 1, 'unit': 'tsp'}, {'id': 'almonds', 'qty': 30, 'unit': 'g'},
               {'id': 'butter', 'qty': 20, 'unit': 'g'}],
  steps={'en': [
      'Rinse the rice and put it in a heavy pot with the milk and the butter. A thin pot catches and burns the milk at the base.',
      'Bring it just to a simmer, then turn it to the lowest heat and cook 40 minutes, stirring every few minutes, until the rice has collapsed and the milk has thickened.',
      'Stir in the sugar in the last 5 minutes, not at the start: sugar in early milk keeps the rice from softening.',
      'Take it off the heat and stir in the cream. It will look looser than you expect; it firms as it cools.',
      'Serve in bowls with cinnamon and the toasted almonds.'],
    'ar': [
      'اغسل الأرز وضعه في طنجرة ثقيلة مع الحليب والزبدة. الطنجرة الرقيقة تُمسك الحليب وتحرقه من القاع.',
      'ارفعها إلى ما قبل الغليان ثم أنزلها إلى أخفض نار واطهها ٤٠ دقيقة مع تحريك كل بضع دقائق حتى يتفتت الأرز ويثقل الحليب.',
      'أضف السكر في الدقائق الخمس الأخيرة لا في البداية: السكر المبكر في الحليب يمنع الأرز من اللين.',
      'ارفعها عن النار وقلّب فيها الكريمة. ستبدو أخف مما تتوقع؛ تتماسك وهي تبرد.',
      'قدّمه في أطباق مع القرفة واللوز المحمص.']},
  tips={'en': 'Low heat and a heavy pot. Rice pudding is not stirred for the rice; it is stirred so the milk does not catch.',
        'ar': 'نار هادئة وطنجرة ثقيلة. لا يُحرّك رز بلبن من أجل الأرز، بل حتى لا يمسك الحليب.'},
  leftover={'en': 'Keeps 3 days chilled and thickens to a set pudding. Stir in a splash of milk to bring it back.',
            'ar': 'يبقى ٣ أيام في الثلاجة ويثقل حتى يصير مهلبية. أضف رشة حليب ليعود.'},
  allergens=['dairy', 'nuts'],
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
