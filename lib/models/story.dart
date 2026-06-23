import 'quiz_question.dart';

/// Model representing a single story.
class Story {
  final String id;
  final String emoji;
  final String titleEnglish;
  final String titleHindi;
  final String textEnglish;
  final String textHindi;
  final QuizQuestion quizEnglish;
  final QuizQuestion quizHindi;

  const Story({
    required this.id,
    required this.emoji,
    required this.titleEnglish,
    required this.titleHindi,
    required this.textEnglish,
    required this.textHindi,
    required this.quizEnglish,
    required this.quizHindi,
  });
}

/// A curated list of 10 interactive, kid-friendly stories with bilingual content and quizzes.
final List<Story> storiesList = [
  const Story(
    id: "pip_robot",
    emoji: "🤖",
    titleEnglish: "Pip the Robot",
    titleHindi: "पिप रोबोट",
    textEnglish: "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods. He searched under the leaves and behind the mossy rocks until he found it shining near a friendly stream!",
    textHindi: "एक समय की बात है, पिप नाम का एक प्यारा सा छोटा रोबोट फुसफुसाते हुए जंगलों में अपना एक चमकदार नीला गियर खो बैठा। उसने पत्तियों के नीचे और काईदार चट्टानों के पीछे खोज की, जब तक कि उसने इसे एक बहती हुई छोटी नदी के पास चमकते हुए नहीं पा लिया!",
    quizEnglish: QuizQuestion(
      question: "What colour was Pip the Robot's lost gear?",
      options: ["Red", "Green", "Blue", "Yellow"],
      answer: "Blue",
    ),
    quizHindi: QuizQuestion(
      question: "पिप रोबोट का खोया हुआ गियर किस रंग का था?",
      options: ["लाल", "हरा", "नीला", "पीला"],
      answer: "नीला",
    ),
  ),
  const Story(
    id: "sammy_squirrel",
    emoji: "🐿️",
    titleEnglish: "Sammy the Squirrel",
    titleHindi: "सैमी गिलहरी",
    textEnglish: "Sammy the Squirrel loved gathering golden acorns. One sunny morning, he hid his biggest acorn under a red mushroom. When he woke up from his nap, he saw a tiny ladybug sitting right on top of it!",
    textHindi: "सैमी गिलहरी को सुनहरे बलूत के फल (एकॉर्न) इकट्ठा करना बहुत पसंद था। एक धूप वाली सुबह, उसने अपना सबसे बड़ा फल एक लाल मशरूम के नीचे छिपा दिया। जब वह अपनी झपकी से जागा, तो उसने देखा कि एक छोटी सी लेडीबग ठीक उसके ऊपर बैठी थी!",
    quizEnglish: QuizQuestion(
      question: "Where did Sammy hide his biggest acorn?",
      options: ["Under a red mushroom", "Near the river", "Inside a tree hollow", "Under a green leaf"],
      answer: "Under a red mushroom",
    ),
    quizHindi: QuizQuestion(
      question: "सैमी ने अपना सबसे बड़ा बलूत का फल कहाँ छिपाया था?",
      options: ["लाल मशरूम के नीचे", "नदी के पास", "पेड़ के खोखले में", "हरी पत्ती के नीचे"],
      answer: "लाल मशरूम के नीचे",
    ),
  ),
  const Story(
    id: "bella_butterfly",
    emoji: "🦋",
    titleEnglish: "Bella the Butterfly",
    titleHindi: "बेला तितली",
    textEnglish: "Bella the Butterfly had bright purple wings. She wanted to visit the sweetest flower in the garden. She flew past the tall sunflowers and the thorny roses, landing softly on a fragrant yellow daisy.",
    textHindi: "बेला तितली के चमकीले बैंगनी रंग के पंख थे। वह बगीचे के सबसे मीठे फूल पर जाना चाहती थी। वह लंबे सूरजमुखी और कांटेदार गुलाबों के पास से उड़ती हुई, एक सुगंधित पीले डेज़ी के फूल पर धीरे से उतरी।",
    quizEnglish: QuizQuestion(
      question: "What flower did Bella land on?",
      options: ["Red rose", "Yellow daisy", "Purple tulip", "Orange lily"],
      answer: "Yellow daisy",
    ),
    quizHindi: QuizQuestion(
      question: "बेला किस फूल पर उतरी थी?",
      options: ["लाल गुलाब", "पीला डेज़ी", "बैंगनी ट्यूलिप", "नारंगी लिली"],
      answer: "पीला डेज़ी",
    ),
  ),
  const Story(
    id: "leo_cub",
    emoji: "🦁",
    titleEnglish: "Leo the Cub",
    titleHindi: "लियो शावक",
    textEnglish: "Leo the little lion cub was practicing his roar. He wanted to sound brave! He took a deep breath and let out a funny, squeaky 'squeak!' instead of a roar. A little green frog nearby giggled loudly.",
    textHindi: "लियो, शेर का छोटा बच्चा, दहाड़ने का अभ्यास कर रहा था। वह बहादुर दिखना चाहता था! उसने एक गहरी सांस ली और दहाड़ने के बजाय एक अजीब, तीखी आवाज़ 'चीं!' निकाली। पास ही एक छोटे हरे मेंढक ने ज़ोर से खिलखिलाकर हँस दिया।",
    quizEnglish: QuizQuestion(
      question: "Who giggled at Leo's squeaky roar?",
      options: ["A green frog", "A tall giraffe", "A brown monkey", "A blue bird"],
      answer: "A green frog",
    ),
    quizHindi: QuizQuestion(
      question: "लियो की तीखी दहाड़ पर कौन हँसा?",
      options: ["एक हरा मेंढक", "एक लंबा जिराफ", "एक भूरा बंदर", "एक नीला पक्षी"],
      answer: "एक हरा मेंढक",
    ),
  ),
  const Story(
    id: "oliver_owl",
    emoji: "🦉",
    titleEnglish: "Oliver the Wise Owl",
    titleHindi: "ओलिवर बुद्धिमान उल्लू",
    textEnglish: "Oliver the Owl stayed awake all night reading old books by the light of the silvery moon. One night, his reading glasses slipped and fell into a bush of sweet blueberries. A helpful firefly lit up the dark ground so Oliver could find them!",
    textHindi: "ओलिवर उल्लू चांदी जैसे चंद्रमा के प्रकाश में पुरानी किताबें पढ़ते हुए पूरी रात जागता रहता था। एक रात, उसका चश्मा फिसलकर मीठी ब्लूबेरी की झाड़ी में गिर गया। एक मददगार जुगनू ने अंधेरी ज़मीन को रोशन कर दिया ताकि ओलिवर उन्हें पा सके!",
    quizEnglish: QuizQuestion(
      question: "Who helped Oliver find his glasses?",
      options: ["A firefly", "A friendly bat", "A busy spider", "A nocturnal mouse"],
      answer: "A firefly",
    ),
    quizHindi: QuizQuestion(
      question: "ओलिवर को उसका चश्मा ढूंढने में किसने मदद की?",
      options: ["एक जुगनू", "एक अनुकूल चमगादड़", "एक व्यस्त मकड़ी", "एक रात्रिचर चूहा"],
      answer: "एक जुगनू",
    ),
  ),
  const Story(
    id: "penny_penguin",
    emoji: "🐧",
    titleEnglish: "Penny the Penguin",
    titleHindi: "पेनी पेंगुइन",
    textEnglish: "Penny the Penguin loved to slide on the shiny ice. One morning, she wanted to slide faster, so she painted her sled with bright red stripes. She zipped down the snowy hill, making a big splash in the chilly water!",
    textHindi: "पेनी पेंगुइन को चमकदार बर्फ पर फिसलना बहुत पसंद था। एक सुबह, वह तेज़ी से फिसलना चाहती थी, इसलिए उसने अपनी स्लेज को चमकीले लाल रंग की धारियों से रंगा। वह बर्फीली पहाड़ी से नीचे उतरी और ठंडे पानी में एक बड़ा छप-छप किया!",
    quizEnglish: QuizQuestion(
      question: "What color stripes did Penny paint on her sled?",
      options: ["Blue", "Yellow", "Green", "Red"],
      answer: "Red",
    ),
    quizHindi: QuizQuestion(
      question: "पेनी ने अपनी स्लेज पर किस रंग की धारियाँ बनाई थीं?",
      options: ["नीली", "पीली", "हरी", "लाल"],
      answer: "लाल",
    ),
  ),
  const Story(
    id: "cleo_cat",
    emoji: "🐱",
    titleEnglish: "Cleo's Warm Spot",
    titleHindi: "क्लियो की गर्म जगह",
    textEnglish: "Cleo the fluffy orange cat was looking for the warmest place to take a long nap. She tried the leather sofa, the kitchen mat, and the sunny windowsill. Finally, she curled up on her owner's soft knitted pink sweater.",
    textHindi: "क्लियो, शराबी नारंगी बिल्ली, एक लंबी झपकी लेने के लिए सबसे गर्म जगह की तलाश कर रही थी। उसने चमड़े के सोफे, रसोई की चटाई और धूप वाली खिड़की की कोशिश की। अंत में, वह अपने मालिक के बुने हुए मुलायम गुलाबी स्वेटर पर सो गई।",
    quizEnglish: QuizQuestion(
      question: "Where did Cleo finally fall asleep?",
      options: ["On a pink sweater", "On the leather sofa", "On the windowsill", "On the kitchen mat"],
      answer: "On a pink sweater",
    ),
    quizHindi: QuizQuestion(
      question: "क्लियो को अंततः कहाँ नींद आई?",
      options: ["एक गुलाबी स्वेटर पर", "चमड़े के सोफे पर", "खिड़की पर", "रसोई की चटाई पर"],
      answer: "एक गुलाबी स्वेटर पर",
    ),
  ),
  const Story(
    id: "toby_turtle",
    emoji: "🐢",
    titleEnglish: "Toby's Shiny Shell",
    titleHindi: "टोबी का चमकदार खोल",
    textEnglish: "Toby the Turtle was very slow but very creative. He decided to decorate his shell for the forest parade. He glued three colorful star stickers on it: one red star, one gold star, and one silver star. Everyone clapped when he walked by!",
    textHindi: "टोबी कछुआ बहुत धीमा था लेकिन बहुत रचनात्मक था। उसने जंगल की परेड के लिए अपने खोल को सजाने का फैसला किया। उसने इस पर तीन रंगीन स्टार स्टिकर चिपकाए: एक लाल तारा, एक सुनहरा तारा और एक चांदी का तारा। जब वह पास से गुजरा तो सबने तालियाँ बजाईं!",
    quizEnglish: QuizQuestion(
      question: "How many star stickers did Toby glue to his shell?",
      options: ["Two", "Three", "Four", "Five"],
      answer: "Three",
    ),
    quizHindi: QuizQuestion(
      question: "टोबी ने अपने खोल पर कितने स्टार स्टिकर चिपकाए थे?",
      options: ["दो", "तीन", "चार", "पाँच"],
      answer: "तीन",
    ),
  ),
  const Story(
    id: "sparky_dragon",
    emoji: "🐉",
    titleEnglish: "Sparky's Marshmallow",
    titleHindi: "स्पार्की का मार्शमैलो",
    textEnglish: "Sparky was a baby dragon who couldn't breathe big fire yet. He only made tiny warm puffs of purple smoke. One evening, he managed to toast a sweet white marshmallow perfectly with a small spark, sharing it with his best friend, the rabbit!",
    textHindi: "स्पार्की एक छोटा बच्चा ड्रैगन था जो अभी तक बड़ी आग नहीं निकाल सकता था। उसने केवल बैंगनी धुएं के छोटे गर्म कश बनाए। एक शाम, वह एक छोटी सी चिंगारी के साथ एक मीठे सफेद मार्शमैलो को पूरी तरह से भूनने में सफल रहा, जिसे उसने अपने सबसे अच्छे दोस्त, खरगोश के साथ साझा किया!",
    quizEnglish: QuizQuestion(
      question: "What did Sparky toast with his spark?",
      options: ["A marshmallow", "An apple", "A slice of bread", "A chestnut"],
      answer: "A marshmallow",
    ),
    quizHindi: QuizQuestion(
      question: "स्पार्की ने अपनी चिंगारी से किसे भूना था?",
      options: ["एक मार्शमैलो", "एक सेब", "रोटी का एक टुकड़ा", "एक शाहबलूत"],
      answer: "एक मार्शमैलो",
    ),
  ),
  const Story(
    id: "mimi_monkey",
    emoji: "🐵",
    titleEnglish: "Mimi's Missing Banana",
    titleHindi: "मीमी का खोया हुआ केला",
    textEnglish: "Mimi the Monkey loved bananas more than anything. One afternoon, she left her ripe yellow banana on a branch while she swung from vines. When she returned, she found that her friendly bird friend had decorated it with green leaves!",
    textHindi: "मीमी बंदर को केलों से बहुत प्यार था। एक दोपहर, वह लता से झूलते हुए अपने पके हुए पीले केले को एक शाखा पर छोड़ गई। जब वह लौटी, तो उसने पाया कि उसके अनुकूल पक्षी मित्र ने इसे हरी पत्तियों से सजाया था!",
    quizEnglish: QuizQuestion(
      question: "Who decorated Mimi's banana?",
      options: ["A bird friend", "A squirrel", "A tiny ant", "Another monkey"],
      answer: "A bird friend",
    ),
    quizHindi: QuizQuestion(
      question: "मीमी के केले को किसने सजाया था?",
      options: ["एक पक्षी मित्र", "एक गिलहरी", "एक छोटी चींटी", "दूसरा बंदर"],
      answer: "एक पक्षी मित्र",
    ),
  ),
];
