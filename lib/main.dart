import 'models/quote.dart';
import 'package:quotes_app/services/quote_service.dart';
import 'package:flutter/material.dart';
import 'screens/favorites_screen.dart';

void main() {
  runApp(QoutesApp());
}

class QoutesApp extends StatelessWidget {
  const QoutesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qoutes App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Holds the future that fetches a quote - starts immediately on load
  late Future<Quote> _quoteFuture;

  // Hold favorite quotes
  final List<Quote> _favorites = [];

  // Tracks whether the current quote is favorite
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _quoteFuture = QuoteService.fetchRandomQuote(); // Fetch quotes on load
  }

  // Called when user taps the "Next Quote" button - triggers a fresh fetch
  void _fetchNewQuote() {
    setState(() {
      _quoteFuture = QuoteService.fetchRandomQuote();
      _isFavorite = false;
    });
  }

  // Adds or removes quote from favorites
  void _toggleFavorite(Quote quote) {
    setState(() {
      if (_isFavorite) {
        _favorites.removeWhere((q) => q.id == quote.id);
        _isFavorite = false;
      } else {
        _favorites.add(quote);
        _isFavorite = true;
      }
    });
  }

  // Remove a quote from favorites (called from FavoritesScreen)
  void _removeFromFavorites(Quote quote) {
    setState(() {
      _favorites.removeWhere((q) => q.id == quote.id);
    });
  }

  void _openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => FavoritesScreen(
          favorites: _favorites,
          onRemove: _removeFromFavorites,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.tertiary,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daily Quotes',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    IconButton(
                      onPressed: () {},
                      icon: Icon(Icons.favorite, color: Colors.white),
                    ),
                  ],
                ),
              ),

              // Badge shows count of saved favorites
              Stack(
                children: [
                  IconButton(
                    onPressed: _openFavorites,
                    icon: Icon(Icons.favorite, color: Colors.white),
                  ),

                  if (_favorites.isNotEmpty)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${_favorites.length}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // Quote Card Area - Reacts to loading / loaded / error
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: FutureBuilder<Quote>(
                    future: _quoteFuture,
                    builder: (context, snapshot) {
                      // State 1: Still waiting for API response
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }

                      // State 2: Something went wrong
                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.wifi_off,
                                color: Colors.white70,
                                size: 48,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                "Couldn't load Quote\nCheck your internet connection!",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _fetchNewQuote,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }

                      // State 3: The data arrived successfully
                      final quote = snapshot.data;
                      return Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '\u201C',
                                style: TextStyle(
                                  fontSize: 80,
                                  height: 0.8,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withOpacity(0.3),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // The actual quote text from the API
                              Text(
                                quote!.content,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 24),

                              Divider(color: Colors.grey.shade300),
                              const SizedBox(height: 16),

                              // The author from the API
                              Text(
                                '- ${quote.author}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Favorites button
                              IconButton(
                                onPressed: () => _toggleFavorite(quote),
                                icon: Icon(
                                  _isFavorite 
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                                  color: Colors.redAccent,
                                  size: 32,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Next Qoute Button
              Padding(
                padding: const EdgeInsets.all(32),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _fetchNewQuote,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text(
                      'Next Quote',
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.white,
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
