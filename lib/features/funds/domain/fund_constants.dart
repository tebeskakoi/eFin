class FundConstants {
  static const totalPercent = 10000;
  static const minPercent = 0;
  static const maxPercent = 10000;
  static const maxNameLength = 50;
  static const initialFundSeeds = <({String name, int percent})>[
    (name: 'Жильё', percent: 2500),
    (name: 'Продукты', percent: 2000),
    (name: 'Транспорт', percent: 1000),
    (name: 'Развлечения', percent: 1500),
    (name: 'Здоровье', percent: 500),
    (name: 'Одежда', percent: 500),
    (name: 'Накопления', percent: 2000),
  ];
}
