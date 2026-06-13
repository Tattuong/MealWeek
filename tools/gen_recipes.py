import json
import os
import random

categories = ["breakfast", "lunch", "dinner", "snack"]
cat_vi = {
    "breakfast": "Bữa sáng",
    "lunch": "Bữa trưa",
    "dinner": "Bữa tối",
    "snack": "Ăn vặt",
}
bases = {
    "breakfast": [
        {
            "name": "Phở bò",
            "nameEn": "Beef Pho",
            "ingredients": ["Bò 200g", "Bánh phở 300g", "Hành tây", "Giá", "Rau thơm", "Nước dùng"],
            "ingredientsEn": ["Beef 200g", "Rice noodles 300g", "Onion", "Bean sprouts", "Fresh herbs", "Broth"],
            "steps": ["Luộc nước dùng", "Trang trí rau"],
            "stepsEn": ["Simmer the broth", "Garnish with herbs"],
        },
        {
            "name": "Bánh mì trứng",
            "nameEn": "Egg Banh Mi",
            "ingredients": ["Bánh mì", "Trứng gà 2 quả", "Dầu ăn", "Hành lá"],
            "ingredientsEn": ["Baguette", "2 eggs", "Cooking oil", "Scallions"],
            "steps": ["Chiên trứng", "Cho vào bánh"],
            "stepsEn": ["Fry the eggs", "Assemble the sandwich"],
        },
        {
            "name": "Cháo yến mạch",
            "nameEn": "Oatmeal Porridge",
            "ingredients": ["Yến mạch 80g", "Sữa tươi", "Chuối", "Mật ong"],
            "ingredientsEn": ["Oats 80g", "Milk", "Banana", "Honey"],
            "steps": ["Nấu cháo", "Thêm topping"],
            "stepsEn": ["Cook the porridge", "Add toppings"],
        },
        {
            "name": "Bún bò Huế",
            "nameEn": "Hue Beef Noodle Soup",
            "ingredients": ["Bún tươi", "Thịt bò", "Chả cua", "Rau sống"],
            "ingredientsEn": ["Fresh noodles", "Beef", "Crab cake", "Fresh vegetables"],
            "steps": ["Nấu nước lèo", "Trang trí"],
            "stepsEn": ["Prepare the broth", "Garnish and serve"],
        },
        {
            "name": "Xôi xéo",
            "nameEn": "Savory Sticky Rice",
            "ingredients": ["Gạo nếp", "Đậu xanh", "Hành thì", "Hành phi"],
            "ingredientsEn": ["Glutinous rice", "Mung beans", "Shallots", "Fried shallots"],
            "steps": ["Nấu xôi", "Rang đậu"],
            "stepsEn": ["Steam the rice", "Roast the beans"],
        },
    ],
    "lunch": [
        {
            "name": "Cơm gà Hội An",
            "nameEn": "Hoi An Chicken Rice",
            "ingredients": ["Gà 400g", "Gạo 300g", "Rau thơm", "Nước mắm"],
            "ingredientsEn": ["Chicken 400g", "Rice 300g", "Fresh herbs", "Fish sauce"],
            "steps": ["Luộc gà", "Ăn kèm cơm"],
            "stepsEn": ["Poach the chicken", "Serve with rice"],
        },
        {
            "name": "Bún chả",
            "nameEn": "Bun Cha",
            "ingredients": ["Thịt heo xay", "Bún tươi", "Rau sống", "Nước mắm pha"],
            "ingredientsEn": ["Ground pork", "Fresh noodles", "Fresh vegetables", "Dipping sauce"],
            "steps": ["Nướng thịt", "Pha nước chấm"],
            "stepsEn": ["Grill the pork", "Mix the dipping sauce"],
        },
        {
            "name": "Cá kho tộ",
            "nameEn": "Caramelized Fish in Clay Pot",
            "ingredients": ["Cá lóc 500g", "Nước dừa", "Ớt", "Hành"],
            "ingredientsEn": ["Snakehead fish 500g", "Coconut water", "Chili", "Shallots"],
            "steps": ["Kho cá", "Ăn kèm cơm"],
            "stepsEn": ["Braise the fish", "Serve with rice"],
        },
        {
            "name": "Gỏi cuốn tôm",
            "nameEn": "Shrimp Spring Rolls",
            "ingredients": ["Bánh tráng", "Tôm", "Thịt", "Rau củ"],
            "ingredientsEn": ["Rice paper", "Shrimp", "Pork", "Vegetables"],
            "steps": ["Cuốn gỏi", "Chấm nước mắm"],
            "stepsEn": ["Roll the spring rolls", "Serve with dipping sauce"],
        },
        {
            "name": "Mì Quảng",
            "nameEn": "Mi Quang Noodles",
            "ingredients": ["Mì Quảng", "Tôm", "Thịt", "Rau sống"],
            "ingredientsEn": ["Quang noodles", "Shrimp", "Pork", "Fresh vegetables"],
            "steps": ["Nấu nước dùng", "Trộn mì"],
            "stepsEn": ["Prepare the broth", "Toss the noodles"],
        },
    ],
    "dinner": [
        {
            "name": "Lẩu thái",
            "nameEn": "Thai Hot Pot",
            "ingredients": ["Tôm", "Mực", "Rau tươi", "Nước lẩu"],
            "ingredientsEn": ["Shrimp", "Squid", "Fresh vegetables", "Hot pot broth"],
            "steps": ["Nấu nước lẩu", "Nhúng rau"],
            "stepsEn": ["Prepare the broth", "Cook ingredients in the pot"],
        },
        {
            "name": "Cơm rang dưa bò",
            "nameEn": "Beef Fried Rice with Pickles",
            "ingredients": ["Gạo", "Thịt bò", "Dưa leo", "Trứng"],
            "ingredientsEn": ["Rice", "Beef", "Pickles", "Egg"],
            "steps": ["Xào cơm", "Thêm trứng"],
            "stepsEn": ["Stir-fry the rice", "Add the egg"],
        },
        {
            "name": "Canh chua cá",
            "nameEn": "Sour Fish Soup",
            "ingredients": ["Cá", "Dứa", "Cà chua", "Rau ngò"],
            "ingredientsEn": ["Fish", "Pineapple", "Tomatoes", "Cilantro"],
            "steps": ["Nấu canh chua", "Ăn kèm cơm"],
            "stepsEn": ["Simmer the sour soup", "Serve with rice"],
        },
        {
            "name": "Bò lúc lắc",
            "nameEn": "Shaking Beef",
            "ingredients": ["Thịt bò 300g", "Salad", "Khoai tây chiên"],
            "ingredientsEn": ["Beef 300g", "Salad", "French fries"],
            "steps": ["Chiên bò", "Trang trí"],
            "stepsEn": ["Sear the beef", "Plate and serve"],
        },
        {
            "name": "Bún bò Nam Bộ",
            "nameEn": "Southern Beef Noodle Salad",
            "ingredients": ["Bún", "Thịt bò", "Rau thơm", "Đậu phộng"],
            "ingredientsEn": ["Noodles", "Beef", "Fresh herbs", "Peanuts"],
            "steps": ["Trộn bún", "Rang thịt"],
            "stepsEn": ["Toss the noodles", "Sauté the beef"],
        },
    ],
    "snack": [
        {
            "name": "Chè đậu xanh",
            "nameEn": "Mung Bean Sweet Soup",
            "ingredients": ["Đậu xanh", "Đường", "Nước cốt dừa"],
            "ingredientsEn": ["Mung beans", "Sugar", "Coconut cream"],
            "steps": ["Nấu chè", "Làm mát"],
            "stepsEn": ["Cook the sweet soup", "Chill before serving"],
        },
        {
            "name": "Bánh flan",
            "nameEn": "Caramel Flan",
            "ingredients": ["Trứng", "Sữa", "Đường caramel"],
            "ingredientsEn": ["Eggs", "Milk", "Caramel sugar"],
            "steps": ["Hấp flan", "Làm lạnh"],
            "stepsEn": ["Steam the flan", "Refrigerate"],
        },
        {
            "name": "Smoothie xoài",
            "nameEn": "Mango Smoothie",
            "ingredients": ["Xoài", "Sữa tươi", "Đá"],
            "ingredientsEn": ["Mango", "Milk", "Ice"],
            "steps": ["Xay sinh tố", "Dùng ngay"],
            "stepsEn": ["Blend the smoothie", "Serve immediately"],
        },
        {
            "name": "Bánh tráng trộn",
            "nameEn": "Rice Paper Salad",
            "ingredients": ["Bánh tráng", "Trứng cút", "Rau răm"],
            "ingredientsEn": ["Rice paper", "Quail eggs", "Vietnamese coriander"],
            "steps": ["Trộn đều", "Ăn ngay"],
            "stepsEn": ["Mix well", "Serve immediately"],
        },
        {
            "name": "Kem chuối",
            "nameEn": "Banana Ice Cream",
            "ingredients": ["Chuối", "Sữa tươi", "Đường"],
            "ingredientsEn": ["Banana", "Milk", "Sugar"],
            "steps": ["Xay kem", "Đông lạnh"],
            "stepsEn": ["Blend the mixture", "Freeze until set"],
        },
    ],
}
emojis = {"breakfast": "🍳", "lunch": "🍱", "dinner": "🍲", "snack": "🧁"}

recipes = []
idx = 1
for cat in categories:
    for i in range(50):
        base = bases[cat][i % len(bases[cat])]
        if i < len(bases[cat]):
            name = base["name"]
            name_en = base["nameEn"]
        else:
            name = f"{base['name']} biến tấu {i + 1}"
            name_en = f"{base['nameEn']} variation {i + 1}"
        recipes.append(
            {
                "id": f"r{idx:03d}",
                "name": name,
                "nameEn": name_en,
                "category": cat,
                "categoryVi": cat_vi[cat],
                "emoji": emojis[cat],
                "prepMinutes": random.randint(10, 60),
                "cookMinutes": random.randint(5, 45),
                "servings": random.choice([1, 2, 3, 4]),
                "calories": random.randint(180, 650),
                "ingredients": base["ingredients"],
                "ingredientsEn": base["ingredientsEn"],
                "steps": base["steps"],
                "stepsEn": base["stepsEn"],
                "tags": [cat, "vietnamese", "offline"],
            }
        )
        idx += 1

os.makedirs("assets/data", exist_ok=True)
with open("assets/data/recipes.json", "w", encoding="utf-8") as f:
    json.dump(recipes, f, ensure_ascii=False, indent=2)
print(f"Generated {len(recipes)} recipes")
