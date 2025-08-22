import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iosapp/controllers/cart_controller.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final String orderId;
  final CartController cartController;
  final double totalAmount;
  final Map<String, String> deliveryAddress;
  final String deliveryMethod;
  final String paymentMethod;

  const OrderConfirmationScreen({
    super.key,
    required this.orderId,
    required this.cartController,
    required this.totalAmount,
    required this.deliveryAddress,
    required this.deliveryMethod,
    required this.paymentMethod,
  });

  @override
  State<OrderConfirmationScreen> createState() => _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

    _animationController.forward();

    // Clear cart after successful order
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.cartController.clearCart();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order Confirmed', style: GoogleFonts.roboto()),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 32),
            
            // Success Animation
            FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.3),
                        spreadRadius: 10,
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            Text(
              'Order Placed Successfully!',
              style: GoogleFonts.roboto(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'Thank you for your purchase. Your order has been confirmed and will be processed shortly.',
              style: GoogleFonts.roboto(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 32),
            
            // Order Details Card
            _buildOrderDetailsCard(),
            
            const SizedBox(height: 24),
            
            // Delivery Information Card
            _buildDeliveryInfoCard(),
            
            const SizedBox(height: 24),
            
            // Payment Information Card
            _buildPaymentInfoCard(),
            
            const SizedBox(height: 32),
            
            // Action Buttons
            _buildActionButtons(),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderDetailsCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.receipt_long, color: Colors.orange, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Order Details',
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Order ID', widget.orderId),
            _buildDetailRow('Order Date', _formatDate(DateTime.now())),
            _buildDetailRow('Total Amount', '\$${widget.totalAmount.toStringAsFixed(2)}'),
            _buildDetailRow('Items', '${widget.cartController.cartCount} items'),
            
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            
            Text(
              'Estimated Delivery',
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _getEstimatedDelivery(),
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_shipping, color: Colors.blue, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Delivery Information',
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Delivery Method', _getDeliveryMethodName()),
            _buildDetailRow('Recipient', widget.deliveryAddress['fullName'] ?? ''),
            _buildDetailRow('Phone', widget.deliveryAddress['phone'] ?? ''),
            
            const SizedBox(height: 12),
            Text(
              'Delivery Address:',
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.deliveryAddress['address']}\n'
              '${widget.deliveryAddress['city']}, ${widget.deliveryAddress['state']} ${widget.deliveryAddress['zipCode']}',
              style: GoogleFonts.roboto(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.payment, color: Colors.purple, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Payment Information',
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Payment Method', _getPaymentMethodName()),
            _buildDetailRow('Payment Status', 'Confirmed'),
            if (widget.paymentMethod == 'cash_on_delivery')
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.amber[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Please have \$${widget.totalAmount.toStringAsFixed(2)} ready for the delivery person.',
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          color: Colors.amber[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: GoogleFonts.roboto(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 2,
            ),
            child: Text(
              'Continue Shopping',
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            onPressed: () {
              _showOrderTrackingDialog();
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.orange,
              side: const BorderSide(color: Colors.orange),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(
              'Track Order',
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getEstimatedDelivery() {
    final now = DateTime.now();
    switch (widget.deliveryMethod) {
      case 'standard':
        return _formatDate(now.add(const Duration(days: 7)));
      case 'express':
        return _formatDate(now.add(const Duration(days: 3)));
      case 'overnight':
        return _formatDate(now.add(const Duration(days: 1)));
      case 'pickup':
        return 'Ready for pickup today';
      default:
        return _formatDate(now.add(const Duration(days: 5)));
    }
  }

  String _getDeliveryMethodName() {
    switch (widget.deliveryMethod) {
      case 'standard':
        return 'Standard Delivery (5-7 days)';
      case 'express':
        return 'Express Delivery (2-3 days)';
      case 'overnight':
        return 'Overnight Delivery';
      case 'pickup':
        return 'Store Pickup';
      default:
        return 'Standard Delivery';
    }
  }

  String _getPaymentMethodName() {
    switch (widget.paymentMethod) {
      case 'card':
        return 'Credit/Debit Card';
      case 'paypal':
        return 'PayPal';
      case 'apple_pay':
        return 'Apple Pay';
      case 'google_pay':
        return 'Google Pay';
      case 'cash_on_delivery':
        return 'Cash on Delivery';
      default:
        return 'Credit/Debit Card';
    }
  }

  void _showOrderTrackingDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Order Tracking',
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order ID: ${widget.orderId}',
                style: GoogleFonts.roboto(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildTrackingStep('Order Confirmed', true, true),
              _buildTrackingStep('Processing', true, false),
              _buildTrackingStep('Shipped', false, false),
              _buildTrackingStep('Out for Delivery', false, false),
              _buildTrackingStep('Delivered', false, false),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTrackingStep(String title, bool isCompleted, bool isCurrent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted ? Colors.green : (isCurrent ? Colors.orange : Colors.grey[300]),
            ),
            child: isCompleted
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : (isCurrent ? const Icon(Icons.radio_button_checked, size: 14, color: Colors.white) : null),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isCompleted ? Colors.green : (isCurrent ? Colors.orange : Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }
}
