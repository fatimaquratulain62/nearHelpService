import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Seeds Firestore with complete dummy data for all collections.
// Also creates Firebase Auth accounts so seeded users can actually log in.
class SeedService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Fixed passwords for seeded accounts
  static const _defaultPassword = 'Test@1234';
  static const _adminPassword = 'Admin@1234';

  //  SEED USERS (with Firebase Auth accounts) 

  Future<Map<String, String>> seedUsers() async {
    // Map to store email -> uid for consistent references
    final uidMap = <String, String>{};

    final users = [
      // Admin
      {
        'name': 'Admin User',
        'email': 'admin@nearhelp.com',
        'role': 'admin',
        'phone': '+1-555-0001',
        'password': _adminPassword,
      },
      // Providers
      {
        'name': "John's Plumbing",
        'email': 'john@nearhelp.com',
        'role': 'provider',
        'phone': '+1-555-0101',
        'password': _defaultPassword,
      },
      {
        'name': "Sarah's Cleaning Co.",
        'email': 'sarah@nearhelp.com',
        'role': 'provider',
        'phone': '+1-555-0102',
        'password': _defaultPassword,
      },
      {
        'name': "Mike's Electrical",
        'email': 'mike@nearhelp.com',
        'role': 'provider',
        'phone': '+1-555-0103',
        'password': _defaultPassword,
      },
      {
        'name': 'Green Thumb Gardens',
        'email': 'green@nearhelp.com',
        'role': 'provider',
        'phone': '+1-555-0104',
        'password': _defaultPassword,
      },
      {
        'name': 'TechFix Solutions',
        'email': 'tech@nearhelp.com',
        'role': 'provider',
        'phone': '+1-555-0105',
        'password': _defaultPassword,
      },
      // Customers
      {
        'name': 'Alice Johnson',
        'email': 'alice@nearhelp.com',
        'role': 'customer',
        'phone': '+1-555-0201',
        'password': _defaultPassword,
      },
      {
        'name': 'Bob Williams',
        'email': 'bob@nearhelp.com',
        'role': 'customer',
        'phone': '+1-555-0202',
        'password': _defaultPassword,
      },
      {
        'name': 'Carol Davis',
        'email': 'carol@nearhelp.com',
        'role': 'customer',
        'phone': '+1-555-0203',
        'password': _defaultPassword,
      },
    ];

    // Save current user to re-sign-in after seeding
    final originalUser = _auth.currentUser;
    final originalEmail = originalUser?.email;

    for (final u in users) {
      try {
        // Try creating the Firebase Auth account
        final credential = await _auth.createUserWithEmailAndPassword(
          email: u['email']!,
          password: u['password']!,
        );
        final uid = credential.user!.uid;
        uidMap[u['email']!] = uid;

        // Write Firestore user profile
        // All approved except TechFix (pending approval demo)
        final isApproved = u['email'] == 'tech@nearhelp.com' ? false : true;
        await _firestore.collection('users').doc(uid).set({
          'uid': uid,
          'name': u['name'],
          'email': u['email'],
          'role': u['role'],
          'phone': u['phone'],
          'photoUrl': '',
          'isApproved': isApproved,
          'createdAt': Timestamp.now(),
        });
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          // Account exists  sign in to get the UID
          try {
            final credential = await _auth.signInWithEmailAndPassword(
              email: u['email']!,
              password: u['password']!,
            );
            uidMap[u['email']!] = credential.user!.uid;
          } catch (_) {
            // If sign-in fails too, skip this user
          }
        }
      }
    }

    // Re-sign in as the original admin user
    if (originalEmail != null) {
      try {
        await _auth.signInWithEmailAndPassword(
          email: originalEmail,
          password: _adminPassword,
        );
      } catch (_) {
        // If original user was not the admin, they need to login again
      }
    }

    return uidMap;
  }

  //  SERVICES 

  Future<void> seedServices(Map<String, String> uidMap) async {
    final p1 = uidMap['john@nearhelp.com'] ?? 'provider_001';
    final p2 = uidMap['sarah@nearhelp.com'] ?? 'provider_002';
    final p3 = uidMap['mike@nearhelp.com'] ?? 'provider_003';
    final p4 = uidMap['green@nearhelp.com'] ?? 'provider_004';
    final p5 = uidMap['tech@nearhelp.com'] ?? 'provider_005';

    final services = [
      {
        'providerId': p1,
        'providerName': "John's Plumbing",
        'name': 'Emergency Plumbing Repair',
        'description': 'Fast and reliable plumbing repair for leaks, clogs, and pipe issues. Available 24/7.',
        'category': 'Plumbing',
        'price': 75.0,
        'latitude': 37.7749,
        'longitude': -122.4194,
        'imageUrl': '',
        'isAvailable': true,
        'averageRating': 4.5,
        'reviewCount': 3,
        'createdAt': Timestamp.now(),
      },
      {
        'providerId': p2,
        'providerName': "Sarah's Cleaning Co.",
        'name': 'Deep House Cleaning',
        'description': 'Thorough home cleaning including kitchen, bathrooms, bedrooms, and living areas.',
        'category': 'Cleaning',
        'price': 120.0,
        'latitude': 37.7849,
        'longitude': -122.4094,
        'imageUrl': '',
        'isAvailable': true,
        'averageRating': 4.8,
        'reviewCount': 2,
        'createdAt': Timestamp.now(),
      },
      {
        'providerId': p3,
        'providerName': "Mike's Electrical",
        'name': 'Electrical Wiring & Repair',
        'description': 'Licensed electrician for home wiring, outlet installation, panel upgrades.',
        'category': 'Electrical',
        'price': 90.0,
        'latitude': 37.7649,
        'longitude': -122.4294,
        'imageUrl': '',
        'isAvailable': true,
        'averageRating': 4.3,
        'reviewCount': 2,
        'createdAt': Timestamp.now(),
      },
      {
        'providerId': p1,
        'providerName': "John's Plumbing",
        'name': 'Bathroom Renovation',
        'description': 'Complete bathroom renovation including tiling, fixtures, vanity, and plumbing.',
        'category': 'Renovation',
        'price': 500.0,
        'latitude': 37.7749,
        'longitude': -122.4194,
        'imageUrl': '',
        'isAvailable': true,
        'averageRating': 4.7,
        'reviewCount': 1,
        'createdAt': Timestamp.now(),
      },
      {
        'providerId': p4,
        'providerName': 'Green Thumb Gardens',
        'name': 'Lawn Care & Landscaping',
        'description': 'Professional lawn mowing, hedge trimming, garden design, and seasonal maintenance.',
        'category': 'Gardening',
        'price': 60.0,
        'latitude': 37.7949,
        'longitude': -122.3994,
        'imageUrl': '',
        'isAvailable': true,
        'averageRating': 4.6,
        'reviewCount': 1,
        'createdAt': Timestamp.now(),
      },
      {
        'providerId': p5,
        'providerName': 'TechFix Solutions',
        'name': 'Computer & Phone Repair',
        'description': 'Expert repair for laptops, desktops, smartphones, and tablets. Same-day service.',
        'category': 'Tech Repair',
        'price': 50.0,
        'latitude': 37.7549,
        'longitude': -122.4394,
        'imageUrl': '',
        'isAvailable': true,
        'averageRating': 4.4,
        'reviewCount': 1,
        'createdAt': Timestamp.now(),
      },
      {
        'providerId': p2,
        'providerName': "Sarah's Cleaning Co.",
        'name': 'Office Cleaning Service',
        'description': 'Professional office cleaning including workstations, floors, restrooms.',
        'category': 'Cleaning',
        'price': 200.0,
        'latitude': 37.7849,
        'longitude': -122.4094,
        'imageUrl': '',
        'isAvailable': true,
        'averageRating': 4.9,
        'reviewCount': 1,
        'createdAt': Timestamp.now(),
      },
      {
        'providerId': p3,
        'providerName': "Mike's Electrical",
        'name': 'Interior Painting',
        'description': 'Professional interior painting for homes and offices. Premium materials, clean finish.',
        'category': 'Painting',
        'price': 300.0,
        'latitude': 37.7699,
        'longitude': -122.4244,
        'imageUrl': '',
        'isAvailable': true,
        'averageRating': 4.2,
        'reviewCount': 1,
        'createdAt': Timestamp.now(),
      },
    ];

    // Store service doc IDs for use in bookings/reviews
    final serviceIds = <String>[];
    for (final s in services) {
      final docRef = await _firestore.collection('services').add(s);
      serviceIds.add(docRef.id);
    }

    return;
  }

  //  BOOKINGS (with billing) 

  Future<void> seedBookings(Map<String, String> uidMap) async {
    final now = DateTime.now();
    final c1 = uidMap['alice@nearhelp.com'] ?? '';
    final c2 = uidMap['bob@nearhelp.com'] ?? '';
    final c3 = uidMap['carol@nearhelp.com'] ?? '';
    final p1 = uidMap['john@nearhelp.com'] ?? '';
    final p2 = uidMap['sarah@nearhelp.com'] ?? '';
    final p3 = uidMap['mike@nearhelp.com'] ?? '';
    final p4 = uidMap['green@nearhelp.com'] ?? '';
    final p5 = uidMap['tech@nearhelp.com'] ?? '';

    final bookings = [
      {
        'serviceId': 'seed_s1',
        'serviceName': 'Emergency Plumbing Repair',
        'customerId': c1,
        'customerName': 'Alice Johnson',
        'providerId': p1,
        'providerName': "John's Plumbing",
        'dateTime': Timestamp.fromDate(now.subtract(const Duration(days: 5))),
        'status': 'completed',
        'notes': 'Kitchen sink leaking badly.',
        'amount': 75.0,
        'paymentStatus': 'paid',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 6))),
      },
      {
        'serviceId': 'seed_s2',
        'serviceName': 'Deep House Cleaning',
        'customerId': c1,
        'customerName': 'Alice Johnson',
        'providerId': p2,
        'providerName': "Sarah's Cleaning Co.",
        'dateTime': Timestamp.fromDate(now.add(const Duration(days: 2))),
        'status': 'confirmed',
        'notes': '3-bedroom house, please bring extra supplies.',
        'amount': 120.0,
        'paymentStatus': 'pending',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 1))),
      },
      {
        'serviceId': 'seed_s3',
        'serviceName': 'Electrical Wiring & Repair',
        'customerId': c2,
        'customerName': 'Bob Williams',
        'providerId': p3,
        'providerName': "Mike's Electrical",
        'dateTime': Timestamp.fromDate(now.subtract(const Duration(days: 3))),
        'status': 'completed',
        'notes': 'Install 2 new outlets in the garage.',
        'amount': 90.0,
        'paymentStatus': 'paid',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 4))),
      },
      {
        'serviceId': 'seed_s5',
        'serviceName': 'Lawn Care & Landscaping',
        'customerId': c2,
        'customerName': 'Bob Williams',
        'providerId': p4,
        'providerName': 'Green Thumb Gardens',
        'dateTime': Timestamp.fromDate(now.add(const Duration(days: 5))),
        'status': 'pending',
        'notes': 'Front yard and backyard both need mowing.',
        'amount': 60.0,
        'paymentStatus': 'unpaid',
        'createdAt': Timestamp.now(),
      },
      {
        'serviceId': 'seed_s6',
        'serviceName': 'Computer & Phone Repair',
        'customerId': c3,
        'customerName': 'Carol Davis',
        'providerId': p5,
        'providerName': 'TechFix Solutions',
        'dateTime': Timestamp.fromDate(now.subtract(const Duration(days: 2))),
        'status': 'cancelled',
        'notes': 'Screen cracked on iPhone 14.',
        'amount': 50.0,
        'paymentStatus': 'refunded',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 3))),
      },
      {
        'serviceId': 'seed_s7',
        'serviceName': 'Office Cleaning Service',
        'customerId': c3,
        'customerName': 'Carol Davis',
        'providerId': p2,
        'providerName': "Sarah's Cleaning Co.",
        'dateTime': Timestamp.fromDate(now.add(const Duration(days: 7))),
        'status': 'confirmed',
        'notes': 'Small 5-person office, weekly cleaning.',
        'amount': 200.0,
        'paymentStatus': 'pending',
        'createdAt': Timestamp.now(),
      },
      {
        'serviceId': 'seed_s4',
        'serviceName': 'Bathroom Renovation',
        'customerId': c1,
        'customerName': 'Alice Johnson',
        'providerId': p1,
        'providerName': "John's Plumbing",
        'dateTime': Timestamp.fromDate(now.subtract(const Duration(days: 20))),
        'status': 'completed',
        'notes': 'Full master bathroom remodel.',
        'amount': 500.0,
        'paymentStatus': 'paid',
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 25))),
      },
      {
        'serviceId': 'seed_s8',
        'serviceName': 'Interior Painting',
        'customerId': c2,
        'customerName': 'Bob Williams',
        'providerId': p3,
        'providerName': "Mike's Electrical",
        'dateTime': Timestamp.fromDate(now.add(const Duration(days: 10))),
        'status': 'pending',
        'notes': 'Living room and 2 bedrooms.',
        'amount': 300.0,
        'paymentStatus': 'unpaid',
        'createdAt': Timestamp.now(),
      },
    ];

    for (final b in bookings) {
      await _firestore.collection('bookings').add(b);
    }
  }

  //  REVIEWS 

  Future<void> seedReviews(Map<String, String> uidMap) async {
    final now = DateTime.now();
    final c1 = uidMap['alice@nearhelp.com'] ?? '';
    final c2 = uidMap['bob@nearhelp.com'] ?? '';
    final c3 = uidMap['carol@nearhelp.com'] ?? '';

    final reviews = [
      {
        'serviceId': 'seed_s1',
        'customerId': c1,
        'customerName': 'Alice Johnson',
        'rating': 5.0,
        'comment': 'Excellent! Fixed my leaky faucet in no time. Very professional.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 5))),
      },
      {
        'serviceId': 'seed_s1',
        'customerId': c2,
        'customerName': 'Bob Williams',
        'rating': 4.0,
        'comment': 'Good work on the pipes. Arrived a bit late but did a great job.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 10))),
      },
      {
        'serviceId': 'seed_s1',
        'customerId': c3,
        'customerName': 'Carol Davis',
        'rating': 4.5,
        'comment': 'Very reliable plumber. Fixed the issue quickly.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 12))),
      },
      {
        'serviceId': 'seed_s2',
        'customerId': c1,
        'customerName': 'Alice Johnson',
        'rating': 5.0,
        'comment': 'Spotless clean! My house has never looked this good.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 7))),
      },
      {
        'serviceId': 'seed_s2',
        'customerId': c3,
        'customerName': 'Carol Davis',
        'rating': 4.5,
        'comment': 'Thorough cleaning service. Very happy with the result.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 9))),
      },
      {
        'serviceId': 'seed_s3',
        'customerId': c2,
        'customerName': 'Bob Williams',
        'rating': 4.0,
        'comment': 'Mike did a solid job wiring my garage. Will use again.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 3))),
      },
      {
        'serviceId': 'seed_s3',
        'customerId': c1,
        'customerName': 'Alice Johnson',
        'rating': 4.5,
        'comment': 'Professional electrician. Fixed wiring issues quickly.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 6))),
      },
      {
        'serviceId': 'seed_s5',
        'customerId': c1,
        'customerName': 'Alice Johnson',
        'rating': 5.0,
        'comment': 'My garden looks amazing! They really know what they are doing.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 15))),
      },
      {
        'serviceId': 'seed_s6',
        'customerId': c3,
        'customerName': 'Carol Davis',
        'rating': 3.0,
        'comment': 'Phone repaired but took longer than expected.',
        'isApproved': false,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 2))),
      },
      {
        'serviceId': 'seed_s7',
        'customerId': c1,
        'customerName': 'Alice Johnson',
        'rating': 5.0,
        'comment': 'Our office is sparkling after Sarah team visits. Best service!',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 8))),
      },
      {
        'serviceId': 'seed_s4',
        'customerId': c2,
        'customerName': 'Bob Williams',
        'rating': 4.5,
        'comment': 'Bathroom renovation turned out beautifully. Minor delay but worth it.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 20))),
      },
      {
        'serviceId': 'seed_s8',
        'customerId': c3,
        'customerName': 'Carol Davis',
        'rating': 4.0,
        'comment': 'Nice painting job. Clean work, good color advice.',
        'isApproved': true,
        'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 4))),
      },
    ];

    for (final r in reviews) {
      await _firestore.collection('reviews').add(r);
    }
  }

  //  CHATS 

  Future<void> seedChats(Map<String, String> uidMap) async {
    final now = DateTime.now();
    final c1 = uidMap['alice@nearhelp.com'] ?? '';
    final c2 = uidMap['bob@nearhelp.com'] ?? '';
    final c3 = uidMap['carol@nearhelp.com'] ?? '';
    final p1 = uidMap['john@nearhelp.com'] ?? '';
    final p2 = uidMap['sarah@nearhelp.com'] ?? '';
    final p5 = uidMap['tech@nearhelp.com'] ?? '';

    // Chat 1: Alice <-> John
    final chat1Id = '${c1}_$p1';
    await _firestore.collection('chats').doc(chat1Id).set({
      'chatId': chat1Id,
      'participants': [c1, p1],
      'participantNames': {c1: 'Alice Johnson', p1: "John's Plumbing"},
      'lastMessage': 'See you tomorrow at 10am!',
      'lastMessageTime': Timestamp.fromDate(now.subtract(const Duration(hours: 2))),
      'unreadCount': 1,
    });
    for (final msg in [
      {'senderId': c1, 'senderName': 'Alice Johnson', 'receiverId': p1, 'text': 'Hi, my kitchen sink has been leaking for 2 days. Can you help?', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 6, hours: 3))), 'isRead': true},
      {'senderId': p1, 'senderName': "John's Plumbing", 'receiverId': c1, 'text': 'Sure! I can come over tomorrow morning. Does 10am work?', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 6, hours: 2))), 'isRead': true},
      {'senderId': c1, 'senderName': 'Alice Johnson', 'receiverId': p1, 'text': 'Perfect! 10am works great.', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 6, hours: 1))), 'isRead': true},
      {'senderId': p1, 'senderName': "John's Plumbing", 'receiverId': c1, 'text': 'See you tomorrow at 10am!', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(hours: 2))), 'isRead': false},
    ]) {
      await _firestore.collection('chats').doc(chat1Id).collection('messages').add({...msg, 'chatId': chat1Id, 'imageUrl': null});
    }

    // Chat 2: Bob <-> Sarah
    final chat2Id = '${c2}_$p2';
    await _firestore.collection('chats').doc(chat2Id).set({
      'chatId': chat2Id,
      'participants': [c2, p2],
      'participantNames': {c2: 'Bob Williams', p2: "Sarah's Cleaning Co."},
      'lastMessage': 'We will bring eco-friendly products.',
      'lastMessageTime': Timestamp.fromDate(now.subtract(const Duration(hours: 5))),
      'unreadCount': 0,
    });
    for (final msg in [
      {'senderId': c2, 'senderName': 'Bob Williams', 'receiverId': p2, 'text': 'Hi Sarah, do you use eco-friendly cleaning products?', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(hours: 6))), 'isRead': true},
      {'senderId': p2, 'senderName': "Sarah's Cleaning Co.", 'receiverId': c2, 'text': 'Yes! All our products are eco-friendly.', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(hours: 5, minutes: 30))), 'isRead': true},
      {'senderId': p2, 'senderName': "Sarah's Cleaning Co.", 'receiverId': c2, 'text': 'We will bring eco-friendly products.', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(hours: 5))), 'isRead': true},
    ]) {
      await _firestore.collection('chats').doc(chat2Id).collection('messages').add({...msg, 'chatId': chat2Id, 'imageUrl': null});
    }

    // Chat 3: Carol <-> TechFix
    final chat3Id = '${c3}_$p5';
    await _firestore.collection('chats').doc(chat3Id).set({
      'chatId': chat3Id,
      'participants': [c3, p5],
      'participantNames': {c3: 'Carol Davis', p5: 'TechFix Solutions'},
      'lastMessage': 'Your phone is ready for pickup!',
      'lastMessageTime': Timestamp.fromDate(now.subtract(const Duration(days: 1))),
      'unreadCount': 2,
    });
    for (final msg in [
      {'senderId': c3, 'senderName': 'Carol Davis', 'receiverId': p5, 'text': 'My iPhone screen cracked. How much to fix?', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 3))), 'isRead': true},
      {'senderId': p5, 'senderName': 'TechFix Solutions', 'receiverId': c3, 'text': 'iPhone 14 screen replacement is \$89. Same day service.', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 2, hours: 20))), 'isRead': true},
      {'senderId': p5, 'senderName': 'TechFix Solutions', 'receiverId': c3, 'text': 'Your phone is ready for pickup!', 'timestamp': Timestamp.fromDate(now.subtract(const Duration(days: 1))), 'isRead': false},
    ]) {
      await _firestore.collection('chats').doc(chat3Id).collection('messages').add({...msg, 'chatId': chat3Id, 'imageUrl': null});
    }
  }

  //  SEED ALL 

  Future<void> seedAll() async {
    final uidMap = await seedUsers();
    await seedServices(uidMap);
    await seedBookings(uidMap);
    await seedReviews(uidMap);
    await seedChats(uidMap);
  }

  //  CLEAR ALL 

  Future<void> clearAll() async {
    final collections = ['services', 'bookings', 'reviews', 'chats', 'users'];
    for (final collection in collections) {
      final snapshot = await _firestore.collection(collection).get();
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }
}
