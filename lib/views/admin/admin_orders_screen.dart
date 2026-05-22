import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controllers/order_controller.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderController>().orders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Text(
            'All Orders',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: orders.isEmpty
              ? Center(
                  child: Text('No orders yet.', style: GoogleFonts.inter(color: Colors.grey)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '#${order.orderId.substring(0, 8)}',
                                style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Rs. ${order.totalPrice.toStringAsFixed(0)}',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFD2BCA8),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            DateFormat.yMMMd().add_jm().format(order.date),
                            style: GoogleFonts.inter(fontSize: 12, color: Colors.black45),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            order.deliveryDetails,
                            style: GoogleFonts.inter(fontSize: 12),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          DropdownButton<String>(
                            value: order.status,
                            isDense: true,
                            items: ['processing', 'shipped', 'delivered', 'cancelled']
                                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                .toList(),
                            onChanged: (status) {
                              if (status != null) {
                                context.read<OrderController>().updateOrderStatus(
                                      order.orderId,
                                      status,
                                    );
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
