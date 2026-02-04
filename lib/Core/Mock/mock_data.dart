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

  /// POST bookingRecord - Returns history matching the HistoryModel structure
  static Map<String, dynamic> getHistory({String? status, int? offset, int? limit}) {
    final now = DateTime.now();
    final allBookings = _generateHistoryBookings(now);

    // Filter by status if provided
    final filteredBookings = status != null && status.isNotEmpty
        ? allBookings.where((b) => b['status'] == status).toList()
        : allBookings;

    // Apply pagination
    final startIndex = offset ?? 0;
    final endIndex = (startIndex + (limit ?? 10)).clamp(0, filteredBookings.length);
    final paginatedBookings = filteredBookings.sublist(
      startIndex.clamp(0, filteredBookings.length),
      endIndex,
    );

    return {
      'status': 200,
      'message': 'Booking history fetched successfully',
      'data': {
        'Bookings': paginatedBookings,
        'offset': startIndex,
        'limit': limit ?? 10,
      },
    };
  }

  /// Generate comprehensive history booking records
  static List<Map<String, dynamic>> _generateHistoryBookings(DateTime now) {
    return [
      // Completed ride 1 - Economy ride with cash payment
      _createHistoryBooking(
        id: 1001,
        token: 'TKN1001',
        status: 'Completed',
        rideDate: now.subtract(const Duration(hours: 5)),
        pickupLat: '24.8607',
        pickupLng: '67.0011',
        pickupAddress: 'Clifton Block 5, Karachi',
        dropoffLat: '24.8700',
        dropoffLng: '67.0300',
        dropoffAddress: 'Dolmen Mall Clifton, Karachi',
        total: '350',
        basePrice: '50',
        serviceCharge: '17.5',
        distanceKm: '8.5',
        durationMin: 25,
        paymentMethod: 'cash',
        paymentStatus: 'paid',
        driverIndex: 0, // Ahmed Khan
        itemId: '1', // Economy
        reviewRating: '5',
        review: 'Great ride, very professional driver!',
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 4, minutes: 35)),
      ),

      // Completed ride 2 - Comfort ride with card payment
      _createHistoryBooking(
        id: 1002,
        token: 'TKN1002',
        status: 'Completed',
        rideDate: now.subtract(const Duration(days: 1)),
        pickupLat: '24.8500',
        pickupLng: '67.0200',
        pickupAddress: 'Karachi University, Karachi',
        dropoffLat: '24.8800',
        dropoffLng: '67.0500',
        dropoffAddress: 'Lucky One Mall, Karachi',
        total: '520',
        basePrice: '75',
        serviceCharge: '26',
        distanceKm: '12.3',
        durationMin: 35,
        paymentMethod: 'card',
        paymentStatus: 'paid',
        driverIndex: 1, // Muhammad Ali
        itemId: '2', // Comfort
        reviewRating: '5',
        review: 'Excellent service, clean car!',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)).add(const Duration(minutes: 40)),
      ),

      // Completed ride 3 - Premium ride
      _createHistoryBooking(
        id: 1003,
        token: 'TKN1003',
        status: 'Completed',
        rideDate: now.subtract(const Duration(days: 2)),
        pickupLat: '24.8650',
        pickupLng: '67.0050',
        pickupAddress: 'Zamzama Commercial, DHA Phase 5',
        dropoffLat: '24.9200',
        dropoffLng: '67.0800',
        dropoffAddress: 'Jinnah International Airport, Karachi',
        total: '1250',
        basePrice: '120',
        serviceCharge: '62.5',
        distanceKm: '18.5',
        durationMin: 45,
        paymentMethod: 'card',
        paymentStatus: 'paid',
        driverIndex: 4, // Usman Sheikh
        itemId: '3', // Premium
        reviewRating: '4',
        review: 'Good ride to airport',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)).add(const Duration(minutes: 50)),
      ),

      // Completed ride 4 - XL ride for group
      _createHistoryBooking(
        id: 1004,
        token: 'TKN1004',
        status: 'Completed',
        rideDate: now.subtract(const Duration(days: 3)),
        pickupLat: '24.8720',
        pickupLng: '67.0380',
        pickupAddress: 'Port Grand, Karachi',
        dropoffLat: '24.8550',
        dropoffLng: '67.0150',
        dropoffAddress: 'Sea View Apartments, DHA Phase 8',
        total: '680',
        basePrice: '100',
        serviceCharge: '34',
        distanceKm: '9.8',
        durationMin: 28,
        paymentMethod: 'cash',
        paymentStatus: 'paid',
        driverIndex: 7, // Imran Abbas
        itemId: '4', // XL
        reviewRating: '5',
        review: 'Spacious car, perfect for our group!',
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 3)).add(const Duration(minutes: 32)),
      ),

      // Completed ride 5 - Short economy ride
      _createHistoryBooking(
        id: 1005,
        token: 'TKN1005',
        status: 'Completed',
        rideDate: now.subtract(const Duration(days: 4)),
        pickupLat: '24.8580',
        pickupLng: '67.0280',
        pickupAddress: 'Boat Basin, Clifton',
        dropoffLat: '24.8620',
        dropoffLng: '67.0320',
        dropoffAddress: 'Park Towers, Clifton',
        total: '150',
        basePrice: '50',
        serviceCharge: '7.5',
        distanceKm: '2.1',
        durationMin: 8,
        paymentMethod: 'cash',
        paymentStatus: 'paid',
        driverIndex: 2, // Hassan Raza
        itemId: '1',
        reviewRating: '4',
        review: 'Quick ride, no issues',
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 4)).add(const Duration(minutes: 12)),
      ),

      // Cancelled ride 1 - User cancelled before driver assigned
      _createHistoryBooking(
        id: 1006,
        token: 'TKN1006',
        status: 'Cancelled',
        rideDate: now.subtract(const Duration(days: 5)),
        pickupLat: '24.8400',
        pickupLng: '67.0100',
        pickupAddress: 'FAST University, Karachi',
        dropoffLat: '24.8900',
        dropoffLng: '67.0600',
        dropoffAddress: 'Tariq Road, Karachi',
        total: '0',
        basePrice: '50',
        serviceCharge: '0',
        distanceKm: '15.2',
        durationMin: 0,
        paymentMethod: 'cash',
        paymentStatus: 'cancelled',
        driverIndex: null,
        itemId: '1',
        reviewRating: null,
        review: null,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 5)).add(const Duration(minutes: 2)),
        cancelledBy: 'user',
        cancellationReason: 'Changed plans',
      ),

      // Completed ride 6 - Late night ride
      _createHistoryBooking(
        id: 1007,
        token: 'TKN1007',
        status: 'Completed',
        rideDate: now.subtract(const Duration(days: 6)),
        pickupLat: '24.8750',
        pickupLng: '67.0420',
        pickupAddress: 'Do Darya, DHA Phase 8',
        dropoffLat: '24.8600',
        dropoffLng: '67.0100',
        dropoffAddress: 'Seaview, DHA Phase 7',
        total: '280',
        basePrice: '50',
        serviceCharge: '14',
        distanceKm: '5.5',
        durationMin: 15,
        paymentMethod: 'cash',
        paymentStatus: 'paid',
        driverIndex: 5, // Farhan Malik
        itemId: '1',
        reviewRating: '5',
        review: 'Safe late night ride',
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(days: 6)).add(const Duration(minutes: 18)),
      ),

      // Cancelled ride 2 - Driver cancelled
      _createHistoryBooking(
        id: 1008,
        token: 'TKN1008',
        status: 'Cancelled',
        rideDate: now.subtract(const Duration(days: 7)),
        pickupLat: '24.8520',
        pickupLng: '67.0180',
        pickupAddress: 'Bahria Town Gate, Karachi',
        dropoffLat: '24.9100',
        dropoffLng: '67.0700',
        dropoffAddress: 'Malir Cantt, Karachi',
        total: '0',
        basePrice: '75',
        serviceCharge: '0',
        distanceKm: '22.5',
        durationMin: 0,
        paymentMethod: 'card',
        paymentStatus: 'refunded',
        driverIndex: 3, // Was assigned to Bilal Ahmed
        itemId: '2',
        reviewRating: null,
        review: null,
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now.subtract(const Duration(days: 7)).add(const Duration(minutes: 5)),
        cancelledBy: 'driver',
        cancellationReason: 'Driver unavailable',
      ),

      // Completed ride 7 - Morning commute
      _createHistoryBooking(
        id: 1009,
        token: 'TKN1009',
        status: 'Completed',
        rideDate: now.subtract(const Duration(days: 8)),
        pickupLat: '24.8630',
        pickupLng: '67.0250',
        pickupAddress: 'Creek Vista Apartments, DHA Phase 8',
        dropoffLat: '24.8480',
        dropoffLng: '67.0350',
        dropoffAddress: 'I.I. Chundrigar Road, Karachi',
        total: '420',
        basePrice: '50',
        serviceCharge: '21',
        distanceKm: '10.2',
        durationMin: 38,
        paymentMethod: 'cash',
        paymentStatus: 'paid',
        driverIndex: 6, // Kamran Tariq
        itemId: '1',
        reviewRating: '4',
        review: 'Good driver, traffic was heavy',
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 8)).add(const Duration(minutes: 42)),
      ),

      // Completed ride 8 - Weekend shopping trip
      _createHistoryBooking(
        id: 1010,
        token: 'TKN1010',
        status: 'Completed',
        rideDate: now.subtract(const Duration(days: 10)),
        pickupLat: '24.8680',
        pickupLng: '67.0320',
        pickupAddress: 'Emerald Tower, Clifton Block 6',
        dropoffLat: '24.8720',
        dropoffLng: '67.0480',
        dropoffAddress: 'Packages Mall, Clifton',
        total: '220',
        basePrice: '50',
        serviceCharge: '11',
        distanceKm: '4.8',
        durationMin: 14,
        paymentMethod: 'card',
        paymentStatus: 'paid',
        driverIndex: 9, // Asad Mehmood
        itemId: '1',
        reviewRating: '5',
        review: 'Perfect!',
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 10)).add(const Duration(minutes: 18)),
      ),
    ];
  }

  /// Helper to create a history booking record with proper structure
  static Map<String, dynamic> _createHistoryBooking({
    required int id,
    required String token,
    required String status,
    required DateTime rideDate,
    required String pickupLat,
    required String pickupLng,
    required String pickupAddress,
    required String dropoffLat,
    required String dropoffLng,
    required String dropoffAddress,
    required String total,
    required String basePrice,
    required String serviceCharge,
    required String distanceKm,
    required int durationMin,
    required String paymentMethod,
    required String paymentStatus,
    required int? driverIndex,
    required String itemId,
    required String? reviewRating,
    required String? review,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? cancelledBy,
    String? cancellationReason,
  }) {
    // Get driver info if assigned
    Map<String, dynamic>? driverInfo;
    if (driverIndex != null) {
      driverInfo = _getDriverInfo(driverIndex);
    }

    // Category info
    final categoryInfo = _getCategoryInfo(itemId);

    // Build firebase_json (BookingRideData)
    final firebaseJson = {
      'OTP': status == 'Completed' ? '${1000 + id % 9000}' : null,
      'adminCommission': (double.parse(total) * 0.15).toStringAsFixed(2),
      'rideId': 'ride_$id',
      'bookingId': 'BK$id',
      'selectedDriverId': driverIndex != null ? 'mock_driver_${itemId}_$driverIndex' : null,
      'rideStatusLabel': status == 'Completed' ? 'Ride Completed' : 'Ride Cancelled',
      'pickupLocation': {
        'lat': double.parse(pickupLat),
        'lng': double.parse(pickupLng),
        'pickupAddress': pickupAddress,
      },
      'dropoffLocation': {
        'lat': double.parse(dropoffLat),
        'lng': double.parse(dropoffLng),
        'dropoffAddress': dropoffAddress,
      },
      'status': status.toLowerCase(),
      'userId': 'mock_user_001',
      'customer': {
        'userName': 'Test User',
        'userPhone': '+923001234567',
        'userPhoto': 'https://randomuser.me/api/portraits/men/1.jpg',
        'userRating': '4.5',
      },
      if (driverInfo != null)
        'driver': {
          'driverName': driverInfo['driverName'],
          'driverPhone': '${driverInfo['phoneCountry']}${driverInfo['driverNumber']}',
          'driverPhoto': driverInfo['driverPhoto'],
          'driverRating': driverInfo['rating'],
        },
      'driverPayment': (double.parse(total) * 0.85).toStringAsFixed(2),
      'totalDistance': distanceKm,
      'distanceRemain': '0',
      'totalTime': '$durationMin',
      'timeRemain': '0',
      'tax': (double.parse(total) * 0.05).toStringAsFixed(2),
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'travelCharges': total,
      'vehicleDetails': {
        'itemId': itemId,
        'itemTypeName': categoryInfo['name'],
        'vehicleNumber': driverInfo?['vehicleNumber'] ?? '',
        'vehicleMake': driverInfo?['vehicleMake'] ?? '',
        'vehicleModel': driverInfo?['vehicleModel'] ?? '',
      },
      if (reviewRating != null)
        'customerFeeback': {
          'rating': reviewRating,
          'review': review ?? '',
        },
      'driverConfirmedPayment': status == 'Completed' ? 'true' : 'false',
      'riderConfirmedPayment': status == 'Completed' ? 'true' : 'false',
      'timestamp': createdAt.millisecondsSinceEpoch.toString(),
    };

    return {
      'id': id,
      'token': token,
      'itemid': itemId,
      'userid': '1',
      'host_id': driverIndex?.toString(),
      'ride_date': _formatDate(rideDate),
      'check_out': status == 'Completed' ? _formatDate(updatedAt) : null,
      'start_time': _formatTime(rideDate),
      'end_time': status == 'Completed' ? _formatTime(updatedAt) : null,
      'status': status,
      'total_night': '1',
      'per_night': basePrice,
      'book_for': 'ride',
      'base_price': basePrice,
      'firebase_json': firebaseJson,
      'cleaning_charge': '0',
      'guest_charge': '0',
      'service_charge': serviceCharge,
      'security_money': '0',
      'iva_tax': (double.parse(total) * 0.05).toStringAsFixed(2),
      'coupon_code': null,
      'coupon_discount': 0,
      'discount_price': 0,
      'total_guest': '1',
      'amount_to_pay': total,
      'total': total,
      'admin_commission': (double.parse(total) * 0.15).toStringAsFixed(2),
      'vendor_commission': (double.parse(total) * 0.85).toStringAsFixed(2),
      'vendor_commission_given': status == 'Completed' ? '1' : '0',
      'currency_code': 'PKR',
      'cancellation_reasion': cancellationReason,
      'cancelled_charge': cancelledBy != null ? '25' : '0',
      'transaction': null,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'item_img': categoryInfo['image'],
      'item_title': categoryInfo['name'],
      'item_data': null,
      'wall_amt': '0',
      'note': null,
      'rating': reviewRating,
      'module': 'ride',
      'cancelled_by': cancelledBy,
      'deductedAmount': 0,
      'refundableAmount': 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': null,
      'is_item_delivered': status == 'Completed' ? 1 : 0,
      'is_item_received': status == 'Completed' ? 1 : 0,
      'is_item_returned': 0,
      'user_name': 'Test User',
      'user_number': '3001234567',
      'user_email': 'testuser@example.com',
      'user_phone_country': '+92',
      'review_status': reviewRating != null ? 'reviewed' : 'pending',
      'review_rating': reviewRating,
      'review': review,
      'is_item_delivered_button': '0',
      'is_item_returned_button': '0',
      'pickup_location': {
        'latitude': pickupLat,
        'longitude': pickupLng,
        'address': pickupAddress,
      },
      'dropoff_location': {
        'latitude': dropoffLat,
        'longitude': dropoffLng,
        'address': dropoffAddress,
      },
      'estimated_distance_km': distanceKm,
      'estimated_duration_min': durationMin,
    };
  }

  /// Helper to get driver info by index
  static Map<String, dynamic> _getDriverInfo(int index) {
    const drivers = [
      {
        'driverName': 'Ahmed Khan',
        'driverNumber': '3001234567',
        'phoneCountry': '+92',
        'vehicleMake': 'Toyota',
        'vehicleModel': 'Corolla',
        'vehicleNumber': 'ABC-123',
        'vehicleColor': 'White',
        'rating': '4.8',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/32.jpg',
      },
      {
        'driverName': 'Muhammad Ali',
        'driverNumber': '3007654321',
        'phoneCountry': '+92',
        'vehicleMake': 'Honda',
        'vehicleModel': 'City',
        'vehicleNumber': 'XYZ-789',
        'vehicleColor': 'Silver',
        'rating': '4.9',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/45.jpg',
      },
      {
        'driverName': 'Hassan Raza',
        'driverNumber': '3009876543',
        'phoneCountry': '+92',
        'vehicleMake': 'Suzuki',
        'vehicleModel': 'Swift',
        'vehicleNumber': 'DEF-456',
        'vehicleColor': 'Red',
        'rating': '4.7',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/67.jpg',
      },
      {
        'driverName': 'Bilal Ahmed',
        'driverNumber': '3002345678',
        'phoneCountry': '+92',
        'vehicleMake': 'Toyota',
        'vehicleModel': 'Yaris',
        'vehicleNumber': 'GHI-321',
        'vehicleColor': 'Black',
        'rating': '4.6',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/22.jpg',
      },
      {
        'driverName': 'Usman Sheikh',
        'driverNumber': '3008765432',
        'phoneCountry': '+92',
        'vehicleMake': 'Honda',
        'vehicleModel': 'Civic',
        'vehicleNumber': 'JKL-654',
        'vehicleColor': 'Blue',
        'rating': '4.9',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/55.jpg',
      },
      {
        'driverName': 'Farhan Malik',
        'driverNumber': '3004567890',
        'phoneCountry': '+92',
        'vehicleMake': 'Kia',
        'vehicleModel': 'Sportage',
        'vehicleNumber': 'MNO-987',
        'vehicleColor': 'Grey',
        'rating': '4.5',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/78.jpg',
      },
      {
        'driverName': 'Kamran Tariq',
        'driverNumber': '3006543210',
        'phoneCountry': '+92',
        'vehicleMake': 'Hyundai',
        'vehicleModel': 'Tucson',
        'vehicleNumber': 'PQR-147',
        'vehicleColor': 'White',
        'rating': '4.8',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/36.jpg',
      },
      {
        'driverName': 'Imran Abbas',
        'driverNumber': '3003456789',
        'phoneCountry': '+92',
        'vehicleMake': 'Toyota',
        'vehicleModel': 'Fortuner',
        'vehicleNumber': 'STU-258',
        'vehicleColor': 'Black',
        'rating': '4.7',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/41.jpg',
      },
      {
        'driverName': 'Zain Ul Abideen',
        'driverNumber': '3005678901',
        'phoneCountry': '+92',
        'vehicleMake': 'Suzuki',
        'vehicleModel': 'Alto',
        'vehicleNumber': 'VWX-369',
        'vehicleColor': 'Yellow',
        'rating': '4.4',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/19.jpg',
      },
      {
        'driverName': 'Asad Mehmood',
        'driverNumber': '3007890123',
        'phoneCountry': '+92',
        'vehicleMake': 'Honda',
        'vehicleModel': 'BR-V',
        'vehicleNumber': 'YZA-741',
        'vehicleColor': 'Brown',
        'rating': '4.6',
        'driverPhoto': 'https://randomuser.me/api/portraits/men/62.jpg',
      },
    ];
    return Map<String, dynamic>.from(drivers[index % drivers.length]);
  }

  /// Helper to get category info
  static Map<String, dynamic> _getCategoryInfo(String itemId) {
    const categories = {
      '1': {'name': 'Economy', 'image': 'https://via.placeholder.com/150/0066cc/ffffff?text=Economy'},
      '2': {'name': 'Comfort', 'image': 'https://via.placeholder.com/150/009933/ffffff?text=Comfort'},
      '3': {'name': 'Premium', 'image': 'https://via.placeholder.com/150/cc0000/ffffff?text=Premium'},
      '4': {'name': 'XL', 'image': 'https://via.placeholder.com/150/ff6600/ffffff?text=XL'},
    };
    return Map<String, dynamic>.from(categories[itemId] ?? categories['1']!);
  }

  /// Format date as YYYY-MM-DD
  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Format time as HH:MM:SS
  static String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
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
