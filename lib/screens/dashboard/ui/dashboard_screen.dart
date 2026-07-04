import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_app/screens/dashboard/model/banner_model.dart';
import 'package:flutter_app/screens/dashboard/notifier/dashboard_notifier.dart';
import 'package:flutter_app/screens/dashboard/ui/anniversary.dart';
import 'package:flutter_app/screens/dashboard/ui/birthday_screen.dart';
import 'package:flutter_app/screens/matrimoney/ui/matrimony_screen.dart';
import 'package:flutter_app/screens/news/notifier/news_notifier.dart';
import 'package:flutter_app/screens/news/ui/news_screen.dart';
import 'package:flutter_app/screens/profile/model/profile_model.dart';
import 'package:flutter_app/screens/profile/notifier/profile_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../config/theme.dart' show AppTheme;
import '../../members/ui/members_screen.dart';
import '../../commitie/ui/committee_screen.dart';
import '../../events/ui/events_screen.dart';
import '../../galllery/ui/gallery_screen.dart';
import '../../helpline/ui/helpline_screen.dart';
import '../../business/ui/business_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> with TickerProviderStateMixin {
  late AnimationController _badgeAnimController;
  late AnimationController _entryAnimController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _badgeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _entryAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entryAnimController,
      curve: Curves.easeIn,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryAnimController,
      curve: Curves.easeOutCubic,
    ));
    _entryAnimController.forward();
    Future.microtask(() {
      ref.read(dashboardNotifierProvider.notifier).loadBirthdays();
      ref.read(dashboardNotifierProvider.notifier).loadBanner();
      ref.read(newsNotifierProvider.notifier).loadNews();
      ref.read(dashboardNotifierProvider.notifier).loadAnniversaries();
      ref.read(dashboardNotifierProvider.notifier).loadNotification();
      ref.read(dashboardNotifierProvider.notifier).loadSocialLinks();
      ref.read(dashboardNotifierProvider.notifier).loadDashboardCounters();
      ref.read(profileNotifierProvider.notifier).loadProfile();
    });
  }

  @override
  void dispose() {
    _badgeAnimController.dispose();
    _entryAnimController.dispose();
    super.dispose();
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: Color(0xFF7E8B9B),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardNotifierProvider);
    final newsState = ref.watch(newsNotifierProvider);
    final profileState = ref.watch(profileNotifierProvider);
    final unreadCount = state.notification.where((n) => n.isRead == false).length;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FC),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (profileState.profile != null) {
                          _showProfileDetails(context, profileState.profile!);
                        }
                      },
                      child: CircleAvatar(
                        radius: 24,
                        backgroundImage: (profileState.profile?.image != null && profileState.profile!.image!.isNotEmpty)
                            ? NetworkImage(profileState.profile!.image!)
                            : null,
                        child: (profileState.profile?.image == null || profileState.profile!.image!.isEmpty)
                            ? const Icon(Icons.person, size: 24)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (profileState.profile != null) {
                            _showProfileDetails(context, profileState.profile!);
                          }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              (profileState.profile?.labelName != null && profileState.profile!.labelName!.isNotEmpty)
                                  ? profileState.profile!.labelName!
                                  : (profileState.profile?.name ?? 'User'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Stack(
                        children: [
                          const Icon(
                            Icons.notifications_none_outlined,
                            color: Colors.black87,
                            size: 28,
                          ),
                          if (unreadCount > 0)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: AnimatedBuilder(
                                animation: _badgeAnimController,
                                builder: (context, child) => Transform.scale(
                                  scale: 1.0 + (_badgeAnimController.value * 0.25),
                                  child: child,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints:
                                      const BoxConstraints(minWidth: 16, minHeight: 16),
                                  child: Text(
                                    unreadCount.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      onPressed: () {
                        _showNotifications(context);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Section Header
               if(newsState.newsList.isNotEmpty) const Text(
                'Latest News',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4A3B3B),
                ),
              ),
              if(newsState.newsList.isNotEmpty) const SizedBox(height: 12),

              // Running News Ticker
              const RunningNewsTicker(),
              const SizedBox(height: 16),

              // Banner Slider
              const PromotionalBanner(),

              const SizedBox(height: 20),

              _buildSectionHeader("TODAY'S HIGHLIGHTS"),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  MenuButton(
                    index: 4,
                    icon: Icons.cake_rounded,
                    label: 'Today\'s\nBirthdays',
                    badgeCount: 0,
                    isHighlight: true,
                    subtitle: '${state.todayBirthdayCount} celebrating today',
                    textColor: const Color(0xFF2C3E50),
                    iconColor: const Color(0xFFFF6B81),
                    gradientColors: const [
                      Color(0xFFFFE5E9),
                      Color(0xFFFFC0CB),
                    ],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BirthdayScreen(),
                        ),
                      );
                    },
                  ),
                  MenuButton(
                    index: 5,
                    icon: Icons.favorite_rounded,
                    label: 'Today\'s\nAnniversaries',
                    badgeCount: 0,
                    isHighlight: true,
                    subtitle: '${state.todayAnniversaryCount} celebrating today',
                    textColor: const Color(0xFF2C3E50),
                    iconColor: const Color(0xFF3498DB),
                    gradientColors: const [
                      Color(0xFFE3F2FD),
                      Color(0xFFBBDEFB),
                    ],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AnniversaryScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              
              _buildSectionHeader("COMMUNITY HUB"),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  MenuButton(
                    index: 0,
                    icon: Icons.groups_rounded,
                    label: 'Find a Member',
                    badgeCount: state.dashboardCounters?.newCustomerCount ?? 0,
                    gradientColors: const [
                      Color(0xFF1E88E5),
                      Color(0xFF4FC3F7),
                    ],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MembersScreen(),
                        ),
                      );
                    },
                  ),
                  MenuButton(
                    index: 1,
                    icon: Icons.photo_library_rounded,
                    label: 'Gallery',
                    badgeCount: state.dashboardCounters?.newGalleryCount ?? 0,
                    gradientColors: const [
                      Color(0xFFF9601E),
                      Color(0xFFFF9E2F),
                    ],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GalleryScreen(),
                        ),
                      );
                    },
                  ),
                  MenuButton(
                    index: 6,
                    icon: Icons.person,
                    label: 'Matrimoney',
                    gradientColors: const [
                      Color(0xFF0D9B7F),
                      Color(0xFF44C3A5),
                    ],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MatrimoneyScreen(),
                        ),
                      );
                    },
                  ),
                  MenuButton(
                    index: 3,
                    icon: Icons.calendar_month_rounded,
                    label: 'Events',
                    badgeCount: state.dashboardCounters?.newEventCount ?? 0,
                    gradientColors: const [
                      Color(0xFF4CAF50),
                      Color(0xFF81C784),
                    ],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EventsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),

              _buildSectionHeader("ASSOCIATION SUPPORT"),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  MenuButton(
                    index: 2,
                    icon: Icons.people_alt_rounded,
                    label: 'Committee\nMembers',
                    badgeCount: state.dashboardCounters?.newCommitteeCount ?? 0,
                    gradientColors: const [
                      Color(0xFFD81B60),
                      Color(0xFFFF5B94),
                    ],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CommitteeScreen(),
                        ),
                      );
                    },
                  ),
                  MenuButton(
                    index: 7,
                    icon: Icons.business_rounded,
                    label: 'Business\nDirectory',
                    gradientColors: const [
                      Color(0xFF7F00FF),
                      Color(0xFFE100FF),
                    ],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BusinessScreen(),
                        ),
                      );
                    },
                  ),
                  MenuButton(
                    index: 8,
                    icon: Icons.support_agent_rounded,
                    label: 'HelpLine',
                    gradientColors: const [
                      Color(0xFF00ACC1),
                      Color(0xFF4DD0E1),
                    ],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HelplineScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 30),
              
              // Social Media Icons Row
              if (state.socialLinks != null &&
                  (state.socialLinks!.facebookLink != null ||
                   state.socialLinks!.whatsappLink != null ||
                   state.socialLinks!.instagramLink != null ||
                   state.socialLinks!.linkedinLink != null ||
                   state.socialLinks!.emailLink != null ||
                   state.socialLinks!.twitterLink != null ||
                   state.socialLinks!.youtubeLink != null)) ...[
                const Center(
                  child: Text(
                    'Connect with us',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Wrap(
                    spacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      if (state.socialLinks!.facebookLink != null && state.socialLinks!.facebookLink!.isNotEmpty)
                        _buildSocialIcon(
                          icon: const FaIcon(FontAwesomeIcons.facebook, color: Color(0xFF1877F2), size: 24),
                          color: const Color(0xFF1877F2),
                          onTap: () => _launchURL(state.socialLinks!.facebookLink!),
                        ),
                      if (state.socialLinks!.whatsappLink != null && state.socialLinks!.whatsappLink!.isNotEmpty)
                        _buildSocialIcon(
                          icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Color(0xFF25D366), size: 24),
                          color: const Color(0xFF25D366),
                          onTap: () {
                            String waLink = state.socialLinks!.whatsappLink!;
                            if (!waLink.startsWith('http')) {
                              if (waLink.length == 10 && !waLink.startsWith('+')) waLink = '91$waLink';
                              waLink = 'https://wa.me/$waLink';
                            }
                            _launchURL(waLink);
                          },
                        ),
                      if (state.socialLinks!.instagramLink != null && state.socialLinks!.instagramLink!.isNotEmpty)
                        _buildSocialIcon(
                          icon: const FaIcon(FontAwesomeIcons.instagram, color: Color(0xFFE4405F), size: 24),
                          color: const Color(0xFFE4405F),
                          onTap: () => _launchURL(state.socialLinks!.instagramLink!),
                        ),
                      if (state.socialLinks!.linkedinLink != null && state.socialLinks!.linkedinLink!.isNotEmpty)
                        _buildSocialIcon(
                          icon: const FaIcon(FontAwesomeIcons.linkedin, color: Color(0xFF0A66C2), size: 24),
                          color: const Color(0xFF0A66C2),
                          onTap: () => _launchURL(state.socialLinks!.linkedinLink!),
                        ),
                      if (state.socialLinks!.twitterLink != null && state.socialLinks!.twitterLink!.isNotEmpty)
                        _buildSocialIcon(
                          icon: const FaIcon(FontAwesomeIcons.xTwitter, color: Colors.black, size: 24),
                          color: Colors.black,
                          onTap: () => _launchURL(state.socialLinks!.twitterLink!),
                        ),
                      if (state.socialLinks!.emailLink != null && state.socialLinks!.emailLink!.isNotEmpty)
                        _buildSocialIcon(
                          icon: const Icon(Icons.email, color: Color(0xFFD44638), size: 24),
                          color: const Color(0xFFD44638),
                          onTap: () => _launchURL('mailto:${state.socialLinks!.emailLink!}'),
                        ),
                      if (state.socialLinks!.youtubeLink != null && state.socialLinks!.youtubeLink!.isNotEmpty)
                        _buildSocialIcon(
                          icon: const FaIcon(FontAwesomeIcons.youtube, color: Color(0xFFFF0000), size: 24),
                          color: const Color(0xFFFF0000),
                          onTap: () => _launchURL(state.socialLinks!.youtubeLink!),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ],
          ),
        ),
      ),
      ),
      ),
    ));
  }

  Widget _buildProfileField(String label, String? value) {
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value.trim(),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileDetails(BuildContext context, Profile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Profile Details',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: (profile.backgroundImage != null && profile.backgroundImage!.isNotEmpty) ? 200 : 80,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      if (profile.backgroundImage != null && profile.backgroundImage!.isNotEmpty)
                        Container(
                          height: 160,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: NetworkImage(profile.backgroundImage!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      Positioned(
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 36,
                            backgroundImage: (profile.image != null && profile.image!.isNotEmpty)
                                ? NetworkImage(profile.image!)
                                : null,
                            child: (profile.image == null || profile.image!.isEmpty)
                                ? const Icon(Icons.person, size: 36)
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildProfileField('Name', profile.name),
                        _buildProfileField('Label Name', profile.labelName),
                        _buildProfileField('Mobile', profile.mobile),
                        _buildProfileField('Email', profile.email),
                        _buildProfileField('Father Name', profile.fatherName),
                        _buildProfileField('Gotra', profile.gotra),
                        _buildProfileField('District', profile.district),
                        _buildProfileField('City', profile.city),
                        _buildProfileField('Area', profile.area),
                        _buildProfileField('Pincode', profile.pincode),
                        _buildProfileField('State', profile.state),
                        _buildProfileField('DNO', profile.dno),
                        _buildProfileField('Street/Road', profile.streetRoad),
                        _buildProfileField('Address 2', profile.address2),
                        _buildProfileField('WhatsApp', profile.whatsapp),
                        _buildProfileField('Age', profile.age),
                        _buildProfileField('Gender', profile.gender),
                        _buildProfileField('Education', profile.education),
                        _buildProfileField('Occupation', profile.occupation),
                        _buildProfileField('Blood Group', profile.bloodGroup),
                        _buildProfileField('Hobbies', profile.hobbies),
                        _buildProfileField('Native Place', profile.nativePlace),
                        _buildProfileField('Business Type', profile.businessType),
                        _buildProfileField('Business Name', profile.businessName),
                        _buildProfileField('Product/Service', profile.productService),
                        _buildProfileField('Office Address', profile.officeAddress),
                        _buildProfileField('Firm Name', profile.msFirmName),
                        if (profile.village != null) _buildProfileField('Village', profile.village!.name),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri uri = Uri(scheme: 'tel', path: phoneNumber);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  void _showNotifications(BuildContext context) {
    final state = ref.watch(dashboardNotifierProvider);
    final unreadCount = state.notification
        .where((n) => n.isRead == false)
        .length;


    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.only(top: 16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4DA6FF), Color(0xFF1E90FF)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.notifications, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Notifications',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (unreadCount > 0)
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(dashboardNotifierProvider.notifier)
                              .loadNotificationPost();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('All notifications marked as read'),
                              backgroundColor: Color(0xFF1E90FF),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Mark all read',
                          style: TextStyle(fontSize: 12, color: Color(0xFF1E90FF)),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(),
              Flexible(
                child: state.isSaving && state.notification.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : state.notification.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.notifications_none,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No notifications',
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),

                          ],
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: state.notification.length,
                        itemBuilder: (context, index) {
                          final notification = state.notification[index];
                          return InkWell(
                            onTap: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Opening: ${notification.title}'),
                                  backgroundColor: const Color(0xFF1E90FF),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            child: GestureDetector(
                              onTap: () async {
                                Navigator.pop(context);
      
                                if(notification.type == "event" ||notification.type == "event_added") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const EventsScreen(),
                                    ),
                                  );
                                }else if(notification.type == "news" ||notification.type == "news_added") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const NewsScreen(),
                                    ),
                                  );
                                }
                                else if(notification.type == "gallery_added"  ||notification.type == "gallery") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const GalleryScreen(),
                                    ),
                                  );
                                }
                                await ref.read(dashboardNotifierProvider.notifier).loadSingleNotificationPost(notification.id.toString());
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border(
                                    bottom: BorderSide(color: Colors.grey[200]!),
                                  ),
                                ),
                                child: ListTile(
                                  leading: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: notification.type == "event" || notification.type == "event_added"
                                          ? const Color(0xFF4CAF50)
                                          : notification.type == "gallery" || notification.type == "gallery_added"
                                          ? const Color(0xFF2196F3)
                                          : notification.type == "news" || notification.type == "news_added"
                                          ? const Color(0xFF4CAF50)
                                          : notification.type == "anniversary" || notification.type == "anniversary_added"
                                          ? const Color(0xFFE91E63)
                                          : notification.type == "birthday"|| notification.type == "birthday_added"
                                          ? const Color(0xFF9C27B0)
                                          : null,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      notification.type == "event" || notification.type == "event_added"
                                          ? Icons.event
                                          : notification.type == "gallery" || notification.type == "gallery_added"
                                          ? Icons.photo_library
                                          : notification.type == "news" || notification.type == "news_added"
                                          ? Icons.newspaper
                                          : notification.type == "anniversary" || notification.type == "anniversary_added"
                                          ? Icons.favorite
                                          : notification.type == "birthday" || notification.type == "birthday_added"
                                          ? Icons.celebration
                                          : null,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          notification.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.normal,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text(
                                        notification.message.toString(),
                                        style: const TextStyle(fontSize: 12),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        notification.createdAt.toString(),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  isThreeLine: true,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialIcon({required Widget icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: icon,
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch $url: $e');
    }
  }
}

// Custom Widget for the Gradient Menu Buttons
class MenuButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int index;
  final int badgeCount;
  final List<Color>? gradientColors;
  final Color textColor;
  final Color iconColor;
  final String? subtitle;
  final bool isHighlight;

  const MenuButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.index,
    this.badgeCount = 0,
    this.gradientColors,
    this.textColor = Colors.white,
    this.iconColor = Colors.white,
    this.subtitle,
    this.isHighlight = false,
  });

  @override
  State<MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<MenuButton> with TickerProviderStateMixin {
  late AnimationController _tapController;
  late Animation<double> _scaleAnimation;

  late AnimationController _animController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeInOut),
    );

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    int type = widget.index % 4;
    if (type == 0) {
      _animation = Tween<double>(begin: 1.0, end: 1.15).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
      );
    } else if (type == 1) {
      _animation = Tween<double>(begin: -4.0, end: 4.0).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
      );
    } else if (type == 2) {
      _animation = Tween<double>(begin: -0.15, end: 0.15).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
      );
    } else {
      _animation = Tween<double>(begin: -4.0, end: 4.0).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
      );
    }

    Future.delayed(Duration(milliseconds: widget.index * 150), () {
      if (mounted) {
        _animController.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _tapController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedIconForColor(Color color) {
    int type = widget.index % 4;
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        if (type == 0) {
          return Transform.scale(scale: _animation.value, child: child);
        } else if (type == 1) {
          return Transform.translate(offset: Offset(0, _animation.value), child: child);
        } else if (type == 2) {
          return Transform.rotate(angle: _animation.value, child: child);
        } else {
          return Transform.translate(offset: Offset(_animation.value, 0), child: child);
        }
      },
      child: Icon(widget.icon, size: 44, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHighlight = widget.isHighlight;
    final gradient = widget.gradientColors != null
        ? LinearGradient(
            colors: widget.gradientColors!,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : null;

    final shadowColor = widget.gradientColors != null && widget.gradientColors!.isNotEmpty
        ? widget.gradientColors!.first.withValues(alpha: 0.2)
        : Colors.blue.withValues(alpha: 0.2);

    return GestureDetector(
      onTapDown: (_) => _tapController.forward(),
      onTapUp: (_) {
        _tapController.reverse();
        widget.onTap();
      },
      onTapCancel: () => _tapController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: Stack(
          children: [
            Container(
              constraints: const BoxConstraints.expand(),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: gradient,
                color: gradient == null ? AppTheme.ssjsSecondaryBlue : null,
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: 10,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: isHighlight
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: widget.textColor,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        _buildAnimatedIconForColor(widget.iconColor),
                        if (widget.subtitle != null)
                          Text(
                            widget.subtitle!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: widget.textColor.withValues(alpha: 0.8),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildAnimatedIconForColor(widget.iconColor),
                        const SizedBox(height: 12),
                        Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: widget.textColor,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (widget.subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            widget.subtitle!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: widget.textColor.withValues(alpha: 0.8),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
            if (widget.badgeCount > 0)
              Positioned(
                top: 8,
                right: 8,
                child: AnimatedBuilder(
                  animation: _animController,
                  builder: (context, child) => Transform.scale(
                    scale: 1.0 + (_animController.value * 0.25),
                    child: child,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      widget.badgeCount > 99 ? '99+' : widget.badgeCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PromotionalBanner extends ConsumerStatefulWidget {
  const PromotionalBanner({super.key});

  @override
  ConsumerState<PromotionalBanner> createState() => _PromotionalBannerState();
}

class _PromotionalBannerState extends ConsumerState<PromotionalBanner> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      final state = ref.read(dashboardNotifierProvider);
      final banners = state.banners;

      if (banners.isEmpty || !_pageController.hasClients) return;

      final nextPage = (_currentPage + 1) % banners.length;

      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );

      setState(() => _currentPage = nextPage);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardNotifierProvider);
    final banners = state.banners;

    if (state.isLoading && banners.isEmpty) {
      return const Center(
        child: SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (banners.isEmpty) {
      return const SizedBox();
    }

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageController,
            itemCount: banners.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              return _buildBannerCard(banners[index]);
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (index) => Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentPage == index
                    ? const Color(0xFF1E90FF)
                    : Colors.grey[300],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBannerCard(BannerModel banner) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.grey.shade200,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(
          banner.imageUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(),
              ),
            );
          },
          errorBuilder: (_, __, ___) {
            return const Center(child: Icon(Icons.broken_image, size: 40));
          },
        ),
      ),
    );
  }
}

class RunningNewsTicker extends ConsumerStatefulWidget {
  const RunningNewsTicker({super.key});

  @override
  ConsumerState<RunningNewsTicker> createState() => _RunningNewsTickerState();
}

class _RunningNewsTickerState extends ConsumerState<RunningNewsTicker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  final List<String> _newsItems = [
    '📢 Welcome to Shree Dakshin Bharat Adtalisi Patti Porwal Jain Sangh\nश्री दक्षिण भारत अडतलिसी पट्टी पोरवाल जैन संघ',
    '🎉 Annual General Meeting on 15th December 2024',
    '🌟 New member registrations are now open',
    '📅 Upcoming Diwali celebration on 20th December',
    '💼 Business networking event next month',
    '🎊 Cultural program registrations open',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();

    _animation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: const Offset(-1.0, 0.0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(newsNotifierProvider);
    final newsText = state.newsList.map((news) => news.title).join('   •   ');

    return newsText.isEmpty
        ? SizedBox()
        : Container(
            height: 40,
            decoration: BoxDecoration(
              // Change color to transparent or a neutral color to remove blue
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.grey.shade300,
              ), // Optional border for visibility
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  // Animated scrolling text
                  SlideTransition(
                    position: _animation,
                    child: Row(
                      children: [
                        _buildNewsText(newsText),
                        // _buildNewsText(newsText),
                      ],
                    ),
                  ),

                  // ✅ REMOVED: Left fade gradient Positioned widget
                  // ✅ REMOVED: Right fade gradient Positioned widget

                  // "LATEST" badge
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.ssjsSecondaryBlue,
                        // Changed to match your theme
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'LATEST',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  Widget _buildNewsText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black87, // Changed from white to black for contrast
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// Simple painter to create the geometric shape background in the banner
class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade100
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);

    // Decorative background only (simplified)
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
