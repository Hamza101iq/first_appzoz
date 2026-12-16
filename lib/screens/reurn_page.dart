import 'package:flutter/material.dart';

const Color pinkColor = Color(0xFFD9809A);
const Color bgColor = Color(0xFFFFF5F5);

class ReturnsPage extends StatefulWidget {
  const ReturnsPage({super.key});

  @override
  State<ReturnsPage> createState() => _ReturnsPageState();
}

class _ReturnsPageState extends State<ReturnsPage> {
  int selectedTab = 0; // 0 = Returns, 1 = Return Requests
  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  // ===== Scaffold -> ScrollView -> Column =====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildAppBar(),
              buildBreadcrumb(),
              buildTabs(),
              buildReturnsList(),
              buildPolicyContainer(),
              buildProcessContainer(),
              buildNeedHelpContainer(),
              buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ===== AppBar =====
  Widget buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.menu, size: 28),
          Image.asset(
            'assets/images/logo.png',
            height: 40,
            errorBuilder: (context, error, stack) => const Text(
              'Elara',
              style: TextStyle(
                color: pinkColor,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Row(
            children: [
              const Icon(Icons.search),
              dividerVertical(),
              const Icon(Icons.favorite),
              dividerVertical(),
              const Icon(Icons.shopping_cart),
            ],
          ),
        ],
      ),
    );
  }

  Widget dividerVertical() {
    return Container(
      width: 1,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: Colors.black54,
    );
  }

  Widget buildBreadcrumb() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text('Home / Profile / Returns'),
    );
  }

  // ===== Tabs =====
  Widget buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              tabItem('Returns', 0),
              const SizedBox(width: 24),
              tabItem('Return Requests', 1),
            ],
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  Widget tabItem(String title, int index) {
    final bool isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? Colors.black : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.black : Colors.grey,
          ),
        ),
      ),
    );
  }

  // ===== Returns list (Container + Dividers) =====
  Widget buildReturnsList() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: boxDecoration(),
      child: Column(
        children: [
          for (int i = 0; i < 4; i++) ...[
            returnCard(),
            if (i != 3) const Divider(height: 24),
          ],
        ],
      ),
    );
  }

  Widget returnCard() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black12),
          ),
          child: Image.asset(
            'assets/images/blush.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) =>
                const Icon(Icons.image, color: pinkColor),
          ),
        ),
        const SizedBox(width: 12),

        // Text
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order#ORD-10234',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              Text(
                'Blush Filter Liquid Blush',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Reason: Wrong item received',
                style: TextStyle(fontSize: 11),
              ),
              Text(
                'Requested on Jul 25, 2026',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),

        // Approved badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFD8F5E6),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'Approved',
            style: TextStyle(color: Colors.green, fontSize: 12),
          ),
        ),
      ],
    );
  }

  // ===== Policy =====
  Widget buildPolicyContainer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: boxDecoration(color: Colors.white),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_user),
              SizedBox(width: 8),
              Text(
                'Our Return Policy',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'You can request a return within 14 days of receiving your order. '
            'Items must be unused and in their original packaging.',
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Text('Read full policy', style: TextStyle(color: pinkColor)),
              SizedBox(width: 6),
              Icon(Icons.arrow_forward_ios, size: 12, color: pinkColor),
            ],
          ),
        ],
      ),
    );
  }

  // ===== Return Process =====
  Widget buildProcessContainer() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: boxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Return Process',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          processStep(
            '1',
            'Submit a Return Request',
            'Log in to your account and select the item you want to return.',
          ),
          processStep(
            '2',
            'Print the Return Label',
            "We'll send you a prepaid return label via email.",
          ),
          processStep(
            '3',
            'Ship the Item',
            'Package the item securely and drop it off at the nearest courier location.',
          ),
          processStep(
            '4',
            'Get Your Refund',
            "Once we receive and inspect the item, we'll process your refund within 5-7 days.",
          ),
        ],
      ),
    );
  }

  Widget processStep(String number, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: pinkColor,
            child: Text(
              number,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(subtitle, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== Need Help =====
  Widget buildNeedHelpContainer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: boxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.headset_mic),
              SizedBox(width: 8),
              Text('Need Help?', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            "If you have any questions about your order, we're here to help.",
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black,
                side: const BorderSide(color: Colors.black),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Contact Support'),
            ),
          ),
        ],
      ),
    );
  }

  // ===== Footer =====
  Widget buildFooter() {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.all(16),
      color: const Color(0xFFF0EDED),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Be the first one to know about new products, offers',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    hintText: 'Your Email',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(color: pinkColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text('Subscribe'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: contactItem(Icons.phone, 'PHONE SUPPORT', '0123456789'),
              ),
              Expanded(
                child: contactItem(
                  Icons.email,
                  'EMAIL SUPPORT',
                  'Elara shop23@gmail.com',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget contactItem(IconData icon, String label, String value) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Colors.white,
          child: Icon(icon, size: 16, color: Colors.grey),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===== Shared box style =====
  BoxDecoration boxDecoration({Color color = bgColor}) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.black26),
    );
  }
}
