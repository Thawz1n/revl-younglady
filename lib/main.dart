import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://xzjcpxguxklltlrbsmrc.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inh6amNweGd1eGtsbHRscmJzbXJjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTgyMTUwODYsImV4cCI6MjExMzc5MTA4Nn0.eQn2ibUQYsBw7FdXfU5d6Rr7hWR2LVS-sEBy0ePSUxA',
  );
  runApp(const RevlYoungladyApp());
}

class RevlYoungladyApp extends StatelessWidget {
  const RevlYoungladyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'REVL Younglady',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.black, brightness: Brightness.light),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Helvetica',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.data?.session != null) {
          return const ProductListScreen();
        }
        return const LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> login() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> signUp() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await Supabase.instance.client.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      setState(() => error = 'Account created. Please login.');
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const Text('REVL',
                      style: TextStyle(
                          fontSize: 52,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 14)),
                  const SizedBox(height: 4),
                  const Text('YOUNGLADY',
                      style: TextStyle(
                          fontSize: 13,
                          letterSpacing: 7,
                          color: Colors.black54)),
                  const SizedBox(height: 56),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'EMAIL',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'PASSWORD',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (error != null)
                    Text(error!,
                        style:
                            const TextStyle(color: Colors.red, fontSize: 13)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: loading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(),
                      ),
                      child: loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('LOGIN'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                      onPressed: loading ? null : signUp,
                      child: const Text('CREATE ACCOUNT')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<dynamic> products = [];
  bool loading = true;
  final cart = <String, int>{};
  final favorites = <String>{};
  String selectedCategory = 'ALL';
  String searchQuery = '';
  String sortBy = 'Newest';

  final categories = [
    'ALL',
    'DRESSES',
    'TOPS',
    'BOTTOMS',
    'ACCESSORIES',
    'SHOES'
  ];

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      final data = await Supabase.instance.client
          .from('products')
          .select()
          .order('created_at', ascending: false);
      setState(() {
        products = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  void addToCart(String id) {
    setState(() => cart[id] = (cart[id] ?? 0) + 1);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Added to bag'), duration: Duration(seconds: 1)));
  }

  void toggleFavorite(String id) {
    setState(() {
      if (favorites.contains(id)) {
        favorites.remove(id);
      } else {
        favorites.add(id);
      }
    });
  }

  List<dynamic> get filteredProducts {
    var list = List<dynamic>.from(products);
    if (searchQuery.isNotEmpty) {
      list = list
          .where((p) => (p['name'] ?? '')
              .toString()
              .toLowerCase()
              .contains(searchQuery.toLowerCase()))
          .toList();
    }
    if (sortBy == 'Price: Low to High') {
      list.sort((a, b) => (a['price'] ?? 0).compareTo(b['price'] ?? 0));
    } else if (sortBy == 'Price: High to Low') {
      list.sort((a, b) => (b['price'] ?? 0).compareTo(a['price'] ?? 0));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = Supabase.instance.client.auth.currentUser?.email ==
        'thawzinkoreality@gmail.com';
    final cartCount = cart.values.fold(0, (a, b) => a + b);
    final displayProducts = filteredProducts;

    return Scaffold(
      body: Column(
        children: [
          // Top Navigation
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE)))),
            child: Row(
              children: [
                const Text('REVL',
                    style: TextStyle(
                        fontWeight: FontWeight.w400,
                        letterSpacing: 8,
                        fontSize: 20)),
                const SizedBox(width: 40),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categories.map((cat) {
                        final isSelected = cat == selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.only(right: 28),
                          child: GestureDetector(
                            onTap: () => setState(() => selectedCategory = cat),
                            child: Text(
                              cat,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color:
                                    isSelected ? Colors.black : Colors.black45,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search',
                      hintStyle: const TextStyle(fontSize: 13),
                      prefixIcon: const Icon(Icons.search, size: 18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => searchQuery = v),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: sortBy,
                  underline: const SizedBox(),
                  items: ['Newest', 'Price: Low to High', 'Price: High to Low']
                      .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s, style: const TextStyle(fontSize: 13))))
                      .toList(),
                  onChanged: (v) => setState(() => sortBy = v!),
                ),
                IconButton(
                  icon: Badge(
                    label: Text('$cartCount'),
                    isLabelVisible: cartCount > 0,
                    child: const Icon(Icons.shopping_bag_outlined, size: 22),
                  ),
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                CartScreen(cart: cart, products: products)));
                  },
                ),
                if (isAdmin)
                  IconButton(
                    icon: const Icon(Icons.add, size: 22),
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AdminScreen()));
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.person_outline, size: 22),
                  onPressed: () async {
                    await Supabase.instance.client.auth.signOut();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : displayProducts.isEmpty
                    ? const Center(
                        child: Text('No products found',
                            style: TextStyle(color: Colors.black45)))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount = constraints.maxWidth > 1400
                              ? 5
                              : constraints.maxWidth > 1100
                                  ? 4
                                  : constraints.maxWidth > 800
                                      ? 3
                                      : 2;
                          return GridView.builder(
                            padding: const EdgeInsets.all(28),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: 0.58,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 28,
                            ),
                            itemCount: displayProducts.length,
                            itemBuilder: (context, index) {
                              final p = displayProducts[index];
                              final id = p['id'].toString();
                              final isFav = favorites.contains(id);
                              return MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailScreen(
                                          product: p,
                                          onAddToCart: () => addToCart(id),
                                          onToggleFavorite: () =>
                                              toggleFavorite(id),
                                          isFavorite: isFav,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Container(
                                              color: const Color(0xFFF7F7F7),
                                              child: p['image'] != null &&
                                                      p['image']
                                                          .toString()
                                                          .isNotEmpty
                                                  ? Image.network(p['image'],
                                                      fit: BoxFit.cover)
                                                  : const Center(
                                                      child: Icon(Icons.image,
                                                          color:
                                                              Colors.black26)),
                                            ),
                                            Positioned(
                                              top: 10,
                                              right: 10,
                                              child: GestureDetector(
                                                onTap: () => toggleFavorite(id),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(7),
                                                  decoration:
                                                      const BoxDecoration(
                                                          color: Colors.white,
                                                          shape:
                                                              BoxShape.circle),
                                                  child: Icon(
                                                    isFav
                                                        ? Icons.favorite
                                                        : Icons.favorite_border,
                                                    size: 18,
                                                    color: isFav
                                                        ? Colors.red
                                                        : Colors.black54,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(p['name'] ?? '',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14.5)),
                                      const SizedBox(height: 4),
                                      Text('${p['price'] ?? 0} MMK',
                                          style: const TextStyle(
                                              color: Colors.black54,
                                              fontSize: 13)),
                                      const SizedBox(height: 10),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 36,
                                        child: OutlinedButton(
                                          onPressed: () => addToCart(id),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.black,
                                            side: const BorderSide(
                                                color: Colors.black),
                                            shape:
                                                const RoundedRectangleBorder(),
                                            padding: EdgeInsets.zero,
                                          ),
                                          child: const Text('ADD TO BAG',
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  letterSpacing: 0.6)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final VoidCallback onAddToCart;
  final VoidCallback onToggleFavorite;
  final bool isFavorite;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAddToCart,
    required this.onToggleFavorite,
    required this.isFavorite,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? selectedSize;
  String? selectedColor;
  int quantity = 1;
  final sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
  final colors = ['Black', 'White', 'Beige', 'Pink'];
  final reviewController = TextEditingController();
  int selectedRating = 5;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: const Text(''), elevation: 0),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 1, child: _buildImage(p)),
                        const SizedBox(width: 56),
                        Expanded(flex: 1, child: _buildDetails(p)),
                      ],
                    )
                  : Column(
                      children: [
                        _buildImage(p),
                        const SizedBox(height: 28),
                        _buildDetails(p),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImage(Map p) {
    return Container(
      height: 620,
      color: const Color(0xFFF7F7F7),
      child: p['image'] != null && p['image'].toString().isNotEmpty
          ? Image.network(p['image'], fit: BoxFit.contain)
          : const Center(
              child: Icon(Icons.image, size: 72, color: Colors.black26)),
    );
  }

  Widget _buildDetails(Map p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(p['name'] ?? '',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Text('${p['price'] ?? 0} MMK',
            style: const TextStyle(fontSize: 18, color: Colors.black54)),
        const SizedBox(height: 20),
        Text(
          p['description'] ??
              'Premium quality clothing designed for modern young ladies. Soft fabric, modern fit, and perfect for everyday wear.',
          style: const TextStyle(
              height: 1.65, color: Colors.black87, fontSize: 14.5),
        ),
        const SizedBox(height: 28),
        const Text('COLOR',
            style: TextStyle(
                fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: colors.map((color) {
            final isSelected = selectedColor == color;
            return GestureDetector(
              onTap: () => setState(() => selectedColor = color),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  border: Border.all(
                      color:
                          isSelected ? Colors.black : const Color(0xFFDDDDDD)),
                  color: isSelected ? Colors.black : Colors.white,
                ),
                child: Text(color,
                    style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontSize: 13)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        const Text('SELECT SIZE',
            style: TextStyle(
                fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: sizes.map((size) {
            final isSelected = selectedSize == size;
            return GestureDetector(
              onTap: () => setState(() => selectedSize = size),
              child: Container(
                width: 50,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                      color:
                          isSelected ? Colors.black : const Color(0xFFDDDDDD)),
                  color: isSelected ? Colors.black : Colors.white,
                ),
                child: Text(size,
                    style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontSize: 13)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Text('QUANTITY',
                style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w500)),
            const SizedBox(width: 16),
            IconButton(
              icon: const Icon(Icons.remove, size: 18),
              onPressed: quantity > 1 ? () => setState(() => quantity--) : null,
            ),
            Text('$quantity',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            IconButton(
              icon: const Icon(Icons.add, size: 18),
              onPressed: () => setState(() => quantity++),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: selectedSize == null ? null : widget.onAddToCart,
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: const RoundedRectangleBorder()),
            child:
                const Text('ADD TO BAG', style: TextStyle(letterSpacing: 1.2)),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: widget.onToggleFavorite,
            style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black,
                side: const BorderSide(color: Colors.black),
                shape: const RoundedRectangleBorder()),
            child: Text(widget.isFavorite
                ? 'REMOVE FROM FAVORITES'
                : 'ADD TO FAVORITES'),
          ),
        ),
        const SizedBox(height: 40),
        const Divider(color: Color(0xFFEEEEEE)),
        const SizedBox(height: 20),
        const Text('Product Details',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        const SizedBox(height: 12),
        const Text(
            '• Soft and comfortable fabric\n• Modern and flattering fit\n• Machine washable\n• Designed for everyday wear',
            style: TextStyle(height: 1.8, fontSize: 13.5)),
        const SizedBox(height: 24),
        const Text('Shipping & Returns',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        const SizedBox(height: 12),
        const Text(
            'Standard shipping available across Myanmar.\nEasy returns within 7 days of delivery.',
            style:
                TextStyle(height: 1.6, color: Colors.black54, fontSize: 13.5)),
        const SizedBox(height: 24),
        const Text('Customer Reviews',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        const SizedBox(height: 12),
        Row(
          children: List.generate(
              5,
              (i) => Icon(i < 4 ? Icons.star : Icons.star_border,
                  size: 18, color: Colors.amber)),
        ),
        const SizedBox(height: 8),
        const Text('4.2 out of 5  •  18 reviews',
            style: TextStyle(fontSize: 13, color: Colors.black54)),
        const SizedBox(height: 20),
        TextField(
          controller: reviewController,
          decoration: const InputDecoration(
            hintText: 'Write your review...',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.all(14),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Text('Your rating: ', style: TextStyle(fontSize: 13)),
            ...List.generate(
                5,
                (i) => GestureDetector(
                      onTap: () => setState(() => selectedRating = i + 1),
                      child: Icon(
                          i < selectedRating ? Icons.star : Icons.star_border,
                          size: 26,
                          color: Colors.amber),
                    )),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            if (reviewController.text.trim().isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Thank you! Review submitted.')));
              reviewController.clear();
            }
          },
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black, foregroundColor: Colors.white),
          child: const Text('SUBMIT REVIEW'),
        ),
      ],
    );
  }
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final imageController = TextEditingController();
  final descriptionController = TextEditingController();

  Future<void> addProduct() async {
    try {
      await Supabase.instance.client.from('products').insert({
        'name': nameController.text,
        'price': int.tryParse(priceController.text) ?? 0,
        'image': imageController.text,
        'description': descriptionController.text,
      });
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Product added')));
        nameController.clear();
        priceController.clear();
        imageController.clear();
        descriptionController.clear();
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ADD PRODUCT')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                        labelText: 'PRODUCT NAME',
                        border: OutlineInputBorder())),
                const SizedBox(height: 16),
                TextField(
                    controller: priceController,
                    decoration: const InputDecoration(
                        labelText: 'PRICE (MMK)', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number),
                const SizedBox(height: 16),
                TextField(
                    controller: imageController,
                    decoration: const InputDecoration(
                        labelText: 'IMAGE URL', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                      labelText: 'DESCRIPTION', border: OutlineInputBorder()),
                  maxLines: 4,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: addProduct,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: const RoundedRectangleBorder()),
                    child: const Text('ADD PRODUCT'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CartScreen extends StatefulWidget {
  final Map<String, int> cart;
  final List<dynamic> products;
  const CartScreen({super.key, required this.cart, required this.products});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final items = widget.products
        .where((p) => widget.cart.containsKey(p['id'].toString()))
        .toList();
    double total = 0;
    for (var p in items) {
      total += (p['price'] ?? 0) * (widget.cart[p['id'].toString()] ?? 0);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('BAG')),
      body: items.isEmpty
          ? const Center(
              child: Text('Your bag is empty',
                  style: TextStyle(color: Colors.black45)))
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 28),
                    itemBuilder: (context, index) {
                      final p = items[index];
                      final id = p['id'].toString();
                      final qty = widget.cart[id] ?? 0;
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p['name'] ?? '',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15)),
                                const SizedBox(height: 4),
                                Text('${p['price']} MMK',
                                    style: const TextStyle(
                                        color: Colors.black54, fontSize: 13)),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove, size: 18),
                                      onPressed: qty > 1
                                          ? () => setState(
                                              () => widget.cart[id] = qty - 1)
                                          : () => setState(
                                              () => widget.cart.remove(id)),
                                    ),
                                    Text('$qty'),
                                    IconButton(
                                      icon: const Icon(Icons.add, size: 18),
                                      onPressed: () => setState(
                                          () => widget.cart[id] = qty + 1),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Text('${(p['price'] ?? 0) * qty} MMK',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                      border:
                          Border(top: BorderSide(color: Color(0xFFEEEEEE)))),
                  child: Column(
                    children: [
                      Text('TOTAL  $total MMK',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('PAYMENT'),
                                content: const Text(
                                    'KBZPay / WavePay နဲ့ ငွေပေးချေပါမည်။\n(Merchant API နောက်မှ ချိတ်ဆက်မည်)'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('CANCEL')),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Order placed successfully')));
                                    },
                                    child: const Text('CONFIRM'),
                                  ),
                                ],
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              shape: const RoundedRectangleBorder()),
                          child: const Text('CHECKOUT'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
