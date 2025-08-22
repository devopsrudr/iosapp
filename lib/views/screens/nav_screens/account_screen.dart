import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iosapp/views/screens/account/profile_screen.dart';
import 'package:iosapp/views/screens/account/order_history_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.orange[100],
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'John Doe',
                          style: GoogleFonts.roboto(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'john.doe@example.com',
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ProfileScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                          child: Text(
                            'Edit Profile',
                            style: GoogleFonts.roboto(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Menu Options
            _buildMenuSection('Orders', [
              _buildMenuItem(Icons.shopping_bag_outlined, 'Your Orders', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const OrderHistoryScreen(),
                  ),
                );
              }),
              _buildMenuItem(Icons.local_shipping_outlined, 'Track Orders', () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Order tracking coming soon!')),
                );
              }),
              _buildMenuItem(Icons.receipt_outlined, 'Order History', () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const OrderHistoryScreen(),
                  ),
                );
              }),
            ]),

            const SizedBox(height: 16),

            _buildMenuSection('Account Settings', [
              _buildMenuItem(Icons.location_on_outlined, 'Manage Addresses', () {}),
              _buildMenuItem(Icons.payment_outlined, 'Payment Methods', () {}),
              _buildMenuItem(Icons.notifications_outlined, 'Notifications', () {}),
              _buildMenuItem(Icons.security_outlined, 'Security Settings', () {}),
            ]),

            const SizedBox(height: 16),

            _buildMenuSection('Support', [
              _buildMenuItem(Icons.help_outline, 'Help & Support', () {}),
              _buildMenuItem(Icons.info_outline, 'About Us', () {}),
              _buildMenuItem(Icons.privacy_tip_outlined, 'Privacy Policy', () {}),
              _buildMenuItem(Icons.description_outlined, 'Terms of Service', () {}),
            ]),

            const SizedBox(height: 16),

            _buildMenuSection('Others', [
              _buildMenuItem(Icons.star_outline, 'Rate Our App', () {}),
              _buildMenuItem(Icons.share_outlined, 'Share App', () {}),
              _buildMenuItem(Icons.logout, 'Logout', () {}, isDestructive: true),
            ]),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(String title, List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
          ...items,
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : Colors.grey[600],
        size: 24,
      ),
      title: Text(
        title,
        style: GoogleFonts.roboto(
          fontSize: 16,
          color: isDestructive ? Colors.red : Colors.black,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: Colors.grey[400],
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
