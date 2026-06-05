import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'add_payment_screen.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  List payments = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchPayments();
  }

  Future<void> fetchPayments() async {
    try {
      final data = await ApiService.getPayments();

      print(data);

      setState(() {
        payments = data;
        loading = false;
      });
    } catch (e) {
      print(e);

      setState(() {
        loading = false;
      });
    }
  }

  Future<void> deletePayment(int id) async {
    final result = await ApiService.deletePayment(id);

    if (result['success'] == true) {
      fetchPayments();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fb),

      appBar: AppBar(
        backgroundColor: const Color(0xff0f172a),

        foregroundColor: Colors.white,

        title: const Text('Aidatlar'),

        actions: [
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,

                MaterialPageRoute(builder: (_) => const AddPaymentScreen()),
              );

              if (result == true) {
                fetchPayments();
              }
            },

            icon: const Icon(Icons.add),
          ),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),

              itemCount: payments.length,

              itemBuilder: (context, index) {
                final payment = payments[index];

                final bool paid = payment['paid'] ?? false;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),

                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(22),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),

                        blurRadius: 20,

                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: [
                          Container(
                            width: 58,
                            height: 58,

                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),

                              gradient: LinearGradient(
                                colors: paid
                                    ? [
                                        const Color(0xff16a34a),
                                        const Color(0xff22c55e),
                                      ]
                                    : [
                                        const Color(0xffdc2626),
                                        const Color(0xffef4444),
                                      ],
                              ),
                            ),

                            child: Icon(
                              paid
                                  ? Icons.check_circle
                                  : Icons.account_balance_wallet_rounded,

                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  '${payment['amount']} ₺',

                                  style: const TextStyle(
                                    fontSize: 20,

                                    fontWeight: FontWeight.bold,

                                    color: Color(0xff0f172a),
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  '${payment['block_name']} - ${payment['apartment_number']} Nolu Daire',

                                  style: const TextStyle(
                                    color: Color(0xff64748b),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),

                            decoration: BoxDecoration(
                              color: paid
                                  ? const Color(0xffdcfce7)
                                  : const Color(0xffffedd5),

                              borderRadius: BorderRadius.circular(30),
                            ),

                            child: Text(
                              paid ? 'Ödendi' : 'Bekliyor',

                              style: TextStyle(
                                color: paid
                                    ? const Color(0xff166534)
                                    : const Color(0xffc2410c),

                                fontWeight: FontWeight.bold,

                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          IconButton(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,

                                MaterialPageRoute(
                                  builder: (_) =>
                                      AddPaymentScreen(payment: payment),
                                ),
                              );

                              if (result == true) {
                                fetchPayments();
                              }
                            },

                            icon: const Icon(
                              Icons.edit,
                              color: Color(0xff2563eb),
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              deletePayment(payment['id']);
                            },

                            icon: const Icon(
                              Icons.delete,
                              color: Color(0xffdc2626),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
