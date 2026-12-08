class Food {
  const Food(this.id, this.name, this.serving, this.kcal, this.protein,
      this.carbs, this.fat);

  final String id, name, serving;
  final double kcal, protein, carbs, fat;
}

// Approximate values per serving.
const foods = <Food>[
  Food('injera', 'Injera', '1 piece', 90, 3, 18, 0.5),
  Food('shiro', 'Shiro wot', '1 cup', 220, 10, 25, 9),
  Food('doro', 'Doro wot', '1 serving', 330, 28, 8, 20),
  Food('kitfo', 'Kitfo', '100 g', 250, 20, 1, 18),
  Food('tibs', 'Beef tibs', '1 serving', 350, 30, 6, 22),
  Food('firfir', 'Firfir', '1 cup', 280, 7, 40, 10),
  Food('ful', 'Ful medames', '1 cup', 230, 12, 30, 7),
  Food('lentils', 'Lentils (misir)', '1 cup', 230, 18, 40, 0.8),
  Food('egg', 'Boiled egg', '1 egg', 78, 6, 0.6, 5),
  Food('chicken', 'Chicken breast', '100 g', 165, 31, 0, 3.6),
  Food('rice', 'White rice', '1 cup', 205, 4, 45, 0.4),
  Food('pasta', 'Pasta', '1 cup', 220, 8, 43, 1.3),
  Food('bread', 'Bread', '1 slice', 80, 3, 15, 1),
  Food('oats', 'Oats', '1 cup cooked', 160, 6, 28, 3),
  Food('banana', 'Banana', '1 medium', 105, 1.3, 27, 0.4),
  Food('apple', 'Apple', '1 medium', 95, 0.5, 25, 0.3),
  Food('avocado', 'Avocado', '1/2 fruit', 160, 2, 9, 15),
  Food('milk', 'Milk', '1 cup', 120, 8, 12, 5),
  Food('whey', 'Whey protein shake', '1 scoop', 120, 24, 3, 1.5),
  Food('pb', 'Peanut butter', '1 tbsp', 95, 4, 3, 8),
];