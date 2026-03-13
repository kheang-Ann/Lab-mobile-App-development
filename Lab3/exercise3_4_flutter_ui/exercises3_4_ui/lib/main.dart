import 'package:flutter/material.dart';
import 'Card/profileCard.dart';
import 'Card/productCart.dart';
import 'Card/dashboardCart.dart';

void main() => runApp(
  const MaterialApp(debugShowCheckedModeBanner: false, home: ProfilePage()),
);

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Profile Card'),
      backgroundColor: const Color(0xFF5C5CFF),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProductPage()),
          ),
        ),
      ],
    ),
    body: const Center(
      child: Padding(padding: EdgeInsets.all(16), child: Profile()),
    ),
  );
}

class ProductPage extends StatelessWidget {
  const ProductPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Shop'),
      backgroundColor: Colors.blueAccent,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.dashboard, color: Colors.white),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DashboardContent()),
          ),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        ProductCard(
          title: 'Mac Book Pro',
          subtitle: 'Chip M5 max, 16GB RAM',
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSTAeo-venJIrrE5Y_kMBEu3Wc3-B8CyfsfcA&s',
          price: 999.99,
          bgColor: Colors.pink[100],
        ),
        ProductCard(
          title: 'Headphones Pro',
          subtitle: 'Noise Cancelling',
          imageUrl:
              'https://sokly.sgp1.digitaloceanspaces.com/SONY/Accessories/Sony-WH-1000-XM-6-wireless-noise-cancelling-headphones/midnight-blue-1-1748500662zpatC.png',
          price: 25.99,
          bgColor: Colors.blue[100],
        ),
        ProductCard(
          title: '17 Pro Max',
          subtitle: '1TB, Silver',
          imageUrl:
              'https://angkormeas.com/wp-content/uploads/2025/09/17-Pro-Max-Silver.jpg?v=1757488930',
          price: 99.99,
          bgColor: Colors.grey[200],
        ),
      ],
    ),
  );
}
