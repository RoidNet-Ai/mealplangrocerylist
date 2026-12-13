import json, collections

P = 'assets/data/recipes_all.json'
rs = json.load(open(P))
have = {r['id'] for r in rs}
ing = set(json.load(open('assets/data/ingredients.json')))

new = []

def R(**kw):
    new.append(kw)

R(
  id='samke_harra',
  name={'en': 'Samke Harra', 'ar': 'سمكة حرة'},
  desc={'en': 'Baked fish under a sharp tahini sauce with walnuts and coriander, the way the coast does it.',
        'ar': 'سمك مخبوز تحت صلصة طحينة حارة مع الجوز والكزبرة، كما تفعلها مدن الساحل.'},
  cuisine='levantine', tags=['fish', 'baked', 'tray'], baseServings=4, covers=1,
  prepMin=15, cookMin=25, difficulty='medium',
  ingredients=[{'id': 'white_fish', 'qty': 800, 'unit': 'g'}, {'id': 'tahini', 'qty': 100, 'unit': 'g'},
               {'id': 'walnuts', 'qty': 60, 'unit': 'g'}, {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'},
               {'id': 'garlic', 'qty': 4, 'unit': 'clove'}, {'id': 'lemon', 'qty': 2, 'unit': 'piece'},
               {'id': 'onion', 'qty': 1, 'unit': 'piece'}, {'id': 'tomato', 'qty': 2, 'unit': 'piece'},
               {'id': 'cumin', 'qty': 1, 'unit': 'tsp'}, {'id': 'chili_flakes', 'qty': 1, 'unit': 'tsp'},
               {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'}],
  steps={'en': [
      'Heat the oven to 200°C. Pat the fish dry, salt it, and lay it in an oiled tray.',
      'Whisk the tahini with the juice of one lemon, the crushed garlic, cumin and chili flakes. Add cold water a spoon at a time until it turns pale and pourable: it seizes before it loosens, so keep going.',
      'Chop the onion and tomato and scatter them around the fish, then pour the tahini over the top.',
      'Roast 20 to 25 minutes, until the sauce sets at the edges and the fish flakes at its thickest point.',
      'Toast the walnuts in a dry pan 3 minutes, crush them, and scatter with the chopped coriander and the second lemon in wedges.'],
    'ar': [
      'سخّن الفرن على ٢٠٠°م. جفّف السمك بالمناديل وملّحه ورتبه في صينية مدهونة.',
      'اخفق الطحينة مع عصير ليمونة والثوم المدقوق والكمون والشطة. أضف ماء باردًا ملعقة بعد ملعقة حتى تفتح ويصير لونها فاتحًا: الطحينة تتكتل قبل أن تفتح، فواصل التحريك.',
      'افرم البصل والطماطم ووزعهما حول السمك، ثم اسكب الطحينة فوقه.',
      'اشوه ٢٠ إلى ٢٥ دقيقة حتى تتماسك الصلصة عند الحواف ويتفتت السمك عند أسمك نقطة.',
      'حمّص الجوز في مقلاة جافة ٣ دقائق واكسره، ورشّه مع الكزبرة المفرومة والليمونة الثانية مقطعة.']},
  tips={'en': 'The tahini looks ruined halfway through the water: thick and grainy. Keep adding water and it comes back smooth and pale.',
        'ar': 'تبدو الطحينة تالفة في منتصف إضافة الماء: ثقيلة وحبيبية. واصل إضافة الماء وتعود ناعمة وفاتحة.'},
  leftover={'en': 'Keeps 2 days chilled. Reheat covered at 180°C for 10 minutes with a spoonful of water so the sauce loosens again.',
            'ar': 'تبقى يومين في الثلاجة. سخّنها مغطاة على ١٨٠°م عشر دقائق مع ملعقة ماء حتى تفتح الصلصة مرة أخرى.'},
  allergens=['fish', 'sesame', 'nuts'],
  cookSafety={'en': 'Fish is done when it reaches 63°C at the thickest part and separates into flakes. If it still holds together, give it five more minutes.',
              'ar': 'ينضج السمك عند وصوله ٦٣°م في أسمك جزء وتفتته إلى رقائق. إذا بقي متماسكًا فأعطه خمس دقائق أخرى.'},
)

R(
  id='tabbouleh',
  name={'en': 'Tabbouleh', 'ar': 'تبولة'},
  desc={'en': 'A herb salad with a little bulgur, not a bulgur salad with a little herb: parsley by the bunch, lemon, and mint.',
        'ar': 'سلطة أعشاب مع قليل من البرغل، لا سلطة برغل مع قليل من الأعشاب: بقدونس بالحزم وليمون ونعنع.'},
  cuisine='levantine', tags=['no-cook', 'green', 'vegetarian', 'quick'], baseServings=4, covers=1,
  prepMin=25, cookMin=0, difficulty='easy',
  ingredients=[{'id': 'parsley', 'qty': 2, 'unit': 'bunch'}, {'id': 'mint_fresh', 'qty': 1, 'unit': 'bunch'},
               {'id': 'bulgur_fine', 'qty': 60, 'unit': 'g'}, {'id': 'tomato', 'qty': 3, 'unit': 'piece'},
               {'id': 'cucumber', 'qty': 1, 'unit': 'piece'}, {'id': 'spring_onion', 'qty': 4, 'unit': 'piece'},
               {'id': 'lemon', 'qty': 2, 'unit': 'piece'}, {'id': 'olive_oil', 'qty': 4, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'black_pepper', 'qty': 1, 'unit': 'pinch'}],
  steps={'en': [
      'Rinse the bulgur in a sieve, then soak it in the juice of one lemon 10 minutes, until it softens and still has a bite.',
      'Wash the parsley and mint and dry them properly in a towel. Wet herbs chop into paste and the salad turns to mush.',
      'Strip the parsley leaves from the thick stalks and chop them fine. Chop the mint and the spring onions small.',
      'Dice the tomato and cucumber small, salt them, and tip them into the bowl with the bulgur.',
      'Add the herbs, the oil, the second lemon and the pepper. Toss, taste for salt and lemon, and rest 15 minutes before serving.'],
    'ar': [
      'اغسل البرغل في مصفاة ثم انقعه في عصير ليمونة ١٠ دقائق حتى يلين ويبقى فيه قليل من القوام.',
      'اغسل البقدونس والنعنع وجففهما جيدًا في منشفة. العشب المبلل يُفرم معجونًا وتصير السلطة طينية.',
      'افصل أوراق البقدونس عن السيقان الغليظة وافرمها ناعمًا. افرم النعنع والبصل الأخضر صغيرًا.',
      'قطّع الطماطم والخيار صغيرًا وملّحهما وأضفهما إلى البرغل في الوعاء.',
      'أضف الأعشاب والزيت والليمونة الثانية والفلفل. اقلب وتذوق الملح والليمون واتركها ربع ساعة قبل التقديم.']},
  tips={'en': 'Dry the herbs twice if you have to. Water is the only thing that ruins tabbouleh.',
        'ar': 'جفف الأعشاب مرتين إن لزم. الماء هو الشيء الوحيد الذي يفسد التبولة.'},
  leftover={'en': 'Best the day it is made. The next day, drain it and add fresh lemon and parsley rather than more oil.',
            'ar': 'أفضل ما تكون يوم تحضيرها. في اليوم التالي صفّها وأضف ليمونًا وبقدونسًا طازجًا بدل مزيد من الزيت.'},
  allergens=['gluten'],
)

R(
  id='kisir',
  name={'en': 'Kisir', 'ar': 'كيسير'},
  desc={'en': 'Turkish bulgur salad with tomato paste, pomegranate molasses and a lot of parsley, scooped into lettuce leaves.',
        'ar': 'سلطة برغل تركية بمعجون الطماطم ودبس الرمان والبقدونس الكثير، تُؤخذ بأوراق الخس.'},
  cuisine='turkish', tags=['no-cook', 'grain', 'vegetarian', 'quick', 'budget'], baseServings=4, covers=1,
  prepMin=20, cookMin=0, difficulty='easy',
  ingredients=[{'id': 'bulgur_coarse', 'qty': 200, 'unit': 'g'}, {'id': 'tomato_paste', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'pomegranate_molasses', 'qty': 1, 'unit': 'tbsp'}, {'id': 'cucumber', 'qty': 1, 'unit': 'piece'},
               {'id': 'spring_onion', 'qty': 4, 'unit': 'piece'}, {'id': 'parsley', 'qty': 1, 'unit': 'bunch'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}, {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'},
               {'id': 'chili_flakes', 'qty': 1, 'unit': 'tsp'}, {'id': 'cumin', 'qty': 1, 'unit': 'tsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'lettuce', 'qty': 1, 'unit': 'piece'}],
  steps={'en': [
      'Tip the bulgur into a bowl, pour 300 ml boiling water over it, cover, and leave 20 minutes until every grain has taken the water.',
      'Stir the tomato paste, pomegranate molasses, oil, cumin and chili flakes together, then work them through the warm bulgur with a fork.',
      'Dice the cucumber small and slice the spring onions thin.',
      'Fold in the cucumber, spring onion, chopped parsley and the lemon juice, then salt to taste.',
      'Leave 15 minutes, then serve in lettuce leaves or spooned into a bowl.'],
    'ar': [
      'ضع البرغل في وعاء واسكب عليه ٣٠٠ مل ماء مغلي وغطّه واتركه ٢٠ دقيقة حتى تشرب كل حبة الماء.',
      'اخلط معجون الطماطم ودبس الرمان والزيت والكمون والشطة، ثم أدخلها في البرغل الدافئ بالشوكة.',
      'قطّع الخيار صغيرًا واشرح البصل الأخضر رقيقًا.',
      'أضف الخيار والبصل الأخضر والبقدونس المفروم وعصير الليمون ثم ملّح حسب الطعم.',
      'اتركها ربع ساعة ثم قدّمها في أوراق الخس أو في وعاء.']},
  tips={'en': 'Warm bulgur takes the paste; cold bulgur leaves it in red streaks through the grain.',
        'ar': 'البرغل الدافئ يتشرب المعجون؛ البرغل البارد يترك خطوطًا حمراء بين الحبوب.'},
  leftover={'en': 'Keeps 2 days chilled and is better on the second day. Add lemon before serving, not oil.',
            'ar': 'تبقى يومين في الثلاجة وتكون أفضل في اليوم الثاني. أضف الليمون قبل التقديم لا الزيت.'},
  allergens=['gluten'],
)

R(
  id='baba_ghanoush',
  name={'en': 'Baba Ghanoush', 'ar': 'بابا غنوج'},
  desc={'en': 'Aubergine charred whole until it collapses, then drained and mashed by hand with tahini and lemon.',
        'ar': 'باذنجان يُشوى كاملًا حتى يتلبد، ثم يُصفّى ويُهرس باليد مع الطحينة والليمون.'},
  cuisine='levantine', tags=['vegetarian', 'grill'], baseServings=4, covers=1,
  prepMin=10, cookMin=25, difficulty='easy',
  ingredients=[{'id': 'eggplant', 'qty': 3, 'unit': 'piece'}, {'id': 'tahini', 'qty': 60, 'unit': 'g'},
               {'id': 'garlic', 'qty': 2, 'unit': 'clove'}, {'id': 'lemon', 'qty': 2, 'unit': 'piece'},
               {'id': 'yogurt', 'qty': 2, 'unit': 'tbsp'}, {'id': 'olive_oil', 'qty': 3, 'unit': 'tbsp'},
               {'id': 'cumin', 'qty': 1, 'unit': 'pinch'}, {'id': 'salt', 'qty': 1, 'unit': 'tsp'},
               {'id': 'parsley', 'qty': 15, 'unit': 'g'}],
  steps={'en': [
      'Prick the aubergines and char them whole over a flame or under a hot grill 25 minutes, turning, until the skin blisters and the flesh collapses.',
      'Put them in a bowl and cover 10 minutes: the steam loosens the skin from the flesh.',
      'Peel them, then tip the flesh into a sieve for 15 minutes and press gently. That dark water is bitter and it makes the dip watery.',
      'Mash with a fork, not a blender. Stir in the tahini, crushed garlic, yogurt, lemon juice, cumin and salt.',
      'Spread on a plate with the back of a spoon, pour the oil over, and scatter the chopped parsley.'],
    'ar': [
      'اثقب الباذنجان واشوه كاملًا على لهب أو تحت شواية ساخنة ٢٥ دقيقة مع التقليب حتى تتقرح القشرة ويتلبد اللب.',
      'ضعه في وعاء وغطّه ١٠ دقائق: البخار يفصل القشرة عن اللب.',
      'انزع القشر ثم ضع اللب في مصفاة ربع ساعة واضغط بلطف. ذلك الماء الغامق مرّ ويجعل الغموس مائيًا.',
      'اهرسه بالشوكة لا بالخلاط. أضف الطحينة والثوم المدقوق واللبن وعصير الليمون والكمون والملح.',
      'افرده في طبق بظهر الملعقة واسكب الزيت ورشّ البقدونس المفروم.']},
  tips={'en': 'A blender turns the flesh to glue. A fork leaves it with texture, which is the point of the dish.',
        'ar': 'الخلاط يحوّل اللب إلى غراء. الشوكة تترك فيه قوامًا، وهو معنى الطبق.'},
  leftover={'en': 'Keeps 3 days chilled under a film of oil. Stir and taste for lemon before serving.',
            'ar': 'يبقى ٣ أيام في الثلاجة تحت طبقة زيت. حرّكه وتذوق الليمون قبل التقديم.'},
  allergens=['dairy', 'sesame'],
)

R(
  id='shish_kebab',
  name={'en': 'Shish Kebab', 'ar': 'شيش كباب'},
  desc={'en': 'Cubes of lamb marinated in onion juice and spice, grilled hard and fast with tomato and pepper between them.',
        'ar': 'مكعبات لحم غنم متبّلة بماء البصل والبهار، تُشوى على حرارة عالية مع طماطم وفلفل بينها.'},
  cuisine='levantine', tags=['lamb', 'grill', 'batch'], baseServings=4, covers=1,
  prepMin=20, cookMin=12, difficulty='medium',
  ingredients=[{'id': 'lamb_shoulder', 'qty': 800, 'unit': 'g'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'garlic', 'qty': 3, 'unit': 'clove'}, {'id': 'seven_spice', 'qty': 1, 'unit': 'tsp'},
               {'id': 'black_pepper', 'qty': 1, 'unit': 'tsp'}, {'id': 'olive_oil', 'qty': 2, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'tomato', 'qty': 2, 'unit': 'piece'},
               {'id': 'bell_pepper', 'qty': 1, 'unit': 'piece'}, {'id': 'sumac', 'qty': 1, 'unit': 'tsp'}],
  steps={'en': [
      'Cut the lamb into 3 cm cubes and trim the hard fat, leaving a thin layer: that layer is what keeps the cubes juicy.',
      'Grate the onion and squeeze the pulp for its juice. Mix the juice with crushed garlic, seven spice, pepper and oil.',
      'Turn the lamb in the marinade, cover, and leave 2 hours at room temperature or overnight in the fridge.',
      'Thread the cubes on skewers with pieces of tomato and pepper, packed close but not pressed tight.',
      'Grill over high heat 10 to 12 minutes, turning every few minutes, until charred outside and just cooked through.',
      'Rest 5 minutes, then salt and dust with sumac. Salt before grilling draws the juice out onto the coals.'],
    'ar': [
      'قطّع لحم الغنم إلى مكعبات ٣ سم واقطع الشحم الصلب مع إبقاء طبقة رقيقة: تلك الطبقة تحفظ العصارة.',
      'ابشر البصل واعصر لبّه لتحصل على مائه. اخلط الماء مع الثوم المدقوق والبهارات السبع والفلفل والزيت.',
      'قلّب اللحم في التتبيلة وغطّه واتركه ساعتين في حرارة الغرفة أو ليلة كاملة في الثلاجة.',
      'أدخل المكعبات في الأسياخ مع قطع الطماطم والفلفل، متراصة دون ضغط.',
      'اشوِ على حرارة عالية ١٠ إلى ١٢ دقيقة مع التقليب كل بضع دقائق حتى يتقرح السطح وينضج اللحم.',
      'اتركه ٥ دقائق ثم ملّحه ورشّ عليه السماق. التمليح قبل الشوي يسحب العصارة إلى الجمر.']},
  tips={'en': 'Onion juice, not onion pieces: pieces burn and leave a bitter black coat on the meat.',
        'ar': 'ماء البصل لا قطع البصل: القطع تحترق وتترك طبقة سوداء مرة على اللحم.'},
  leftover={'en': 'Keeps 2 days chilled. Slice it into bread or reheat in a hot pan 3 minutes; a microwave turns it grey.',
            'ar': 'يبقى يومين في الثلاجة. اقطعه في الخبز أو سخّنه في مقلاة ساخنة ٣ دقائق؛ الميكروويف يرمّده.'},
  allergens=[],
  cookSafety={'en': 'Lamb should reach 71°C in the centre. Cut into the thickest cube: the juices should run clear, not pink.',
              'ar': 'يجب أن يصل لحم الغنم إلى ٧١°م في الوسط. اقطع أسمك مكعب: يجب أن تسيل عصارته صافية لا وردية.'},
)

R(
  id='basbousa',
  name={'en': 'Basbousa', 'ar': 'بسبوسة'},
  desc={'en': 'Semolina cake soaked in lemon syrup, cut into diamonds with an almond pressed into each.',
        'ar': 'كيك سميد مشرّب بالقطر والليمون، يُقطع معينات وتُضغط لوزة في وسط كل واحدة.'},
  cuisine='egyptian', tags=['baked', 'batch', 'comfort'], baseServings=8, covers=1,
  prepMin=15, cookMin=35, difficulty='easy',
  ingredients=[{'id': 'semolina', 'qty': 300, 'unit': 'g'}, {'id': 'yogurt', 'qty': 200, 'unit': 'g'},
               {'id': 'sugar', 'qty': 350, 'unit': 'g'}, {'id': 'butter', 'qty': 100, 'unit': 'g'},
               {'id': 'baking_soda', 'qty': 1, 'unit': 'tsp'}, {'id': 'almonds', 'qty': 40, 'unit': 'g'},
               {'id': 'lemon', 'qty': 1, 'unit': 'piece'}],
  steps={'en': [
      'Melt the butter and mix it with the semolina, yogurt, 200 g of the sugar and the baking soda. Leave 20 minutes so the semolina drinks and the cake stops tasting of grit.',
      'Heat the oven to 180°C. Press the mix into an oiled tray about 3 cm deep and cut diamonds with a knife before baking.',
      'Press an almond into the middle of each diamond.',
      'Bake 30 to 35 minutes, until the top is golden and the edges pull away from the tray.',
      'While it bakes, boil the remaining 150 g sugar with 150 ml water and the lemon juice 5 minutes, until it thickens slightly.',
      'Pour the hot syrup over the hot cake a ladle at a time, then leave it 1 hour before cutting again along the same lines.'],
    'ar': [
      'أذب الزبدة واخلطها مع السميد واللبن و٢٠٠ غ من السكر وصودا الخبز. اتركه ٢٠ دقيقة حتى يشرب السميد ويتوقف الطعم الحبيبي.',
      'سخّن الفرن على ١٨٠°م. اضغط الخليط في صينية مدهونة بعمق ٣ سم واقطعه معينات بالسكين قبل الخبز.',
      'اضغط لوزة في وسط كل معين.',
      'اخبز ٣٠ إلى ٣٥ دقيقة حتى يصفرّ السطح وتنفصل الحواف عن الصينية.',
      'أثناء الخبز اغلي ما بقي من السكر مع ١٥٠ مل ماء وعصير الليمون ٥ دقائق حتى يثقل قليلًا.',
      'اسكب القطر الساخن على القالب الساخن مغرفة بعد مغرفة، واتركه ساعة قبل التقطيع مرة أخرى على الخطوط نفسها.']},
  tips={'en': 'Cut before baking and again after the syrup: the first cut stops it doming, the second keeps the diamonds clean.',
        'ar': 'اقطعه قبل الخبز ومرة بعد القطر: القطع الأول يمنع الانتفاخ في الوسط، والثاني يحفظ المعينات نظيفة.'},
  leftover={'en': 'Keeps 4 days in a tin at room temperature, and it is better on the second day once the syrup has settled.',
            'ar': 'تبقى ٤ أيام في علبة في حرارة الغرفة، وهي أفضل في اليوم الثاني بعد أن يستقر القطر.'},
  allergens=['gluten', 'dairy', 'nuts'],
)

R(
  id='loubye_bzeit',
  name={'en': 'Green Beans in Oil', 'ar': 'لوبية بزيت'},
  desc={'en': 'Green beans cooked down in tomato and olive oil until soft and sweet, eaten warm with bread or cold the next day.',
        'ar': 'فاصولياء خضراء تُطهى بالطماطم وزيت الزيتون حتى تلين وتحلو، تُؤكل ساخنة مع الخبز أو باردة في اليوم التالي.'},
  cuisine='levantine', tags=['vegetarian', 'budget', 'green', 'one-pot'], baseServings=4, covers=2,
  prepMin=10, cookMin=30, difficulty='easy',
  ingredients=[{'id': 'green_beans', 'qty': 700, 'unit': 'g'}, {'id': 'onion', 'qty': 1, 'unit': 'piece'},
               {'id': 'garlic', 'qty': 4, 'unit': 'clove'}, {'id': 'tomato', 'qty': 4, 'unit': 'piece'},
               {'id': 'tomato_paste', 'qty': 1, 'unit': 'tbsp'}, {'id': 'olive_oil', 'qty': 5, 'unit': 'tbsp'},
               {'id': 'salt', 'qty': 1, 'unit': 'tsp'}, {'id': 'seven_spice', 'qty': 1, 'unit': 'pinch'},
               {'id': 'cilantro', 'qty': 1, 'unit': 'bunch'}, {'id': 'lemon', 'qty': 1, 'unit': 'piece'}],
  steps={'en': [
      'Top and tail the beans and cut them in half. Frozen beans go in without thawing.',
      'Soften the sliced onion in the oil over medium heat 8 minutes, without letting it colour.',
      'Add the crushed garlic, tomato paste and seven spice and stir 1 minute, until the paste darkens.',
      'Add the chopped tomato, the beans, 200 ml water and the salt. Cover and simmer 25 to 30 minutes, until a bean crushes against the side of the pan.',
      'Take it off the heat, stir in the chopped coriander and the lemon juice, and serve warm with bread or cold the next day.'],
    'ar': [
      'اقتطع طرفي الفاصولياء واقطعها نصفين. الفاصولياء المجمدة تصلح دون إذابة.',
      'ليّن البصل المشرح في الزيت على نار متوسطة ٨ دقائق دون أن يتلوّن.',
      'أضف الثوم المدقوق ومعجون الطماطم والبهارات السبع وحرّك دقيقة حتى يغمق المعجون.',
      'أضف الطماطم المفرومة والفاصولياء و٢٠٠ مل ماء والملح. غطّها واتركها ٢٥ إلى ٣٠ دقيقة حتى تُهرس حبة بضغطها على جانب الطنجرة.',
      'ارفعها عن النار وقلّب فيها الكزبرة المفرومة وعصير الليمون، وقدّمها ساخنة مع الخبز أو باردة في اليوم التالي.']},
  tips={'en': 'Cook it longer than feels right. A bean should crush against the pan, and that is where the sweetness comes from.',
        'ar': 'اطهها أطول مما يبدو صحيحًا. يجب أن تُهرس الحبة على جانب الطنجرة، ومن هنا تأتي الحلاوة.'},
  leftover={'en': 'Keeps 3 days chilled and is better cold: the oil and tomato settle into the beans overnight.',
            'ar': 'تبقى ٣ أيام في الثلاجة وتكون أفضل باردة: الزيت والطماطم يستقران في الفاصولياء ليلًا.'},
  allergens=[],
)

# ---- validation before writing ----
units = {'bunch', 'can', 'clove', 'g', 'ml', 'piece', 'pinch', 'tbsp', 'tsp'}
allergens_ok = {'dairy', 'eggs', 'fish', 'gluten', 'nuts', 'sesame', 'shellfish'}
tags_ok = {t for r in rs for t in r['tags']}
problems = []
for r in new:
    if r['id'] in have:
        problems.append(f"{r['id']} already exists")
    for i in r['ingredients']:
        if i['id'] not in ing:
            problems.append(f"{r['id']}: unknown ingredient {i['id']}")
        if i['unit'] not in units:
            problems.append(f"{r['id']}: unknown unit {i['unit']}")
    ids = [i['id'] for i in r['ingredients']]
    dup = [k for k, v in collections.Counter(ids).items() if v > 1]
    if dup:
        problems.append(f"{r['id']}: duplicate ingredient {dup}")
    if len(r['steps']['en']) != len(r['steps']['ar']):
        problems.append(f"{r['id']}: step counts differ")
    for a in r['allergens']:
        if a not in allergens_ok:
            problems.append(f"{r['id']}: unknown allergen {a}")
    for t in r['tags']:
        if t not in tags_ok:
            problems.append(f"{r['id']}: new tag {t}")
    for k in ('name', 'desc', 'tips', 'leftover'):
        if not r[k]['en'] or not r[k]['ar']:
            problems.append(f"{r['id']}: empty {k}")
    if 'cookSafety' in r and not (r['cookSafety']['en'] and r['cookSafety']['ar']):
        problems.append(f"{r['id']}: empty cookSafety")

if problems:
    print('REFUSED:')
    for p in problems:
        print(' -', p)
    raise SystemExit(1)

rs.extend(new)
json.dump(rs, open(P, 'w'), ensure_ascii=False, indent=2)
open(P, 'a').write('\n')
print('recipes now', len(rs))
print('steps total', sum(len(r['steps']['en']) for r in rs))
print('ids', [r['id'] for r in rs][-7:])
