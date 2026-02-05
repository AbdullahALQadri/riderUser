/// Mock data provider for offline testing.
///
/// Contains fake API responses for all non-auth endpoints.
/// Responses follow the same structure as the real API.
class MockData {
  MockData._();

  // ---------------------------------------------------------------------------
  // Vehicle Feature
  // ---------------------------------------------------------------------------

  /// GET getAllCategories
  static Map<String, dynamic> getCategories() => {
        'status': 200,
        'message': 'Categories fetched successfully',
        'data': [
          {
            'id': '1',
            'name': 'Economy',
            'description': 'Affordable rides for everyday travel',
            'image': 'https://via.placeholder.com/150/0066cc/ffffff?text=Economy',
            'base_fare': '50',
            'per_km': '12',
            'per_minute': '2',
            'minimum_fare': '80',
            'cancellation_fee': '25',
            'is_active': '1',
          },
          {
            'id': '2',
            'name': 'Comfort',
            'description': 'Comfortable rides with extra legroom',
            'image': 'https://via.placeholder.com/150/009933/ffffff?text=Comfort',
            'base_fare': '75',
            'per_km': '18',
            'per_minute': '3',
            'minimum_fare': '120',
            'cancellation_fee': '40',
            'is_active': '1',
          },
          {
            'id': '3',
            'name': 'Premium',
            'description': 'Luxury vehicles for special occasions',
            'image': 'https://via.placeholder.com/150/cc0000/ffffff?text=Premium',
            'base_fare': '120',
            'per_km': '25',
            'per_minute': '5',
            'minimum_fare': '200',
            'cancellation_fee': '75',
            'is_active': '1',
          },
          {
            'id': '4',
            'name': 'XL',
            'description': 'Spacious vehicles for groups',
            'image': 'https://via.placeholder.com/150/ff6600/ffffff?text=XL',
            'base_fare': '100',
            'per_km': '22',
            'per_minute': '4',
            'minimum_fare': '180',
            'cancellation_fee': '60',
            'is_active': '1',
          },
        ],
      };

  /// POST getItemPrices
  static Map<String, dynamic> getItemPrice({
    String? categoryId,
    String? distance,
    String? duration,
    String? couponCode,
  }) {
    final basePrice = 150.0;
    final distanceKm = double.tryParse(distance ?? '10') ?? 10;
    final durationMin = double.tryParse(duration ?? '20') ?? 20;
    final calculatedPrice = basePrice + (distanceKm * 15) + (durationMin * 2);
    final discount = couponCode != null && couponCode.isNotEmpty ? 25.0 : 0.0;
    final finalPrice = calculatedPrice - discount;

    return {
      'status': 200,
      'message': 'Price calculated successfully',
      'data': {
        'base_fare': basePrice.toStringAsFixed(2),
        'distance_fare': (distanceKm * 15).toStringAsFixed(2),
        'time_fare': (durationMin * 2).toStringAsFixed(2),
        'subtotal': calculatedPrice.toStringAsFixed(2),
        'discount': discount.toStringAsFixed(2),
        'coupon_applied': couponCode != null && couponCode.isNotEmpty,
        'coupon_code': couponCode ?? '',
        'tax': (finalPrice * 0.05).toStringAsFixed(2),
        'total': (finalPrice * 1.05).toStringAsFixed(2),
        'currency': 'PKR',
        'currency_symbol': 'Rs.',
        'estimated_time': '${durationMin.toInt()} mins',
        'estimated_distance': '${distanceKm.toStringAsFixed(1)} km',
      },
    };
  }

  /// POST bookItem
  static Map<String, dynamic> bookRide() => {
        'status': 200,
        'message': 'Ride booked successfully',
        'data': {
          'booking_id': 'BK${DateTime.now().millisecondsSinceEpoch}',
          'status': 'pending',
          'created_at': DateTime.now().toIso8601String(),
          'estimated_pickup_time': '5-8 mins',
          'driver_assignment': 'searching',
        },
      };

  /// POST updateBookingStatusByUser
  static Map<String, dynamic> updateRideStatus({
    required String bookingId,
    required String status,
  }) =>
      {
        'status': 200,
        'message': 'Booking status updated successfully',
        'data': {
          'booking_id': bookingId,
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        },
      };

  // ---------------------------------------------------------------------------
  // Profile Feature
  // ---------------------------------------------------------------------------

  /// POST editProfile
  static Map<String, dynamic> editProfile(Map<String, dynamic> data) => {
        'status': 200,
        'message': 'Profile updated successfully',
        'data': {
          'id': '12345',
          'first_name': data['first_name'] ?? 'John',
          'last_name': data['last_name'] ?? 'Doe',
          'email': data['email'] ?? 'john.doe@example.com',
          'phone': data['phone'] ?? '+923001234567',
          'profile_image': data['profile_image'] ??
              'https://via.placeholder.com/150/0066cc/ffffff?text=JD',
          'updated_at': DateTime.now().toIso8601String(),
        },
      };

  /// POST deleteAccount
  static Map<String, dynamic> deleteAccount() => {
        'status': 200,
        'message': 'Account deletion request submitted. Your account will be deleted within 24 hours.',
        'data': {
          'deletion_scheduled': true,
          'deletion_time': DateTime.now().add(const Duration(hours: 24)).toIso8601String(),
        },
      };

  /// POST uploadProfileImage
  static Map<String, dynamic> uploadProfileImage() => {
        'status': 200,
        'message': 'Profile image uploaded successfully',
        'data': {
          'image_url': 'https://via.placeholder.com/200/0066cc/ffffff?text=Profile',
          'thumbnail_url': 'https://via.placeholder.com/50/0066cc/ffffff?text=P',
          'uploaded_at': DateTime.now().toIso8601String(),
        },
      };

  /// GET StaticPage
  static Map<String, dynamic> getStaticPage(String pageId) {
    final pages = {
      '1': {
        'title': 'Terms & Conditions',
        'content': '''
<h2>Terms of Service</h2>
<p>Welcome to RideOn. By using our service, you agree to these terms.</p>
<h3>1. Service Usage</h3>
<p>Our ride-sharing platform connects passengers with drivers. We are not a transportation provider.</p>
<h3>2. User Responsibilities</h3>
<p>Users must provide accurate information and behave respectfully during rides.</p>
<h3>3. Payment</h3>
<p>All fares are calculated based on distance, time, and applicable surcharges.</p>
<h3>4. Cancellation Policy</h3>
<p>Cancellations made within 2 minutes of booking are free. Late cancellations may incur a fee.</p>
''',
      },
      '2': {
        'title': 'Privacy Policy',
        'content': '''
<h2>Privacy Policy</h2>
<p>Your privacy is important to us. This policy explains how we collect and use your data.</p>
<h3>Data Collection</h3>
<p>We collect location data, contact information, and payment details to provide our services.</p>
<h3>Data Usage</h3>
<p>Your data is used to match you with drivers, process payments, and improve our service.</p>
<h3>Data Sharing</h3>
<p>We share necessary information with drivers to complete rides. We do not sell your data.</p>
''',
      },
      '3': {
        'title': 'About Us',
        'content': '''
<h2>About RideOn</h2>
<p>RideOn is a modern ride-sharing platform committed to safe, reliable transportation.</p>
<h3>Our Mission</h3>
<p>To provide affordable, accessible transportation for everyone.</p>
<h3>Contact</h3>
<p>Email: support@rideon.app<br>Phone: +92 300 1234567</p>
''',
      },
    };

    final page = pages[pageId] ?? pages['1']!;
    return {
      'status': 200,
      'message': 'Page fetched successfully',
      'data': {
        'id': pageId,
        'title': page['title'],
        'content': page['content'],
      },
    };
  }

  /// GET getgeneralSettings
  static Map<String, dynamic> getGeneralSettings() => {
        'status': 200,
        'message': 'Settings fetched successfully',
        'data': {
          'app_name': 'RideOn',
          'app_version': '1.0.0',
          'currency': 'PKR',
          'currency_symbol': 'Rs.',
          'distance_unit': 'km',
          'support_email': 'support@rideon.app',
          'support_phone': '+92 300 1234567',
          'min_app_version': '1.0.0',
          'force_update': false,
          'maintenance_mode': false,
          'default_country': 'PK',
          'otp_length': 4,
          'otp_expiry_minutes': 5,
          'max_destinations': 3,
          'cancellation_time_limit': 120,
          'referral_bonus': '100',
          'promo_enabled': true,
        },
      };

  // ---------------------------------------------------------------------------
  // Payment Feature
  // ---------------------------------------------------------------------------

  /// POST updatePaymentStatusByUser
  static Map<String, dynamic> updatePaymentStatus({
    required String bookingId,
    required String paymentMethod,
  }) =>
      {
        'status': 200,
        'message': 'Payment method updated successfully',
        'data': {
          'booking_id': bookingId,
          'payment_method': paymentMethod,
          'payment_status': 'pending',
          'updated_at': DateTime.now().toIso8601String(),
        },
      };

  // ---------------------------------------------------------------------------
  // Review Feature
  // ---------------------------------------------------------------------------

  /// POST giveReviewByUser
  static Map<String, dynamic> submitReview({
    required String bookingId,
    required String rating,
    required String message,
  }) =>
      {
        'status': 200,
        'message': 'Thank you for your feedback!',
        'data': {
          'review_id': 'RV${DateTime.now().millisecondsSinceEpoch}',
          'booking_id': bookingId,
          'rating': rating,
          'message': message,
          'created_at': DateTime.now().toIso8601String(),
        },
      };

  // ---------------------------------------------------------------------------
  // History Feature
  // ---------------------------------------------------------------------------

  /// POST bookingRecord
  static Map<String, dynamic> getHistory({String? status}) {
    final now = DateTime.now();
    return {
      'status': 200,
      'message': 'Booking history fetched successfully',
      'data': [
        {
          'id': 'BK001',
          'booking_id': 'BK001',
          'status': 'completed',
          'pickup_address': '123 Main Street, Karachi',
          'dropoff_address': '456 Business District, Karachi',
          'pickup_lat': '24.8607',
          'pickup_lng': '67.0011',
          'dropoff_lat': '24.8700',
          'dropoff_lng': '67.0300',
          'fare': '350',
          'distance': '8.5',
          'duration': '25',
          'currency': 'PKR',
          'currency_symbol': 'Rs.',
          'payment_method': 'cash',
          'payment_status': 'paid',
          'driver_name': 'Ahmed Khan',
          'driver_phone': '+923001234567',
          'driver_image': 'https://via.placeholder.com/100/0066cc/ffffff?text=AK',
          'driver_rating': '4.8',
          'vehicle_number': 'ABC-123',
          'vehicle_model': 'Toyota Corolla',
          'vehicle_color': 'White',
          'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
          'completed_at': now.subtract(const Duration(days: 1, hours: -1)).toIso8601String(),
          'user_rating': '5',
        },
        {
          'id': 'BK002',
          'booking_id': 'BK002',
          'status': 'completed',
          'pickup_address': '789 University Road, Karachi',
          'dropoff_address': '321 Shopping Mall, Karachi',
          'pickup_lat': '24.8500',
          'pickup_lng': '67.0200',
          'dropoff_lat': '24.8800',
          'dropoff_lng': '67.0500',
          'fare': '280',
          'distance': '6.2',
          'duration': '18',
          'currency': 'PKR',
          'currency_symbol': 'Rs.',
          'payment_method': 'card',
          'payment_status': 'paid',
          'driver_name': 'Muhammad Ali',
          'driver_phone': '+923007654321',
          'driver_image': 'https://via.placeholder.com/100/009933/ffffff?text=MA',
          'driver_rating': '4.9',
          'vehicle_number': 'XYZ-789',
          'vehicle_model': 'Honda City',
          'vehicle_color': 'Silver',
          'created_at': now.subtract(const Duration(days: 3)).toIso8601String(),
          'completed_at': now.subtract(const Duration(days: 3, hours: -1)).toIso8601String(),
          'user_rating': '4',
        },
        {
          'id': 'BK003',
          'booking_id': 'BK003',
          'status': 'cancelled',
          'pickup_address': '555 Tech Park, Karachi',
          'dropoff_address': '777 Beach Avenue, Karachi',
          'pickup_lat': '24.8400',
          'pickup_lng': '67.0100',
          'dropoff_lat': '24.8900',
          'dropoff_lng': '67.0600',
          'fare': '0',
          'distance': '12.0',
          'duration': '0',
          'currency': 'PKR',
          'currency_symbol': 'Rs.',
          'payment_method': 'cash',
          'payment_status': 'cancelled',
          'driver_name': null,
          'driver_phone': null,
          'driver_image': null,
          'driver_rating': null,
          'vehicle_number': null,
          'vehicle_model': null,
          'vehicle_color': null,
          'created_at': now.subtract(const Duration(days: 5)).toIso8601String(),
          'completed_at': null,
          'cancelled_at': now.subtract(const Duration(days: 5, minutes: -5)).toIso8601String(),
          'cancellation_reason': 'User cancelled - Changed plans',
          'user_rating': null,
        },
      ],
    };
  }

  // ---------------------------------------------------------------------------
  // SOS Feature
  // ---------------------------------------------------------------------------

  /// GET sos
  static Map<String, dynamic> getSosContacts() => {
        'status': 200,
        'message': 'SOS contacts fetched successfully',
        'data': {
          'emergency_number': '15',
          'police_number': '15',
          'ambulance_number': '115',
          'fire_number': '16',
          'support_number': '+92 300 1234567',
          'contacts': [
            {
              'id': '1',
              'name': 'Police Emergency',
              'number': '15',
              'type': 'emergency',
            },
            {
              'id': '2',
              'name': 'Ambulance (Edhi)',
              'number': '115',
              'type': 'emergency',
            },
            {
              'id': '3',
              'name': 'Fire Brigade',
              'number': '16',
              'type': 'emergency',
            },
            {
              'id': '4',
              'name': 'RideOn Support',
              'number': '+923001234567',
              'type': 'support',
            },
          ],
        },
      };

  // ---------------------------------------------------------------------------
  // Generic Success/Error Responses
  // ---------------------------------------------------------------------------

  /// Generic success response
  static Map<String, dynamic> success({String? message, dynamic data}) => {
        'status': 200,
        'message': message ?? 'Operation successful',
        'data': data ?? {},
      };

  /// Generic error response
  static Map<String, dynamic> error({
    required int statusCode,
    required String message,
  }) =>
      {
        'status': statusCode,
        'message': message,
        'error': message,
        'data': null,
      };
}
