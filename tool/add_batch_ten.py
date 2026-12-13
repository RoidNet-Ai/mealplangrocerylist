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
  id='fish_cakes',
  name={'en': 'Fish Cakes', 'ar': 'أقراص السمك'},
  desc={'en': 'Cooked fish flaked into mashed potato with parsley and lemon, shaped into cakes and fried until the crust holds.',
        'ar': 'سمك مطبوخ يُفتّت في بطاطا مهروسة مع بقدونس وليمون، يُشكّل أقراصًا ويُقلى حتى تتماسك القشرة.'},
  cuisine='levantine', tags=['fish', 'budget', 'batch'], baseServings=4, covers=1,
  prepMin=25, cookMin=20, difficulty='medium',
  ingredients=[{'id': 'white_fish', 'qty': 500, 'unit': 'g'}, {'id': 'potato', 'qty': 600, 'unit': 'g'},
               {'id': 'onion', 'qty': 1, 'unit': 'piece'}, {'id': 'parsley', 'qty': 1, 'unit': 'bunch'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}, {'id': 'eggs', 'qty': 2, 'unit': 'piece'},
               {'id': 'flour', 'qty': 80, 'unit': 'g'}, {'id': 'cumin', 'qty': 1, 'unit': 'tsp'},
               {'id': 'vegetable_oil', 'qty': 300, 'unit': 'ml'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
               {'id': 'black_pepper', 'qty': 1, 'unit': 'tsp'}],
  steps={'en': [
      'Boil the potatoes whole until a knife slides in, then drain and let them steam dry 5 minutes. Wet potato makes a cake that falls apart.',
      'Poach the fish in barely simmering water 8 minutes, until it flakes, then drain it well and flake it, checking for bones.',
      'Mash the potato, then fold in the fish, grated onion, chopped parsley, cumin, lemon juice, salt and pepper. Do not overwork it.',
      'Chill the mix 30 minutes, then shape eight cakes, dust them in flour, dip in beaten egg and dust again.',
      'Fry in 1 cm of oil, 3 to 4 minutes a side, until deep gold. Drain on a rack and salt while hot.'],
    'ar': [
      'اسلق البطاطا كاملة حتى تدخل السكين، ثم صفّها واتركها تتبخر ٥ دقائق. البطاطا المبللة تصنع قرصًا يتفتت.',
      'اسلق السمك في ماء يكاد يغلي ٨ دقائق حتى يتفتت، ثم صفّه جيدًا وفتّته وتأكد من العظام.',
      'اهرص البطاطا، ثم أضف السمك والبصل المبشور والبقدونس المفروم والكمون وعصير الليمون والملح والفلفل. لا تبالغ في العجن.',
      'برّد الخليط ٣٠ دقيقة، ثم شكّل ثمانية أقراص، واغبر بالطحين، واغمس في البيض المخفوق، واغبر مرة أخرى.',
      'اقلها في سنتيمتر من الزيت، ٣ إلى ٤ دقائق لكل جانب حتى تصير ذهبية غامقة. صفّها على شبكة وملّحها ساخنة.']},
  tips={'en': 'Dry potato and dry fish. Every fish cake that fell apart in a pan was wet inside before it went in.',
        'ar': 'بطاطا جافة وسمك جاف. كل قرص سمك تفتت في المقلاة كان مبللًا من الداخل قبل أن يدخلها.'},
  leftover={'en': 'Keeps 2 days chilled. Reheat in a hot oven 10 minutes so the crust comes back; a pan makes them greasy again.',
            'ar': 'تبقى يومين في الثلاجة. سخّنها في فرن ساخن ١٠ دقائق لتعود القشرة؛ المقلاة تجعلها دهنية مرة أخرى.'},
  allergens=['fish', 'eggs', 'gluten'],
  cookSafety={'en': 'The fish is cooked in the poaching and the cakes only need to brown, so check the thickest cake is hot all through, 63°C, before serving.',
              'ar': 'السمك ينضج في السلق والأقراص تحتاج التحمير فقط، فتأكد أن أسمك قرص ساخن من كل جهاته، ٦٣°م، قبل التقديم.'},
)

R(
  id='beef_bean_stew',
  name={'en': 'Beef and Bean Stew', 'ar': 'يخنة لحم وفاصولياء'},
  desc={'en': 'Beef cubes and dried white beans cooked slowly in tomato until both give way: a pot that is better on the second night.',
        'ar': 'مكعبات لحم وفاصولياء بيضاء يابسة تُطهى ببطء في الطماطم حتى يلين الاثنان: طنجرة تكون أفضل في الليلة الثانية.'},
  cuisine='levantine', tags=['beef', 'legumes', 'one-pot', 'stew', 'batch'], baseServings=6, covers=2,
  prepMin=15, cookMin=90, difficulty='easy',
  ingredients=[{'id': 'beef_cubes', 'qty': 700, 'unit': 'g'}, {'id': 'white_beans_dry', 'qty': 400, 'unit': 'g'},
               {'id': 'onion', 'qty': 2, 'unit': 'piece'}, {'id': 'garlic', 'qty': 5, 'unit': 'clove'},
               {'id': 'tomato', 'qty': 4, 'unit': 'piece'}, {'id': 'tomato_paste', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'carrot', 'qty': 2, 'unit': 'piece'}, {'id': 'seven_spice', 'qty': 1, 'unit': 'tsp'},
               {'id': 'bay_leaf', 'qty': 2, 'unit': 'piece'}, {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 2, 'unit': 'tsp'}],
  steps={'en': [
      'Soak the beans overnight in plenty of water, or pour boiling water over them and leave 2 hours. Unsoaked beans outlast the meat and stay hard.',
      'Brown the beef in the oil in batches, and do not crowd the pot. Grey meat tastes of nothing however long it simmers.',
      'Soften the onion and carrot 8 minutes, then add the garlic, tomato paste and seven spice for 1 minute.',
      'Add the drained beans, the chopped tomato, the bay leaves, the beef and 1.5 litres water. Bring to a boil, then simmer covered 70 to 90 minutes.',
      'Salt at the end, when the beans are soft. Salt early keeps the skins tough and the pot takes twice as long.',
      'Serve with rice, and let the rest cool in its liquid: that is what makes the second night better.'],
    'ar': [
      'انقع الفاصولياء ليلة كاملة في ماء كثير، أو اسكب عليها ماء مغليًا واتركها ساعتين. الفاصولياء غير المنقوعة تعيش أطول من اللحم وتبقى قاسية.',
      'حمّر اللحم في الزيت على دفعات ولا تزدحم الطنجرة. اللحم الرمادي لا طعم له مهما طال طهيه.',
      'ليّن البصل والجزر ٨ دقائق، ثم أضف الثوم ومعجون الطماطم والبهارات السبع دقيقة واحدة.',
      'أضف الفاصولياء المصفاة والطماطم المفرومة وورق الغار واللحم و١٫٥ لتر ماء. ارفعها للغليان ثم اتركها مغطاة ٧٠ إلى ٩٠ دقيقة.',
      'ملّح في النهاية عندما تلين الفاصولياء. الملح المبكر يبقي القشور قاسية ويضاعف الوقت.',
      'قدّمها مع الأرز، واترك الباقي يبرد في مرقه: هذا ما يجعل الليلة الثانية أفضل.']},
  tips={'en': 'Brown the meat in batches. One crowded pot steams the beef and the stew ends up tasting of tomato and nothing else.',
        'ar': 'حمّر اللحم على دفعات. طنجرة مزدحمة تبخّر اللحم فتصير اليخنة بطعم الطماطم ولا شيء غيره.'},
  leftover={'en': 'Keeps 4 days chilled and is better the second night. It thickens; loosen with water, never with more tomato.',
            'ar': 'تبقى ٤ أيام في الثلاجة وهي أفضل في الليلة الثانية. تثقل؛ خففها بماء لا بمزيد من الطماطم.'},
  allergens=[],
  cookSafety={'en': 'Beef cubes need 71°C and the beans need to be fully soft, not al dente. Test the largest cube and the firmest bean before you call it done.',
              'ar': 'تحتاج مكعبات اللحم ٧١°م، وتحتاج الفاصولياء أن تلين تمامًا لا أن تبقى متماسكة. افحص أكبر مكعب وأصلب حبة قبل أن تحكم بالنضج.'},
)

R(
  id='freekeh_vegetable_pilaf',
  name={'en': 'Freekeh with Vegetables', 'ar': 'فريكة بالخضار'},
  desc={'en': 'Green freekeh toasted in the pot, then cooked in stock with peas, carrot and onion: smoky, chewy, and cheap.',
        'ar': 'فريكة خضراء تُحمّص في الطنجرة ثم تُطهى في مرق مع بازيلاء وجزر وبصل: مدخّنة ومطاطة ورخيصة.'},
  cuisine='levantine', tags=['vegetarian', 'grain', 'budget', 'one-pot'], baseServings=4, covers=2,
  prepMin=10, cookMin=30, difficulty='easy',
  ingredients=[{'id': 'freekeh', 'qty': 300, 'unit': 'g'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'carrot', 'qty': 2, 'unit': 'piece'}, {'id': 'frozen_peas', 'qty': 200, 'unit': 'g'},
               {'id': 'garlic', 'qty': 3, 'unit': 'clove'}, {'id': 'stock_cube', 'qty': 1, 'unit': 'piece'},
               {'id': 'seven_spice', 'qty': 1, 'unit': 'tsp'}, {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'pine_nuts', 'qty': 30, 'unit': 'g'},
               {'id': 'yogurt', 'qty': 200, 'unit': 'g'}],
  steps={'en': [
      'Rinse the freekeh in a sieve under cold water and drain it hard.',
      'Toast it dry in the pot over medium heat 4 minutes, stirring, until it smells nutty. This is the step that gives the dish its smoke.',
      'Add the oil, the chopped onion and carrot and cook 6 minutes, then the garlic and seven spice for 1 minute.',
      'Add the stock cube dissolved in 600 ml hot water and the salt, cover, and cook on the lowest heat 20 minutes, until the freekeh is tender and the water is gone.',
      'Stir the peas in for the last 3 minutes so they stay green, and scatter the toasted pine nuts.',
      'Serve with cold yogurt on the side, which is how it is eaten and why it does not need more salt.'],
    'ar': [
      'اغسل الفريكة في مصفاة تحت ماء بارد وصفّها بقوة.',
      'حمّصها جافة في الطنجرة على نار متوسطة ٤ دقائق مع التحريك حتى تفوح رائحة مكسرات. هذه الخطوة تعطي الطبق دخانه.',
      'أضف الزيت والبصل والجزر المفروم واطه ٦ دقائق، ثم الثوم والبهارات السبع دقيقة واحدة.',
      'أضف مكعب المرق مذابًا في ٦٠٠ مل ماء ساخن والملح، وغطّها واطه على أخفض نار ٢٠ دقيقة حتى تلين الفريكة ويذهب الماء.',
      'قلّب البازيلاء في الدقائق الثلاث الأخيرة لتبقى خضراء، ورشّ الصنوبر المحمص.',
      'قدّمها مع لبن بارد جانبًا، وهكذا تُؤكل ولهذا لا تحتاج ملحًا أكثر.']},
  tips={'en': 'Toast the freekeh dry before any liquid goes in. Skip it and the dish tastes of wet wheat.',
        'ar': 'حمّص الفريكة جافة قبل أي سائل. إن تجاوزتها صار طعم الطبق قمحًا مبللًا.'},
  leftover={'en': 'Keeps 3 days chilled and reheats well with a splash of water. The yogurt goes on cold, never into the pot.',
            'ar': 'تبقى ٣ أيام في الثلاجة وتُسخن جيدًا مع رشة ماء. اللبن يُضاف باردًا لا في الطنجرة.'},
  allergens=['gluten', 'dairy', 'nuts'],
)

R(
  id='roasted_carrot_cumin',
  name={'en': 'Roasted Carrots with Cumin', 'ar': 'جزر مشوي بالكمون'},
  desc={'en': 'Carrots roasted whole with cumin and oil until the edges caramelise, then dressed with lemon and coriander.',
        'ar': 'جزر يُشوى كاملًا مع الكمون والزيت حتى تكرمل حوافه، ثم يُتبّل بالليمون والكزبرة.'},
  cuisine='levantine', tags=['vegetarian', 'green', 'budget', 'quick'], baseServings=4, covers=1,
  prepMin=10, cookMin=30, difficulty='easy',
  ingredients=[{'id': 'carrot', 'qty': 800, 'unit': 'g'}, {'id': 'cumin', 'qty': 2, 'unit': 'tsp'},
               {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'}, {'id': 'lemon', 'qty': 1, 'unit': 'piece'},
               {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
               {'id': 'chili_flakes', 'qty': 1, 'unit': 'pinch'}, {'id': 'garlic', 'qty': 2, 'unit': 'clove'}],
  steps={'en': [
      'Leave the carrots whole if they are small, or halve them lengthways. Do not peel them down to nothing: the skin is where the sweetness browns.',
      'Toss with the oil, cumin, chili flakes and salt and lay them in one layer on a tray.',
      'Roast at 210°C for 25 to 30 minutes, turning once, until the edges are dark and the cores give when pressed.',
      'Crush the garlic into the lemon juice and pour it over the hot tray so it sizzles.',
      'Scatter the chopped coriander and serve warm, or at room temperature as part of a spread.'],
    'ar': [
      'اترك الجزر كاملًا إن كان صغيرًا، أو اقطعه نصفين طوليًا. لا تقشره حتى لا يبقى منه شيء: القشرة هي مكان تحمّر الحلاوة.',
      'قلّبه مع الزيت والكمون والشطة والملح وافرده في طبقة واحدة في صينية.',
      'اشوِ على ٢١٠°م ٢٥ إلى ٣٠ دقيقة مع تقليب واحد حتى تغمق الحواف ويلين القلب عند الضغط.',
      'ادق الثوم في عصير الليمون واسكبه على الصينية الساخنة حتى يفور.',
      'رشّ الكزبرة المفرومة وقدّمه ساخنًا أو بحرارة الغرفة ضمن مائدة مشتركة.']},
  tips={'en': 'One layer, not a pile. A stacked tray steams the carrots and they come out soft and pale instead of caramelised.',
        'ar': 'طبقة واحدة لا كومة. الصينية المكدسة تبخّر الجزر فيخرج طريًا وشاحبًا بدل أن يكرمل.'},
  leftover={'en': 'Keeps 3 days chilled and is good cold, in a sandwich or folded through yogurt.',
            'ar': 'يبقى ٣ أيام في الثلاجة وهو جيد باردًا، في سندويش أو مقلوبًا في اللبن.'},
  allergens=[],
)

R(
  id='cheese_manakish',
  name={'en': 'Cheese Manakish', 'ar': 'مناقيش جبنة'},
  desc={'en': 'Flat dough spread with soft white cheese and baked hard and fast, eaten hot with cucumber and mint.',
        'ar': 'عجين مفروش بجبنة بيضاء طرية يُخبز على حرارة عالية بسرعة، ويؤكل ساخنًا مع خيار ونعنع.'},
  cuisine='levantine', tags=['bread', 'baked', 'breakfast', 'vegetarian'], baseServings=4, covers=1,
  prepMin=90, cookMin=10, difficulty='medium',
  ingredients=[{'id': 'flour', 'qty': 400, 'unit': 'g'}, {'id': 'yeast', 'qty': 7, 'unit': 'g'},
               {'id': 'sugar', 'qty': 1, 'unit': 'tsp'}, {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'akkawi', 'qty': 400, 'unit': 'g'},
               {'id': 'cucumber', 'qty': 1, 'unit': 'piece'}, {'id': 'mint_fresh', 'qty': 1, 'unit': 'bunch'},
               {'id': 'black_pepper', 'qty': 1, 'unit': 'pinch'}],
  steps={'en': [
      'Mix the flour, yeast, sugar and salt with 250 ml warm water and the oil, and knead 8 minutes until smooth. Leave covered 1 hour, until doubled.',
      'Soak the grated cheese in cold water 20 minutes and drain it, or the manakish comes out too salty to eat.',
      'Heat the oven as high as it goes with a tray inside, 250°C or more. A cool oven gives bread, not manakish.',
      'Divide the dough into four and stretch each into a thin round on a floured surface. Thick dough will not crisp.',
      'Spread the cheese over each round, leaving a rim, and slide onto the hot tray.',
      'Bake 6 to 8 minutes, until the edges are spotted brown and the cheese has melted and bubbled. Serve with cucumber and mint.'],
    'ar': [
      'اخلط الطحين والخميرة والسكر والملح مع ٢٥٠ مل ماء فاتر والزيت، واعجن ٨ دقائق حتى ينعم. اتركه مغطى ساعة حتى يتضاعف.',
      'انقع الجبنة المبشورة في ماء بارد ٢٠ دقيقة وصفّها، وإلا خرجت المناقيش مالحة أكثر من اللازم.',
      'سخّن الفرن على أقصى حرارة مع صينية بداخله، ٢٥٠°م أو أكثر. الفرن الفاتر يعطي خبزًا لا مناقيش.',
      'اقسم العجين أربعًا وافرد كل قطعة دائرية رقيقة على سطح مطحون. العجين السميك لا يتقصف.',
      'افرد الجبنة على كل دائرة مع ترك حافة، وانقلها إلى الصينية الساخنة.',
      'اخبز ٦ إلى ٨ دقائق حتى تتبقع الحواف بالبني وتذوب الجبنة وتفور. قدّمها مع الخيار والنعنع.']},
  tips={'en': 'Soak the cheese and heat the tray. Those two decide whether it is manakish or a salty pancake.',
        'ar': 'انقع الجبنة وسخّن الصينية. هاتان تحددان إن كانت مناقيش أم قرصًا مالحًا.'},
  leftover={'en': 'Best hot. Next day, warm it face down in a dry pan 3 minutes: the oven dries the cheese out.',
            'ar': 'أفضل ما تكون ساخنة. في اليوم التالي سخّنها على وجهها في مقلاة جافة ٣ دقائق: الفرن يجفف الجبنة.'},
  allergens=['gluten', 'dairy'],
)

R(
  id='spinach_fatayer',
  name={'en': 'Spinach Pastries', 'ar': 'فطائر سبانخ'},
  desc={'en': 'Chopped spinach and onion with sumac and lemon, sealed in thin dough triangles and baked until the tops are golden.',
        'ar': 'سبانخ وبصل مفرومان مع السماق والليمون، تُحكم في مثلثات عجين رقيقة وتُخبز حتى تصفرّ وجوهها.'},
  cuisine='levantine', tags=['bread', 'baked', 'vegetarian', 'batch'], baseServings=6, covers=1,
  prepMin=40, cookMin=25, difficulty='medium',
  ingredients=[{'id': 'flour', 'qty': 500, 'unit': 'g'}, {'id': 'yeast', 'qty': 7, 'unit': 'g'},
               {'id': 'olive_oil', 'qty': 6, 'unit': 'tbsp'}, {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
               {'id': 'spinach', 'qty': 700, 'unit': 'g'}, {'id': 'onion', 'qty': 2, 'unit': 'piece'},
               {'id': 'sumac', 'qty': 2, 'unit': 'tbsp'}, {'id': 'lemon', 'qty': 2, 'unit': 'piece'},
               {'id': 'seven_spice', 'qty': 1, 'unit': 'tsp'}, {'id': 'pine_nuts', 'qty': 40, 'unit': 'g'}],
  steps={'en': [
      'Make the dough: flour, yeast, 1 tsp of the salt, 3 tbsp of the oil and 300 ml warm water, kneaded 10 minutes. Leave 1 hour, covered.',
      'Chop the spinach and salt it in a colander 20 minutes, then squeeze it out in handfuls. This is the whole recipe: wet spinach tears the pastry.',
      'Mix the spinach with the chopped onion, sumac, seven spice, the lemon juice, the rest of the oil and the pine nuts.',
      'Roll the dough thin, cut it into strips, put a spoonful of filling at one end and fold it into triangles, pressing the edges shut.',
      'Bake at 200°C for 20 to 25 minutes on an oiled tray, until the tops are gold and the bases are dry.',
      'Eat warm, or cool them completely before storing: a warm pastry in a box goes soft.'],
    'ar': [
      'اعجن العجين: طحين وخميرة وملعقة صغيرة من الملح و٣ ملاعق من الزيت و٣٠٠ مل ماء فاتر، عجنًا ١٠ دقائق. اتركه ساعة مغطى.',
      'افرم السبانخ وملّحها في مصفاة ٢٠ دقيقة، ثم اعصرها بالحفنات. هذه هي الوصفة كلها: السبانخ المبللة تمزق العجين.',
      'اخلط السبانخ مع البصل المفروم والسماق والبهارات السبع وعصير الليمون وبقية الزيت والصنوبر.',
      'افرد العجين رقيقًا واقطعه شرائح، وضع ملعقة حشوة عند طرف واطوِه مثلثات مع ضغط الحواف.',
      'اخبز على ٢٠٠°م ٢٠ إلى ٢٥ دقيقة في صينية مدهونة حتى تصفرّ الوجوه ويجف القاع.',
      'كلها دافئة، أو اتركها تبرد تمامًا قبل تخزينها: الفطيرة الدافئة في علبة تلين.']},
  tips={'en': 'Squeeze the spinach in your fists until it stops dripping. A colander alone leaves enough water to ruin the tray.',
        'ar': 'اعصر السبانخ بقبضتيك حتى يتوقف التقطير. المصفاة وحدها تترك ماءً يكفي لإفساد الصينية.'},
  leftover={'en': 'Keeps 2 days in a box at room temperature, or 3 months frozen. Reheat in a hot oven 6 minutes.',
            'ar': 'تبقى يومين في علبة بحرارة الغرفة، أو ٣ أشهر مجمدة. سخّنها في فرن ساخن ٦ دقائق.'},
  allergens=['gluten', 'nuts'],
)

R(
  id='qatayef',
  name={'en': 'Qatayef', 'ar': 'قطايف'},
  desc={'en': 'Small pancakes cooked on one side only, filled with walnuts and cinnamon, sealed and fried, then soaked in syrup.',
        'ar': 'أقراص صغيرة تُطهى من وجه واحد فقط، تُحشى بالجوز والقرفة وتُغلق وتُقلى ثم تُشرّب بالقطر.'},
  cuisine='levantine', tags=['dessert', 'baked', 'batch', 'comfort'], baseServings=8, covers=1,
  prepMin=40, cookMin=40, difficulty='hard',
  ingredients=[{'id': 'flour', 'qty': 250, 'unit': 'g'}, {'id': 'semolina', 'qty': 100, 'unit': 'g'},
               {'id': 'yeast', 'qty': 5, 'unit': 'g'}, {'id': 'sugar', 'qty': 350, 'unit': 'g'},
               {'id': 'baking_soda', 'qty': 1, 'unit': 'tsp'}, {'id': 'walnuts', 'qty': 300, 'unit': 'g'},
               {'id': 'cinnamon', 'qty': 1, 'unit': 'tsp'}, {'id': 'lemon', 'qty': 1, 'unit': 'piece'},
               {'id': 'vegetable_oil', 'qty': 500, 'unit': 'ml'}, {'id': 'honey', 'qty': 1, 'unit': 'tbsp'}],
  steps={'en': [
      'Whisk the flour, semolina, yeast, baking soda and 1 tbsp of the sugar with 400 ml warm water into a batter like thick cream, and leave 30 minutes until it bubbles.',
      'Boil the remaining sugar with 250 ml water and the lemon juice 8 minutes for the syrup, and leave it warm. Cold syrup on hot pastry makes it soggy.',
      'Cook the pancakes on a dry non-stick pan, one ladle each, on one side only, 2 minutes, until the surface is full of holes and set. Do not turn them.',
      'Crush the walnuts with the cinnamon and the honey and put a spoonful on the uncooked side of each pancake while it is still warm.',
      'Pinch the edges together into a half moon, pressing hard: an open qatayef fills with oil.',
      'Fry in the oil at 170°C, 2 minutes a side, until gold, then straight into the warm syrup for 30 seconds and out onto a rack.'],
    'ar': [
      'اخفق الطحين والسميد والخميرة وصودا الخبز وملعقة كبيرة من السكر مع ٤٠٠ مل ماء فاتر حتى يصير خليطًا كثيفًا كالقشدة، واتركه ٣٠ دقيقة حتى يفور.',
      'اغلِ بقية السكر مع ٢٥٠ مل ماء وعصير الليمون ٨ دقائق للقطر، واتركه دافئًا. القطر البارد على العجين الساخن يجعله طريًا.',
      'اطهُ الأقراص في مقلاة غير لاصقة جافة، مغرفة لكل قرص، من وجه واحد فقط، دقيقتين، حتى يمتلئ السطح ثقوبًا ويتماسك. لا تقلبها.',
      'اكسر الجوز مع القرفة والعسل وضع ملعقة على الوجه غير المطبوخ من كل قرص وهو دافئ.',
      'اضغط الحواف معًا حتى تصير هلالًا، بضغط قوي: القطايف المفتوحة تمتلئ زيتًا.',
      'اقلها في الزيت على ١٧٠°م، دقيقتين لكل جانب حتى تصفرّ، ثم مباشرة في القطر الدافئ ٣٠ ثانية وأخرجها على شبكة.']},
  tips={'en': 'Cook one side only. A pancake cooked on both sides cannot be sealed, and it cracks open in the oil.',
        'ar': 'اطهُ وجهًا واحدًا فقط. القرص المطبوخ من الوجهين لا يُغلق، وينفتح في الزيت.'},
  leftover={'en': 'Keeps 2 days chilled and is best the day it is made. Warm in a low oven 6 minutes; the microwave turns it rubbery.',
            'ar': 'تبقى يومين في الثلاجة وأفضل ما تكون يوم تحضيرها. سخّنها في فرن هادئ ٦ دقائق؛ الميكروويف يجعلها مطاطية.'},
  allergens=['gluten', 'nuts'],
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
    # A two-night pot has to feed two nights of two people. Anything smaller is
    # a tag, not a feature.
    if r["covers"] == 2 and r["baseServings"] < 6:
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
