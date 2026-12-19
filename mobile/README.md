# Sneaks 2.0

Prototype Flutter Android hors ligne. Interface initiale inspirée du tutoriel de AmirBayat0 / Programming with Flexz. Le dossier sneak voisin conserve la version initiale.

Lancer avec flutter pub get puis flutter run. Vérifier avec flutter test. Version utilisée Flutter 3.13.2 et JDK 17.

Le catalogue de huit paires utilise des prix et pointures de démonstration. Les commandes sont simulées. SQLite conserve les préférences, le panier et l’historique sur le téléphone.

Pour vous apparaît après une consultation ou un favori. La similarité cosinus combine modèle, catégorie, famille de couleurs et prix. Le classement pondère le produit ouvert (4), les favoris (2) et les cinq dernières consultations (1/rang). Les favoris et les produits du panier sont exclus des suggestions.

Pour recalculer la matrice depuis ce dossier, exécuter python recommend.py avec scikit-learn installé. Python est inutile sur le téléphone.
