// Importa los paquetes necesarios.
import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';

import 'package:splash_master/splash_master.dart';
import 'package:provider/provider.dart'; // Importa el paquete provider.

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SplashMaster.initialize();
   runApp(
      MaterialApp(
         home: SplashMaster.lottie(source: AssetSource('assets/animations/Gradient_Diamond.json'), // <--- CAMBIA 'tu_animacion.json'

        // 2. El parámetro 'nextScreen' que es súper importante.
        //    Le dice a la app a qué pantalla ir después del splash.
        nextScreen: const MyApp(), ),  // use for lottie
        
     
      ),
    );
}

// Widget raíz de la aplicación.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ChangeNotifierProvider hace que el estado de la app (MyAppState)
    // esté disponible para todos los widgets descendientes.
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'Namer App',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        ),
        home: MyHomePage(),
      ),
    );
  }
}

// MyAppState define la lógica y los datos de la app.
// ChangeNotifier permite que esta clase notifique a los widgets cuando sus datos cambian.
class MyAppState extends ChangeNotifier {
  var current = WordPair.random(); // La palabra actual generada.
  var favorites = <WordPair>[]; // La lista de palabras favoritas.

  // Método para generar una nueva palabra.
  void getNext() {
    current = WordPair.random();
    notifyListeners(); // Notifica a los widgets que están "escuchando" para que se reconstruyan.
  }

  // Método para añadir o quitar una palabra de favoritos.
  void toggleFavorite() {
    if (favorites.contains(current)) {
      favorites.remove(current);
    } else {
      favorites.add(current);
    }
    notifyListeners();
  }
}

// Widget principal que contiene la estructura de la interfaz.
class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var selectedIndex = 0; // Controla qué página se está mostrando (0 para Home, 1 para Favoritos).

  @override
  Widget build(BuildContext context) {
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = GeneratorPage();
        break;
      case 1:
        page = FavoritesPage();
        break;
      default:
        throw UnimplementedError('no widget for $selectedIndex');
    }

    // LayoutBuilder reconstruye la UI dependiendo del espacio disponible.
    // Aquí se usa para mostrar NavigationRail en pantallas anchas.
    return LayoutBuilder(builder: (context, constraints) {
      return Scaffold(
        body: Row(
          children: [
            // SafeArea asegura que la UI no se superponga con muescas del sistema (como la barra de estado).
            SafeArea(
              child: NavigationRail(
                extended: constraints.maxWidth >= 600, // Muestra texto si la pantalla es ancha.
                destinations: [
                  NavigationRailDestination(
                    icon: Icon(Icons.home),
                    label: Text('Home'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.favorite),
                    label: Text('Favorites'),
                  ),
                ],
                selectedIndex: selectedIndex,
                onDestinationSelected: (value) {
                  setState(() {
                    selectedIndex = value;
                  });
                },
              ),
            ),
            // Expanded ocupa el resto del espacio disponible.
            Expanded(
              child: Container(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: page,
              ),
            ),
          ],
        ),
      );
    });
  }
}

// Página que genera y muestra las palabras.
class GeneratorPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // 'watch' hace que este widget se reconstruya cada vez que MyAppState cambia.
    var appState = context.watch<MyAppState>();
    var pair = appState.current;

    // Determina el ícono a mostrar (corazón lleno o vacío).
    IconData icon;
    if (appState.favorites.contains(pair)) {
      icon = Icons.favorite;
    } else {
      icon = Icons.favorite_border;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BigCard(pair: pair), // Widget reutilizable para mostrar la palabra.
          SizedBox(height: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  appState.toggleFavorite();
                },
                icon: Icon(icon),
                label: Text('Like'),
              ),
              SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  appState.getNext();
                },
                child: Text('Next'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget personalizado para mostrar la palabra en una tarjeta con estilo.
class BigCard extends StatelessWidget {
  const BigCard({
    Key? key,
    required this.pair,
  }) : super(key: key);

  final WordPair pair;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Accede al estilo de texto del tema, pero cambia su color.
    final style = theme.textTheme.displayMedium!.copyWith(
      color: theme.colorScheme.onPrimary,
    );

    return Card(
      color: theme.colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          pair.asLowerCase,
          style: style,
          semanticsLabel: "${pair.first} ${pair.second}",
        ),
      ),
    );
  }
}

// Página que muestra la lista de palabras favoritas.
class FavoritesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var appState = context.watch<MyAppState>();

    if (appState.favorites.isEmpty) {
      return Center(
        child: Text('No favorites yet.'),
      );
    }

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text('You have '
              '${appState.favorites.length} favorites:'),
        ),
        for (var pair in appState.favorites)
          ListTile(
            leading: Icon(Icons.favorite),
            title: Text(pair.asLowerCase),
          ),
      ],
    );
  }
}