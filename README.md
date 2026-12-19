# Sneaks · Recommandation de chaussures hors ligne

Une boutique Flutter où un seul favori suffit à personnaliser le catalogue. Dans cette démonstration, choisir la Air Max fait remonter deux Zoom de la même catégorie. Ouvrir la Zoom corail permet ensuite de découvrir les modèles similaires.

| Catalogue initial | Après un favori | Fiche Zoom |
| --- | --- | --- |
| ![Catalogue](screenshots/shop.png) | ![Pour vous](screenshots/rank.png) | ![Modèles similaires](screenshots/detail.png) |

Captures de l’APK exécuté sur un émulateur Android Pixel 9 Pro.

## Comment le classement fonctionne

1. [Python et scikit-learn](mobile/recommend.py) représentent chaque paire par son modèle, sa catégorie, sa famille de couleurs et son prix. La similarité cosinus est calculée pour chaque couple de produits.
2. [Dart](mobile/lib/main.dart) additionne les similarités pondérées avec la paire ouverte (×4), chaque favori (×2) et les cinq dernières visites (×1 à ×1/5). Le téléphone écarte le produit ouvert, les favoris et les articles du panier.
3. L’accueil affiche jusqu’à quatre suggestions. SQLite conserve les préférences sur l’appareil.

Pour la Air Max, les scores de similarité avec les Zoom corail et blanche valent 0,74294 et 0,53542. Ces valeurs décrivent la proximité des produits. La qualité des recommandations auprès des clients reste à mesurer.

## Essayer la version 2

Depuis le dossier [mobile](mobile), avec Flutter 3.13.2 et JDK 17, exécuter les commandes suivantes.

~~~sh
flutter pub get
flutter test
flutter run
~~~

Le catalogue de huit paires est fourni avec la matrice précalculée. Pour changer les produits, adapter les données et les images puis lancer python recommend.py avec scikit-learn 1.5.2. Les prix, stocks et commandes sont simulés.

Sur l’émulateur à pages mémoire de 16 Ko, Android lance cet APK en mode de compatibilité. Mettre à jour la chaîne de compilation et les bibliothèques natives avant une diffusion sur le Play Store.

La [version d’origine](sneak) conserve les crédits du tutoriel de AmirBayat0 / Programming with Flexz.
