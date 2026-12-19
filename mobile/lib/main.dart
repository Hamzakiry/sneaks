import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'catalog.dart';

Database? db;
Map data = {'likes': [], 'seen': [], 'bag': {}, 'orders': [], 'dark': false};
List get likes => data['likes'];
List get seen => data['seen'];
Map get bag => data['bag'];
List get orders => data['orders'];
int price(int i) => items[i][2] as int;
int id(String k) => int.parse(k.split(':').first);
int total(Map m) =>
    m.keys.fold<int>(0, (a, k) => a + price(id(k)) * (m[k] as int));
List<int> sizes(int i) => [
      for (int n = 38; n <= 46; n++)
        if ((i + n) % 6 != 0) n
    ];
List<int> rank([int? current]) {
  double score(int i) =>
      (current == null ? 0.0 : 4 * sim[i][current]) +
      likes.fold<double>(0, (a, j) => a + 2 * sim[i][j]) +
      seen
          .asMap()
          .entries
          .fold<double>(0, (a, e) => a + sim[i][e.value] / (e.key + 1));
  final ids = List.generate(items.length, (i) => i)
    ..removeWhere((i) =>
        i == current || likes.contains(i) || bag.keys.any((k) => id(k) == i));
  return ids..sort((i, j) => score(j).compareTo(score(i)));
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  db = await openDatabase('sneaks.db',
      version: 1,
      onCreate: (d, v) =>
          d.execute('CREATE TABLE state(id INTEGER PRIMARY KEY, body TEXT)'));
  final rows = await db!.query('state');
  if (rows.isNotEmpty) data = jsonDecode(rows.first['body'] as String);
  runApp(const Shop());
}

class Shop extends StatefulWidget {
  const Shop({super.key});
  @override
  State<Shop> createState() => _Shop();
}

class _Shop extends State<Shop> {
  int tab = 0;
  String query = '', category = 'Tout', color = 'Toutes';
  int? size;
  double limit = 190;
  final search = TextEditingController();
  final key = GlobalKey<ScaffoldMessengerState>();
  void save() {
    setState(() {});
    db
        ?.insert('state', {'id': 1, 'body': jsonEncode(data)},
            conflictAlgorithm: ConflictAlgorithm.replace)
        .catchError((e) {
      notice('Sauvegarde impossible');
      return 0;
    });
  }

  void notice(String s) {
    key.currentState
      ?..clearSnackBars()
      ..showSnackBar(
          SnackBar(content: Text(s), duration: const Duration(seconds: 2)));
  }

  Widget title(String s) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Text(s,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)));
  Widget photo(int i) => Container(
      decoration: BoxDecoration(
          color: Color([
            0xffffd9d5,
            0xffffded1,
            0xffdce4ef,
            0xffe4e2f4,
            0xffcbdafa,
            0xffdee4e6,
            0xffffdfba,
            0xffcdecd9
          ][i]),
          borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.all(9),
      child: Image.asset('assets/images/nike${i + 1}.png',
          fit: BoxFit.contain, width: double.infinity, cacheWidth: 720));
  Widget heart(int i, [StateSetter? refresh]) => IconButton(
      tooltip: 'Favoris',
      icon: Icon(likes.contains(i) ? Icons.favorite : Icons.favorite_border,
          color: likes.contains(i) ? Colors.red : Colors.black87),
      onPressed: () {
        if (!likes.remove(i)) likes.add(i);
        save();
        refresh?.call(() {});
      });
  Widget card(BuildContext c, int i) => InkWell(
      onTap: () => detail(c, i),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            child: Stack(fit: StackFit.expand, children: [
          photo(i),
          Positioned(right: 1, top: 1, child: heart(i))
        ])),
        const SizedBox(height: 6),
        Text('Nike ${items[i][0]}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text('${items[i][1]} · ${price(i)} €',
            maxLines: 1, overflow: TextOverflow.ellipsis)
      ]));
  Widget strip(BuildContext c, List<int> ids) => SizedBox(
      height: 195,
      child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: ids.length,
          separatorBuilder: (_, i) => const SizedBox(width: 12),
          itemBuilder: (_, j) => SizedBox(width: 162, child: card(c, ids[j]))));
  void detail(BuildContext c, int i) {
    seen.remove(i);
    seen.insert(0, i);
    if (seen.length > 5) seen.removeLast();
    save();
    int? selected;
    final others = rank(i).take(4).toList();
    showModalBottomSheet(
        context: c,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, refresh) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                          height: 210,
                          child: Stack(fit: StackFit.expand, children: [
                            photo(i),
                            Positioned(right: 5, child: heart(i, refresh)),
                            Positioned(
                                left: 5,
                                child: CloseButton(color: Colors.black))
                          ])),
                      title('Nike ${items[i][0]}   ·   ${price(i)} €'),
                      Text(
                          '${items[i][3]}   /   ${items[i][1]}   /   Pointure EU'),
                      Wrap(spacing: 7, children: [
                        for (final n in sizes(i))
                          ChoiceChip(
                              label: Text('$n'),
                              selected: selected == n,
                              onSelected: (_) => refresh(() => selected = n))
                      ]),
                      FilledButton.icon(
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: Text(selected == null
                              ? 'Choisir une pointure'
                              : 'Ajouter au panier'),
                          onPressed: selected == null
                              ? null
                              : () {
                                  final k = '$i:$selected';
                                  bag[k] = (bag[k] ?? 0) + 1;
                                  save();
                                  Navigator.pop(ctx);
                                  notice('Ajouté au panier · EU $selected');
                                }),
                      if (others.isNotEmpty) ...[
                        title('Modèles similaires'),
                        strip(c, others)
                      ]
                    ]))));
  }

  Widget catalog(BuildContext c) {
    final filtered = query.isNotEmpty ||
        category != 'Tout' ||
        size != null ||
        color != 'Toutes' ||
        limit < 190;
    final ids = List.generate(items.length, (i) => i)
        .where((i) => tab == 1
            ? likes.contains(i)
            : ('nike ${items[i].join(' ')}'.toLowerCase().contains(query) &&
                (category == 'Tout' || items[i][3] == category) &&
                (color == 'Toutes' || items[i][1] == color) &&
                price(i) <= limit &&
                (size == null || sizes(i).contains(size))))
        .toList();
    final rec = rank().take(4).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (tab == 0) ...[
        TextField(
            controller: search,
            onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
            decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Nike, Jordan, couleur…',
                filled: true,
                border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(18)))),
        Wrap(spacing: 6, children: [
          for (final v in ['Tout', 'Running', 'Basket', 'Lifestyle'])
            ChoiceChip(
                showCheckmark: false,
                label: Text(v),
                selected: v == category,
                onSelected: (_) => setState(() => category = v))
        ]),
        ExpansionTile(
            tilePadding: EdgeInsets.zero,
            leading: const Icon(Icons.tune),
            title:
                Text('EU ${size ?? "toutes"} · $color · ≤ ${limit.round()} €'),
            children: [
              Wrap(spacing: 5, children: [
                for (int n = 38; n <= 46; n++)
                  ChoiceChip(
                      label: Text('$n'),
                      selected: size == n,
                      onSelected: (on) => setState(() => size = on ? n : null))
              ]),
              Wrap(spacing: 5, children: [
                for (final v in items.map((r) => r[1].toString()).toSet())
                  ChoiceChip(
                      label: Text(v),
                      selected: color == v,
                      onSelected: (on) =>
                          setState(() => color = on ? v : 'Toutes'))
              ]),
              Slider(
                  value: limit,
                  min: 110,
                  max: 190,
                  divisions: 16,
                  onChanged: (v) => setState(() => limit = v))
            ]),
        if (filtered)
          TextButton(
              onPressed: () => setState(() {
                    search.clear();
                    query = '';
                    category = 'Tout';
                    size = null;
                    color = 'Toutes';
                    limit = 190;
                  }),
              child: const Text('Effacer les filtres')),
        if (!filtered &&
            rec.isNotEmpty &&
            (likes.isNotEmpty || seen.isNotEmpty)) ...[
          title('Pour vous'),
          const Text('Selon vos favoris et vos dernières visites'),
          const SizedBox(height: 10),
          strip(c, rec)
        ]
      ],
      title(tab == 1 ? 'Mes favoris' : 'Collection Nike · ${ids.length}'),
      if (ids.isEmpty)
        Text(tab == 1
            ? 'Touchez le cœur sur une paire pour la retrouver ici.'
            : 'Aucune paire pour ces critères.'),
      GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ids.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              mainAxisExtent: 215,
              mainAxisSpacing: 14,
              crossAxisSpacing: 12),
          itemBuilder: (_, j) => card(c, ids[j]))
    ]);
  }

  String line(String k) =>
      '${items[id(k)][0]} · ${items[id(k)][1]} · EU ${k.split(":").last}';
  Widget cart(BuildContext c) =>
      ListView(padding: const EdgeInsets.all(16), children: [
        title(bag.isEmpty ? 'Votre panier est vide' : 'Mon panier'),
        for (final k in bag.keys)
          Card(
              child: Column(children: [
            ListTile(
                leading: SizedBox(width: 65, child: photo(id(k))),
                title: Text(line(k)),
                subtitle: Text('${price(id(k)) * bag[k]} €')),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              IconButton(
                  onPressed: bag[k] > 1
                      ? () {
                          bag[k]--;
                          save();
                        }
                      : null,
                  icon: const Icon(Icons.remove)),
              Text('${bag[k]}'),
              IconButton(
                  onPressed: () {
                    bag[k]++;
                    save();
                  },
                  icon: const Icon(Icons.add)),
              IconButton(
                  onPressed: () {
                    bag.remove(k);
                    save();
                  },
                  icon: const Icon(Icons.delete_outline))
            ])
          ])),
        if (bag.isNotEmpty) ...[
          title('Total   ${total(bag)} €'),
          FilledButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                    context: c,
                    builder: (x) => AlertDialog(
                            title: Text(
                                'Simuler une commande de ${total(bag)} € ?'),
                            content:
                                const Text('Aucun paiement ni envoi réel.'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(x),
                                  child: const Text('Annuler')),
                              FilledButton(
                                  onPressed: () => Navigator.pop(x, true),
                                  child: const Text('Confirmer'))
                            ]));
                if (ok == true && mounted) {
                  orders.insert(0, {
                    'date': DateTime.now().toString().substring(0, 16),
                    'lines': Map.of(bag)
                  });
                  bag.clear();
                  tab = 3;
                  save();
                }
              },
              child: const Text('Simuler la commande'))
        ]
      ]);
  @override
  Widget build(BuildContext context) => MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: key,
      theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Quicksand',
          colorSchemeSeed: const Color(0xff5242ce),
          brightness: data['dark'] ? Brightness.dark : Brightness.light),
      home: Builder(
          builder: (c) => Scaffold(
              appBar: AppBar(
                  title: const Text('Sneaks.',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 30)),
                  actions: [
                    IconButton(
                        tooltip: 'Changer de thème',
                        onPressed: () {
                          data['dark'] = !data['dark'];
                          save();
                        },
                        icon: Icon(
                            data['dark'] ? Icons.light_mode : Icons.dark_mode))
                  ]),
              body: SafeArea(
                  child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 230),
                      child: KeyedSubtree(
                          key: ValueKey(tab),
                          child: tab < 2
                              ? catalog(c)
                              : tab == 2
                                  ? cart(c)
                                  : ListView(
                                      padding: const EdgeInsets.all(16),
                                      children: [
                                          title('Commandes simulées'),
                                          if (orders.isEmpty)
                                            const Text(
                                                'Aucune commande pour le moment.'),
                                          for (final o in orders)
                                            ExpansionTile(
                                                title: Text(
                                                    "${o['date']} · ${total(o['lines'])} €"),
                                                children: [
                                                  for (final k
                                                      in o['lines'].keys)
                                                    ListTile(
                                                        title: Text(line(k)),
                                                        subtitle: Text(
                                                            "Quantité : ${o['lines'][k]}"))
                                                ]),
                                          title('Mes préférences'),
                                          const Text(
                                              'Recommandations calculées sur cet appareil selon les modèles, usages, couleurs et prix. Disponibilités et prix de démonstration.'),
                                          TextButton(
                                              onPressed: () {
                                                seen.clear();
                                                save();
                                                notice(
                                                    'Consultations effacées');
                                              },
                                              child: const Text(
                                                  'Effacer mes consultations'))
                                        ])))),
              bottomNavigationBar: NavigationBar(
                  selectedIndex: tab,
                  onDestinationSelected: (v) => setState(() => tab = v),
                  destinations: [
                    const NavigationDestination(
                        icon: Icon(Icons.storefront_outlined),
                        label: 'Boutique'),
                    const NavigationDestination(
                        icon: Icon(Icons.favorite_outline), label: 'Favoris'),
                    NavigationDestination(
                        icon: Badge(
                            isLabelVisible: bag.isNotEmpty,
                            label: Text(
                                '${bag.values.fold<int>(0, (a, b) => a + (b as int))}'),
                            child: const Icon(Icons.shopping_bag_outlined)),
                        label: 'Panier'),
                    const NavigationDestination(
                        icon: Icon(Icons.receipt_long_outlined),
                        label: 'Historique')
                  ]))));
}
