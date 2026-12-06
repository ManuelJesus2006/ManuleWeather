

import 'dart:math';

class AICities {
  static const _cities = [
    {
    'es': 'Tokio', 'en': 'Tokyo', 'fr': 'Tokyo', 'it': 'Tokyo', 'de': 'Tokio',
    'ru': 'Токио', 'pt': 'Tóquio', 'ca': 'Tòquio', 'he': 'טוקיו', 'uk': 'в Токіо',
    'ar': 'طوكيو', 'zh': '东京', 'ko': '도쿄', 'ja': '東京',
  },
  {
    'es': 'París', 'en': 'Paris', 'fr': 'Paris', 'it': 'Parigi', 'de': 'Paris',
    'ru': 'Париже', 'pt': 'Paris', 'ca': 'París', 'he': 'פריז', 'uk': 'у Парижі',
    'ar': 'باريس', 'zh': '巴黎', 'ko': '파리', 'ja': 'パリ',
  },
  {
    'es': 'Nueva York', 'en': 'New York', 'fr': 'New York', 'it': 'New York', 'de': 'New York',
    'ru': 'Нью-Йорке', 'pt': 'Nova Iorque', 'ca': 'Nova York', 'he': 'ניו יורק', 'uk': 'у Нью-Йорку',
    'ar': 'نيويورك', 'zh': '纽约', 'ko': '뉴욕', 'ja': 'ニューヨーク',
  },
  {
    'es': 'Londres', 'en': 'London', 'fr': 'Londres', 'it': 'Londra', 'de': 'London',
    'ru': 'Лондоне', 'pt': 'Londres', 'ca': 'Londres', 'he': 'לונדון', 'uk': 'у Лондоні',
    'ar': 'لندن', 'zh': '伦敦', 'ko': '런던', 'ja': 'ロンドン',
  },
  {
    'es': 'Roma', 'en': 'Rome', 'fr': 'Rome', 'it': 'Roma', 'de': 'Rom',
    'ru': 'Риме', 'pt': 'Roma', 'ca': 'Roma', 'he': 'רומא', 'uk': 'у Римі',
    'ar': 'روما', 'zh': '罗马', 'ko': '로마', 'ja': 'ローマ',
  },
  {
    'es': 'Madrid', 'en': 'Madrid', 'fr': 'Madrid', 'it': 'Madrid', 'de': 'Madrid',
    'ru': 'Мадриде', 'pt': 'Madrid', 'ca': 'Madrid', 'he': 'מדריד', 'uk': 'у Мадриді',
    'ar': 'مدريد', 'zh': '马德里', 'ko': '마드리드', 'ja': 'マドリード',
  },
  {
    'es': 'Seúl', 'en': 'Seoul', 'fr': 'Séoul', 'it': 'Seul', 'de': 'Seoul',
    'ru': 'Сеуле', 'pt': 'Seul', 'ca': 'Seül', 'he': 'סיאול', 'uk': 'у Сеулі',
    'ar': 'سيول', 'zh': '首尔', 'ko': '서울', 'ja': 'ソウル',
  },
  {
    'es': 'Sídney', 'en': 'Sydney', 'fr': 'Sydney', 'it': 'Sydney', 'de': 'Sydney',
    'ru': 'Сиднее', 'pt': 'Sydney', 'ca': 'Sydney', 'he': 'סידני', 'uk': 'у Сіднеї',
    'ar': 'سيدني', 'zh': '悉尼', 'ko': '시드니', 'ja': 'シ드ニー',
  },
  {
    'es': 'Barcelona', 'en': 'Barcelona', 'fr': 'Barcelone', 'it': 'Barcellona', 'de': 'Barcelona',
    'ru': 'Барселоне', 'pt': 'Barcelona', 'ca': 'Barcelona', 'he': 'ברצלונה', 'uk': 'у Барселоні',
    'ar': 'برشلونة', 'zh': '巴塞罗那', 'ko': '바르셀로나', 'ja': 'バルセロナ',
  },
  {
    'es': 'Berlín', 'en': 'Berlin', 'fr': 'Berlin', 'it': 'Berlino', 'de': 'Berlin',
    'ru': 'Берлине', 'pt': 'Berlim', 'ca': 'Berlín', 'he': 'ברלין', 'uk': 'у Берліні',
    'ar': 'برلين', 'zh': '柏林', 'ko': '베를린', 'ja': 'ベルリン',
  },
  {
    'es': 'Ámsterdam', 'en': 'Amsterdam', 'fr': 'Amsterdam', 'it': 'Amsterdam', 'de': 'Amsterdam',
    'ru': 'Амстердаме', 'pt': 'Amesterdão', 'ca': 'Amsterdam', 'he': 'אמסטרדם', 'uk': 'в Амстердамі',
    'ar': 'أمستردام', 'zh': '阿姆斯特丹', 'ko': '암스테르담', 'ja': 'アムステルダム',
  },
  {
    'es': 'Lisboa', 'en': 'Lisbon', 'fr': 'Lisbonne', 'it': 'Lisbona', 'de': 'Lissabon',
    'ru': 'Лиссабоне', 'pt': 'Lisboa', 'ca': 'Lisboa', 'he': 'ליסבון', 'uk': 'у Лісабоні',
    'ar': 'لشبونة', 'zh': '里斯本', 'ko': '리스본', 'ja': 'リスボン',
  },
  {
    'es': 'Buenos Aires', 'en': 'Buenos Aires', 'fr': 'Buenos Aires', 'it': 'Buenos Aires', 'de': 'Buenos Aires',
    'ru': 'Буэнос-Айресе', 'pt': 'Buenos Aires', 'ca': 'Buenos Aires', 'he': 'בואנוס איירס', 'uk': 'у Буенос-Айресі',
    'ar': 'بوينس آيرس', 'zh': '布宜诺斯艾利斯', 'ko': '부에노스아이레스', 'ja': 'ブエノスアイレス',
  },
  {
    'es': 'Ciudad de México', 'en': 'Mexico City', 'fr': 'Mexico', 'it': 'Città del Messico', 'de': 'Mexiko-Stadt',
    'ru': 'Мехико', 'pt': 'Cidade do México', 'ca': 'Ciutat de Mèxic', 'he': 'מקסיקו סיטי', 'uk': 'у Мехіко',
    'ar': 'مكسيكو سيتي', 'zh': '墨西哥城', 'ko': '멕시코시티', 'ja': 'メキシコシティ',
  },
  {
    'es': 'Río de Janeiro', 'en': 'Rio de Janeiro', 'fr': 'Rio de Janeiro', 'it': 'Rio de Janeiro', 'de': 'Rio de Janeiro',
    'ru': 'Рио-де-Жанейро', 'pt': 'Rio de Janeiro', 'ca': 'Rio de Janeiro', 'he': 'ריו דה ז׳ניירו', 'uk': 'у Ріо-де-Жанейро',
    'ar': 'ريو دي جانيرو', 'zh': '里约热内卢', 'ko': '리우데자네이루', 'ja': 'リオデジャネイロ',
  },
  {
    'es': 'Toronto', 'en': 'Toronto', 'fr': 'Toronto', 'it': 'Toronto', 'de': 'Toronto',
    'ru': 'Торонто', 'pt': 'Toronto', 'ca': 'Toronto', 'he': 'טורונטו', 'uk': 'у Торонто',
    'ar': 'تورونتو', 'zh': '多伦多', 'ko': '토론토', 'ja': 'トロント',
  },
  {
    'es': 'Dubái', 'en': 'Dubai', 'fr': 'Dubaï', 'it': 'Dubai', 'de': 'Dubai',
    'ru': 'Дубае', 'pt': 'Dubai', 'ca': 'Dubai', 'he': 'דובאי', 'uk': 'у Дубаї',
    'ar': 'دبي', 'zh': '迪拜', 'ko': '두바이', 'ja': 'ドバイ',
  },
  {
    'es': 'El Cairo', 'en': 'Cairo', 'fr': 'Le Caire', 'it': 'Il Cairo', 'de': 'Kairo',
    'ru': 'Каире', 'pt': 'Cairo', 'ca': 'El Caire', 'he': 'קהיר', 'uk': 'у Каїрі',
    'ar': 'القاهرة', 'zh': '开罗', 'ko': '카이로', 'ja': 'カイロ',
  },
  {
    'es': 'Bangkok', 'en': 'Bangkok', 'fr': 'Bangkok', 'it': 'Bangkok', 'de': 'Bangkok',
    'ru': 'Бангкоке', 'pt': 'Banguecoque', 'ca': 'Bangkok', 'he': 'בנגקוק', 'uk': 'у Бангкоку',
    'ar': 'بانكوك', 'zh': '曼谷', 'ko': '방콕', 'ja': 'バンコク',
  },
  {
    'es': 'Reikiavik', 'en': 'Reykjavik', 'fr': 'Reykjavik', 'it': 'Reykjavík', 'de': 'Reykjavík',
    'ru': 'Рейкьявике', 'pt': 'Reiquiavique', 'ca': 'Reykjavík', 'he': 'רייקיאוויק', 'uk': 'у Рейк’явіку',
    'ar': 'ريكيافيك', 'zh': '雷克雅未克', 'ko': '레이캬비크', 'ja': 'レイキャビク',
  },
  ];

  static String getRandomCity(String idioma) {
    final cityMap = _cities[Random().nextInt(_cities.length)];
    return cityMap[idioma] ?? cityMap['en']!;
  }
}