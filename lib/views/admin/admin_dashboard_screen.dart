import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../controllers/order_controller.dart';
import '../../controllers/product_controller.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductController>().products;
    final orders = context.watch<OrderController>().orders;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, Admin',
            style: GoogleFonts.playfairDisplay(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage products and orders for your fashion store.',
            style: GoogleFonts.inter(color: Colors.black54),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              _StatCard(
                title: 'Products',
                value: '${products.length}',
                icon: Icons.shopping_bag_outlined,
              ),
              const SizedBox(width: 16),
              _StatCard(
                title: 'Orders',
                value: '${orders.length}',
                icon: Icons.receipt_long_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFFD2BCA8)),
            const SizedBox(height: 12),
            Text(value, style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800)),
            Text(title, style: GoogleFonts.inter(color: Colors.black54, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
