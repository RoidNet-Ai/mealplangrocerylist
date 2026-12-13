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
  id='shorbat_freekeh',
  name={'en': 'Freekeh Soup', 'ar': 'شوربة فريكة'},
  desc={'en': 'Chicken and green freekeh simmered into a smoky soup with cinnamon and cumin: the pot that gets better every time it is reheated.',
        'ar': 'دجاج وفريكة خضراء يُطهيان في شوربة مدخّنة بالقرفة والكمون: الطنجرة التي تتحسن كل مرة تُسخَّن فيها.'},
  cuisine='levantine', tags=['chicken', 'soup', 'batch', 'comfort', 'one-pot'], baseServings=8, covers=2,
  prepMin=15, cookMin=50, difficulty='easy',
  ingredients=[{'id': 'chicken_thighs', 'qty': 700, 'unit': 'g'}, {'id': 'freekeh', 'qty': 250, 'unit': 'g'},
               {'id': 'onion', 'qty': 2, 'unit': 'piece'}, {'id': 'cinnamon', 'qty': 1, 'unit': 'tsp'},
               {'id': 'cumin', 'qty': 1, 'unit': 'tsp'}, {'id': 'bay_leaf', 'qty': 2, 'unit': 'piece'},
               {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'}, {'id': 'lemon', 'qty': 1, 'unit': 'piece'},
               {'id': 'salt', 'qty': 2, 'unit': 'tsp'}, {'id': 'black_pepper', 'qty': 1, 'unit': 'tsp'},
               {'id': 'parsley', 'qty': 1, 'unit': 'bunch'}],
  steps={'en': [
      'Wash the freekeh in a sieve under cold water and drain it well. Loose chaff floats and the rest settles.',
      'Soften the chopped onion in the oil 8 minutes, add the cinnamon, cumin and bay leaves for a minute, then the chicken thighs and brown them lightly.',
      'Add 2 litres water and simmer 25 minutes, until the chicken is cooked, then lift the thighs out and pull the meat off the bones.',
      'Add the freekeh to the pot and cook 20 minutes, until it opens and thickens the soup.',
      'Return the chicken, season with salt and pepper, and cook 5 minutes more.',
      'Squeeze the lemon in at the table and scatter the parsley. The soup thickens as it stands, so keep a jug of hot water beside it.'],
    'ar': [
      'اغسل الفريكة في مصفاة تحت ماء بارد وصفّها جيدًا. القش الطافي يعوم والباقي يستقر.',
      'ليّن البصل المفروم في الزيت ٨ دقائق، وأضف القرفة والكمون وورق الغار دقيقة، ثم فخاد الدجاج وحمّرها قليلًا.',
      'أضف ٢ لتر ماء واتركها ٢٥ دقيقة حتى ينضج الدجاج، ثم ارفع الفخاد وافصل اللحم عن العظم.',
      'أضف الفريكة إلى الطنجرة واطهها ٢٠ دقيقة حتى تتفتح وتثقل الشوربة.',
      'أعد الدجاج وتبّل بالملح والفلفل واطه ٥ دقائق أخرى.',
      'اعصر الليمون على المائدة ورشّ البقدونس. الشوربة تثقل وهي واقفة، فأبقِ إبريق ماء ساخن جانبها.']},
  tips={'en': 'Pull the chicken off the bones before the freekeh goes in. Bones in a pot of freekeh are hard to find and easy to swallow by accident.',
        'ar': 'افصل الدجاج عن العظم قبل إضافة الفريكة. العظام في طنجرة فريكة صعب العثور عليها وسهل بلعها بالخطأ.'},
  leftover={'en': 'Keeps 3 days chilled and 2 months frozen. It sets to a porridge; loosen with hot water and taste for salt again.',
            'ar': 'تبقى ٣ أيام في الثلاجة وشهرين مجمدة. تتماسك كالعصيدة؛ خففها بماء ساخن وتذوق الملح مرة أخرى.'},
  allergens=['gluten'],
  cookSafety={'en': 'Chicken must reach 74°C before it comes out of the pot, and the meat going back in must be off the bone and cooked through.',
              'ar': 'يجب أن يصل الدجاج إلى ٧٤°م قبل رفعه من الطنجرة، واللحم العائد إليها يجب أن يكون منزوع العظم وناضجًا.'},
)

R(
  id='stuffed_peppers',
  name={'en': 'Stuffed Peppers', 'ar': 'فليفلة محشية'},
  desc={'en': 'Peppers filled with rice, mince and tomato, stood in a tomato broth and baked until the tops wrinkle: a tray that feeds two nights.',
        'ar': 'فليفلة محشوة بالأرز واللحمة والطماطم، تُصفّ في مرق طماطم وتُخبز حتى يتغضن وجهها: صينية تكفي ليلتين.'},
  cuisine='levantine', tags=['beef', 'rice', 'stuffed', 'batch', 'tray'], baseServings=6, covers=2,
  prepMin=30, cookMin=55, difficulty='medium',
  ingredients=[{'id': 'bell_pepper', 'qty': 6, 'unit': 'piece'}, {'id': 'short_rice', 'qty': 250, 'unit': 'g'},
               {'id': 'beef_mince', 'qty': 400, 'unit': 'g'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'tomato', 'qty': 4, 'unit': 'piece'}, {'id': 'tomato_paste', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'seven_spice', 'qty': 1, 'unit': 'tsp'}, {'id': 'dried_mint', 'qty': 1, 'unit': 'tsp'},
               {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'}, {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
               {'id': 'parsley', 'qty': 1, 'unit': 'bunch'}],
  steps={'en': [
      'Cut the tops off the peppers and keep them, and pull out the seeds and white ribs with a spoon.',
      'Rinse the rice and mix it with the mince, chopped onion, half the tomato paste, the seven spice, dried mint, half the salt and the chopped parsley.',
      'Fill each pepper two thirds full. Rice swells, and a full pepper bursts and spills its filling into the broth.',
      'Stand them in a tray, put the tops back on, and mix the rest of the tomato paste with the chopped tomato, the oil, the rest of the salt and 300 ml water and pour it around them.',
      'Cover with foil and bake at 190°C for 40 minutes, then uncovered 15 minutes, until the peppers have wrinkled and the rice is cooked.',
      'Rest 10 minutes and serve with the broth spooned over, and bread to mop it.'],
    'ar': [
      'اقطع رؤوس الفليفلة واحتفظ بها، وانزع البذور والعرق الأبيض بالملعقة.',
      'اغسل الأرز واخلطه مع اللحمة والبصل المفروم ونصف معجون الطماطم والبهارات السبع والنعنع المجفف ونصف الملح والبقدونس المفروم.',
      'احشِ كل فليفلة إلى الثلثين. الأرز ينتفخ، والفليفلة الممتلئة تنفجر وتسكب حشوتها في المرق.',
      'صفّها في صينية وأعد الرؤوس عليها، واخلط بقية معجون الطماطم مع الطماطم المفرومة والزيت وبقية الملح و٣٠٠ مل ماء واسكبه حولها.',
      'غطّها بورق ألمنيوم واخبز على ١٩٠°م ٤٠ دقيقة، ثم مكشوفة ١٥ دقيقة حتى تتغضن الفليفلة وينضج الأرز.',
      'اتركها ١٠ دقائق وقدّمها مع المرق مسكوبًا فوقها وخبز لتغميسه.']},
  tips={'en': 'Fill two thirds and no more. It is the one instruction in the recipe that cannot be estimated.',
        'ar': 'احشِ الثلثين ولا أكثر. إنها التعليمات الوحيدة في الوصفة التي لا يمكن تقديرها.'},
  leftover={'en': 'Keeps 3 days chilled and is better the second night. Reheat covered with a splash of water so the rice does not dry.',
            'ar': 'تبقى ٣ أيام في الثلاجة وهي أفضل في الليلة الثانية. سخّنها مغطاة مع رشة ماء حتى لا يجف الأرز.'},
  allergens=[],
  cookSafety={'en': 'The mince inside the peppers must reach 71°C. Check the middle of the tray, not the peppers at the edge, because that is where the oven is weakest.',
              'ar': 'يجب أن تصل اللحمة داخل الفليفلة إلى ٧١°م. افحص وسط الصينية لا الفليفلة عند الحافة، فهناك أضعف حرارة في الفرن.'},
)

R(
  id='lentil_salad',
  name={'en': 'Lentil Salad', 'ar': 'سلطة عدس'},
  desc={'en': 'Lentils dressed while still warm with onion, cumin, lemon and a lot of parsley, so they drink the dressing instead of sitting in it.',
        'ar': 'عدس يُتبّل وهو دافئ بالبصل والكمون والليمون وبقدونس كثير، فيشرب التتبيلة بدل أن يجلس فيها.'},
  cuisine='levantine', tags=['vegetarian', 'legumes', 'no-cook', 'quick', 'budget'], baseServings=4, covers=1,
  prepMin=10, cookMin=25, difficulty='easy',
  ingredients=[{'id': 'lentils_brown', 'qty': 250, 'unit': 'g'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'garlic', 'qty': 2, 'unit': 'clove'}, {'id': 'cumin', 'qty': 1, 'unit': 'tsp'},
               {'id': 'lemon', 'qty': 2, 'unit': 'piece'}, {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'},
               {'id': 'parsley', 'qty': 1, 'unit': 'bunch'}, {'id': 'tomato', 'qty': 2, 'unit': 'piece'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'chili_flakes', 'qty': 1, 'unit': 'pinch'}],
  steps={'en': [
      'Boil the rinsed lentils in plenty of water 20 to 25 minutes, until they are soft but still hold their shape. Lentils for a salad must not turn to paste.',
      'While they cook, slice the onion thin, salt it, and leave it 10 minutes, then rinse it. That takes the raw bite out without cooking it.',
      'Whisk the crushed garlic, cumin, chili flakes, lemon juice and oil in the bowl you will serve from.',
      'Drain the lentils and tip them in while they are still hot, so they take the dressing.',
      'Fold in the onion, the diced tomato and the chopped parsley, taste for salt and lemon, and serve warm or cold.'],
    'ar': [
      'اسلق العدس المغسول في ماء كثير ٢٠ إلى ٢٥ دقيقة حتى يلين ويبقى محتفظًا بشكله. عدس السلطة يجب ألا يصير معجونًا.',
      'أثناء السلق، اشرح البصل رقيقًا وملّحه واتركه ١٠ دقائق ثم اغسله. هذا يزيل لسعته النيئة دون طهيه.',
      'اخفق الثوم المدقوق والكمون والشطة وعصير الليمون والزيت في وعاء التقديم نفسه.',
      'صفّ العدس واسكبه فيه وهو ساخن، حتى يأخذ التتبيلة.',
      'أضف البصل والطماطم المكعبات والبقدونس المفروم، وتذوق الملح والليمون، وقدّمها دافئة أو باردة.']},
  tips={'en': 'Dress it hot. Cold lentils stay firm and the dressing slides off them.',
        'ar': 'تبّلها ساخنة. العدس البارد يبقى متماسكًا والتتبيلة تنزلق عنه.'},
  leftover={'en': 'Keeps 3 days chilled and is better on the second day. Taste for lemon again before serving.',
            'ar': 'تبقى ٣ أيام في الثلاجة وهي أفضل في اليوم الثاني. تذوق الليمون مرة أخرى قبل التقديم.'},
  allergens=[],
)

R(
  id='potato_stew',
  name={'en': 'Potato Stew', 'ar': 'يخنة بطاطا'},
  desc={'en': 'Potatoes and tomato cooked down with garlic and coriander until the sauce clings: the dinner a household makes when the week ran out.',
        'ar': 'بطاطا وطماطم تُطهى مع الثوم والكزبرة حتى تلتصق الصلصة: عشاء تصنعه الأسرة حين ينتهي الأسبوع.'},
  cuisine='levantine', tags=['vegetarian', 'stew', 'budget', 'one-pot', 'comfort'], baseServings=6, covers=2,
  prepMin=15, cookMin=35, difficulty='easy',
  ingredients=[{'id': 'potato', 'qty': 1200, 'unit': 'g'}, {'id': 'tomato', 'qty': 5, 'unit': 'piece'},
               {'id': 'tomato_paste', 'qty': 2, 'unit': 'tbsp'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'garlic', 'qty': 6, 'unit': 'clove'}, {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'},
               {'id': 'coriander_ground', 'qty': 1, 'unit': 'tsp'}, {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}, {'id': 'salt', 'qty': 2, 'unit': 'tsp'},
               {'id': 'chili_flakes', 'qty': 1, 'unit': 'pinch'}],
  steps={'en': [
      'Peel the potatoes and cut them into large chunks. Small pieces dissolve and the stew turns to soup.',
      'Brown them in half the oil for 6 minutes and lift them out. This is what keeps them whole later.',
      'Soften the onion 8 minutes, then add the garlic, ground coriander, chili flakes and tomato paste for 1 minute.',
      'Add the chopped tomato and 400 ml water, bring to a simmer, then return the potatoes with the salt.',
      'Cook covered 20 to 25 minutes, until a knife goes in with no resistance and the sauce has thickened around them.',
      'Stir in the chopped coriander and the lemon juice off the heat and serve with bread or rice.'],
    'ar': [
      'قشّر البطاطا وقطعها قطعًا كبيرة. القطع الصغيرة تذوب وتصير اليخنة شوربة.',
      'حمّرها في نصف الزيت ٦ دقائق وارفعها. هذا ما يحفظها كاملة لاحقًا.',
      'ليّن البصل ٨ دقائق، ثم أضف الثوم والكزبرة المطحونة والشطة ومعجون الطماطم دقيقة واحدة.',
      'أضف الطماطم المفرومة و٤٠٠ مل ماء واتركها حتى الغليان، ثم أعد البطاطا مع الملح.',
      'اطهها مغطاة ٢٠ إلى ٢٥ دقيقة حتى تدخل السكين بلا مقاومة وتثقل الصلصة حولها.',
      'قلّب فيها الكزبرة المفرومة وعصير الليمون بعيدًا عن النار وقدّمها مع الخبز أو الأرز.']},
  tips={'en': 'Brown the potatoes first. Raw potatoes dropped into tomato go floury and the sauce turns cloudy and flat.',
        'ar': 'حمّر البطاطا أولًا. البطاطا النيئة في الطماطم تصير طحينية وتصير الصلصة عكرة ومسطحة.'},
  leftover={'en': 'Keeps 3 days chilled and thickens. Reheat with a splash of water; the potatoes will break a little, which is fine.',
            'ar': 'تبقى ٣ أيام في الثلاجة وتثقل. سخّنها مع رشة ماء؛ تتفتت البطاطا قليلًا ولا بأس.'},
  allergens=[],
)

R(
  id='hummus_with_mince',
  name={'en': 'Hummus with Minced Meat', 'ar': 'حمص باللحمة'},
  desc={'en': 'Hummus spread in a bowl with hot mince and pine nuts spooned over the middle, so the oil runs into the dip at the table.',
        'ar': 'حمص مفروش في وعاء تُسكب عليه لحمة ساخنة وصنوبر في الوسط، فيسيل الزيت في الغموس على المائدة.'},
  cuisine='levantine', tags=['beef', 'quick', 'legumes'], baseServings=4, covers=1,
  prepMin=15, cookMin=15, difficulty='easy',
  ingredients=[{'id': 'chickpeas_can', 'qty': 800, 'unit': 'g'}, {'id': 'tahini', 'qty': 100, 'unit': 'g'},
               {'id': 'lemon', 'qty': 2, 'unit': 'piece'}, {'id': 'garlic', 'qty': 2, 'unit': 'clove'},
               {'id': 'beef_mince', 'qty': 250, 'unit': 'g'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'pine_nuts', 'qty': 40, 'unit': 'g'}, {'id': 'seven_spice', 'qty': 1, 'unit': 'tsp'},
               {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
               {'id': 'parsley', 'qty': 15, 'unit': 'g'}],
  steps={'en': [
      'Drain the chickpeas, warm them in a pan of water 5 minutes, and blend them with the tahini, lemon juice, garlic and salt, adding ice water until pale and light.',
      'Spread the hummus on a shallow bowl with the back of a spoon, leaving a wide hollow in the middle.',
      'Brown the chopped onion in the oil, then add the mince and seven spice and cook hard 8 minutes, until the meat is dark and crisp at the edges.',
      'Toast the pine nuts in a dry pan 2 minutes and add them to the meat.',
      'Spoon the meat into the hollow while both are hot, so the oil runs into the hummus, and scatter the parsley.'],
    'ar': [
      'صفّ الحمص وسخّنه في طنجرة ماء ٥ دقائق، واخفقه مع الطحينة وعصير الليمون والثوم والملح، مع إضافة ماء مثلج حتى يفتح ويخف.',
      'افرد الحمص في وعاء عريض بظهر الملعقة مع ترك حفرة واسعة في الوسط.',
      'حمّر البصل المفروم في الزيت، ثم أضف اللحمة والبهارات السبع واطه على حرارة عالية ٨ دقائق حتى يغمق اللحم ويتقصف طرفه.',
      'حمّص الصنوبر في مقلاة جافة دقيقتين وأضفه إلى اللحم.',
      'اسكب اللحم في الحفرة وكلاهما ساخن، فيسيل الزيت في الحمص، ورشّ البقدونس.']},
  tips={'en': 'Hot meat into cold hummus, never the other way. If the hummus is warm too, the oil sinks and the top looks dry.',
        'ar': 'لحم ساخن في حمص بارد، لا العكس. إن كان الحمص دافئًا أيضًا غطس الزيت وبدا السطح جافًا.'},
  leftover={'en': 'Keeps 2 days, the two parts separately. Reheat the meat hard and spread fresh hummus; mixed together it goes grainy.',
            'ar': 'يبقى يومين، والجزءان منفصلان. سخّن اللحم بقوة وافرد حمصًا طازجًا؛ مختلطان يصيران حبيبيين.'},
  allergens=['nuts', 'sesame'],
  cookSafety={'en': 'The mince must reach 71°C through, and it has to be cooked hard enough to brown rather than grey: browning is where the flavour is and it is also when the meat is done.',
              'ar': 'يجب أن تصل اللحمة إلى ٧١°م في كل طبقاتها، وأن تُطهى بقوة حتى تتحمر لا أن ترمد: التحمير هو النكهة وهو أيضًا وقت نضج اللحم.'},
)

R(
  id='zucchini_cheese_bake',
  name={'en': 'Zucchini and Cheese Bake', 'ar': 'كوسا بالجبنة'},
  desc={'en': 'Sliced zucchini layered with white cheese and egg, baked until the top sets and the edges brown.',
        'ar': 'كوسا مقطعة شرائح مرصوصة مع جبنة بيضاء وبيض، تُخبز حتى يتماسك الوجه وتتحمر الحواف.'},
  cuisine='levantine', tags=['vegetarian', 'baked', 'tray', 'budget'], baseServings=4, covers=1,
  prepMin=20, cookMin=35, difficulty='easy',
  ingredients=[{'id': 'zucchini', 'qty': 900, 'unit': 'g'}, {'id': 'akkawi', 'qty': 250, 'unit': 'g'},
               {'id': 'eggs', 'qty': 4, 'unit': 'piece'}, {'id': 'milk', 'qty': 150, 'unit': 'ml'},
               {'id': 'flour', 'qty': 2, 'unit': 'tbsp'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'}, {'id': 'dried_mint', 'qty': 1, 'unit': 'tsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'black_pepper', 'qty': 1, 'unit': 'pinch'}],
  steps={'en': [
      'Slice the zucchini into 5 mm rounds, salt them in a colander 15 minutes, then press them dry. Without that the bake weeps water and never sets.',
      'Soften the sliced onion in the oil 8 minutes and let it cool a little.',
      'Beat the eggs with the milk, flour, dried mint, pepper and a pinch of salt, then stir in the crumbled cheese and the onion.',
      'Layer the zucchini in an oiled dish and pour the egg mix over, pressing the slices down so the liquid covers them.',
      'Bake at 190°C for 30 to 35 minutes, until the top is set and the edges are brown. A wobble in the middle means five more minutes.',
      'Rest 10 minutes before cutting, or it will slide apart on the plate.'],
    'ar': [
      'قطّع الكوسا حلقات ٥ مم، وملّحها في مصفاة ١٥ دقيقة، ثم اضغطها حتى تجف. بدون ذلك تبكي الصينية ماءً ولا تتماسك أبدًا.',
      'ليّن البصل المشرح في الزيت ٨ دقائق واتركه يبرد قليلًا.',
      'اخفق البيض مع الحليب والطحين والنعنع المجفف والفلفل ورشة ملح، ثم أضف الجبنة المفتتة والبصل.',
      'رصّ الكوسا في طبق مدهون واسكب خليط البيض فوقها، واضغط الشرائح لأسفل ليغطيها السائل.',
      'اخبز على ١٩٠°م ٣٠ إلى ٣٥ دقيقة حتى يتماسك الوجه وتتحمر الحواف. الاهتزاز في الوسط يعني خمس دقائق أخرى.',
      'اتركها ١٠ دقائق قبل التقطيع، وإلا انزلقت في الطبق.']},
  tips={'en': 'Salt and press the zucchini. This is the whole difference between a bake and a puddle.',
        'ar': 'ملّح الكوسا واضغطها. هذا هو الفرق كله بين صينية وبِركة.'},
  leftover={'en': 'Keeps 2 days chilled and reheats well covered. Cold it slices neatly for a lunchbox.',
            'ar': 'تبقى يومين في الثلاجة وتُسخن جيدًا مغطاة. باردة تُقطع بانتظام لعلبة الغداء.'},
  allergens=['dairy', 'eggs', 'gluten'],
  cookSafety={'en': 'The egg has to be set through, not just on top: 71°C in the middle, and no wobble when the dish is nudged.',
              'ar': 'يجب أن يتماسك البيض في كل الطبقات لا في السطح فقط: ٧١°م في الوسط، وبلا اهتزاز عند تحريك الطبق.'},
)

R(
  id='tuna_pasta_salad',
  name={'en': 'Tuna Pasta Salad', 'ar': 'سلطة معكرونة بالتونة'},
  desc={'en': 'Pasta, tuna, tomato and olives with a lemon and oil dressing: the lunch that survives a bag and does not need a fridge for an hour.',
        'ar': 'معكرونة وتونة وطماطم وزيتون مع تتبيلة ليمون وزيت: غداء يتحمل الحقيبة ولا يحتاج ثلاجة لساعة.'},
  cuisine='levantine', tags=['fish', 'quick', 'budget', 'no-cook'], baseServings=4, covers=1,
  prepMin=15, cookMin=10, difficulty='easy',
  ingredients=[{'id': 'pasta_small', 'qty': 300, 'unit': 'g'}, {'id': 'tuna_can', 'qty': 2, 'unit': 'can'},
               {'id': 'tomato', 'qty': 3, 'unit': 'piece'}, {'id': 'cucumber', 'qty': 1, 'unit': 'piece'},
               {'id': 'green_olives', 'qty': 80, 'unit': 'g'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'lemon', 'qty': 2, 'unit': 'piece'}, {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'},
               {'id': 'parsley', 'qty': 1, 'unit': 'bunch'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
               {'id': 'black_pepper', 'qty': 1, 'unit': 'pinch'}],
  steps={'en': [
      'Boil the pasta in well salted water until just tender, then drain it and rinse it under cold water. Rinsing is right here and wrong in a hot dish: it stops the pasta sticking into one lump.',
      'Drain the tuna properly and flake it with a fork.',
      'Dice the tomato and cucumber, slice the onion thin and rinse it under cold water for a minute.',
      'Whisk the lemon juice, oil, salt and pepper in the bowl, then add the pasta and turn it until every piece is coated.',
      'Fold in the tuna, vegetables, olives and parsley, and taste for lemon. Serve now, or keep it 4 hours chilled.'],
    'ar': [
      'اسلق المعكرونة في ماء مملح جيدًا حتى تلين قليلًا، ثم صفّها واغسلها بماء بارد. الغسل صحيح هنا وخطأ في طبق ساخن: يمنع المعكرونة من التلاصق كتلة واحدة.',
      'صفّ التونة جيدًا وفتّتها بالشوكة.',
      'قطّع الطماطم والخيار مكعبات، واشرح البصل رقيقًا واغسله بماء بارد دقيقة.',
      'اخفق عصير الليمون والزيت والملح والفلفل في الوعاء، ثم أضف المعكرونة وقلّبها حتى تتغلف كل قطعة.',
      'أضف التونة والخضار والزيتون والبقدونس، وتذوق الليمون. قدّمها الآن، أو احفظها ٤ ساعات مبردة.']},
  tips={'en': 'Dress the pasta while it is cold and the vegetables while they are dry. Water from either one makes the dressing slide to the bottom.',
        'ar': 'تبّل المعكرونة وهي باردة والخضار وهي جافة. الماء من أحدهما يجعل التتبيلة تنزل إلى القاع.'},
  leftover={'en': 'Keeps 1 day chilled. After that the cucumber gives up and the pasta drinks all the dressing.',
            'ar': 'تبقى يومًا في الثلاجة. بعدها يستسلم الخيار وتشرب المعكرونة التتبيلة كلها.'},
  allergens=['fish', 'gluten'],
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
