// Shared domain enums with display labels.

enum Category {
  tops,
  bottoms,
  outerwear,
  dresses,
  shoes,
  bags,
  accessories;

  String get label => switch (this) {
        Category.tops => 'Tops',
        Category.bottoms => 'Bottoms',
        Category.outerwear => 'Outerwear',
        Category.dresses => 'Dresses',
        Category.shoes => 'Shoes',
        Category.bags => 'Bags',
        Category.accessories => 'Accessories',
      };
}

enum Pattern {
  solid,
  stripe,
  check,
  floral,
  print,
  knit,
  other;

  String get label => switch (this) {
        Pattern.solid => 'Solid',
        Pattern.stripe => 'Stripe',
        Pattern.check => 'Check',
        Pattern.floral => 'Floral',
        Pattern.print => 'Print',
        Pattern.knit => 'Knit',
        Pattern.other => 'Other',
      };
}

enum Formality {
  casual,
  smartCasual,
  business,
  formal,
  athleisure;

  String get label => switch (this) {
        Formality.casual => 'Casual',
        Formality.smartCasual => 'Smart Casual',
        Formality.business => 'Business',
        Formality.formal => 'Formal',
        Formality.athleisure => 'Athleisure',
      };
}

enum Season {
  spring,
  summer,
  fall,
  winter;

  String get label => switch (this) {
        Season.spring => 'Spring',
        Season.summer => 'Summer',
        Season.fall => 'Fall',
        Season.winter => 'Winter',
      };
}
