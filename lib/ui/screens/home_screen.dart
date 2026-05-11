import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop_app/data/tmp_data.dart';
import 'package:flutter_coffee_shop_app/ui/screens/introduction_screen.dart';
import 'package:flutter_coffee_shop_app/ui/theme/app_theme.dart';

import '../widgets/widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _profileImageUrl;
  String _userName = 'User';

  @override
  void initState() {
    super.initState();
    // Load user data (in a real app, this would come from authentication)
    _loadUserData();
  }

  void _loadUserData() {
    // Simulated user data - in production, fetch from auth service
    setState(() {
      _profileImageUrl = null; // User hasn't set a profile picture
      _userName = 'Coffee Lover';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Apptheme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 22, top: 30, right: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomAppBar(
                profileImageUrl: _profileImageUrl,
                onProfileTap: () {
                  // Navigate to profile screen or show profile options
                  _showProfileOptions();
                },
              ),
              const SizedBox(height: 25),
              Text(
                'Find the best',
                style: Apptheme.tileLarge,
              ),
              Text(
                'coffe for you',
                style: Apptheme.tileLarge,
              ),
              const SizedBox(height: 28),
              const SearchWidget(),
              const SizedBox(height: 25),
              // Chips
              SizedBox(
                height: 30,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: DataTmp.chips.length,
                  itemBuilder: (BuildContext context, int index) {
                    final coffe = DataTmp.chips[index];
                    final isActive = index == 0;
                    return Padding(
                      padding: const EdgeInsets.only(right: 27),
                      child: Column(
                        children: [
                          Text(
                            coffe,
                            style: isActive
                                ? Apptheme.chipActive
                                : Apptheme.chipInactive,
                          ),
                          const SizedBox(height: 2),
                          Icon(
                            Icons.circle,
                            color: isActive
                                ? Apptheme.iconActiveColor
                                : Colors.transparent,
                            size: 12,
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // ListView
              Expanded(
                child: ListView(
                  children: [
                    //Vertical Card
                    SizedBox(
                      height: 247,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: DataTmp.coffeeList.length,
                        itemBuilder: (BuildContext context, int index) {
                          return VerticalCardWidget(
                            coffee: DataTmp.coffeeList[index],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 25),
                    Text('Special for you', style: Apptheme.subtileLarge),
                    const SizedBox(height: 17),
                    //Horizonal Card
                    SizedBox(
                      height: 350,
                      child: ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        scrollDirection: Axis.vertical,
                        shrinkWrap: true,
                        itemCount: DataTmp.coffeeList.length,
                        itemBuilder: (BuildContext context, int index) {
                          return const HorizontalCardWidget();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomNavBar(),
    );
  }

  void _showProfileOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Apptheme.searchBacgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.person, color: Apptheme.orange1Color),
              title: Text('Profile', style: Apptheme.cardTitleSmall),
              onTap: () {
                Navigator.pop(context);
                // Navigate to profile screen
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Apptheme.orange1Color),
              title: Text('Edit Profile', style: Apptheme.cardTitleSmall),
              onTap: () {
                Navigator.pop(context);
                // Navigate to edit profile screen
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: Text('Logout', style: Apptheme.cardTitleSmall.copyWith(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class CustomAppBar extends StatelessWidget {
  final String? profileImageUrl;
  final VoidCallback? onProfileTap;

  const CustomAppBar({
    super.key,
    this.profileImageUrl,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CustomIconButton(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const IntroductionScreen(),
              ),
            );
          },
          width: 45,
          height: 45,
          child: const Icon(
            Icons.widgets,
            color: Apptheme.iconColor,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onProfileTap,
          child: CustomContainer(
            width: 45,
            height: 45,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: profileImageUrl != null
                  ? Image.network(
                      profileImageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Apptheme.searchBacgroundColor,
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Apptheme.orange1Color,
                            ),
                          ),
                        );
                      },
                    )
                  : const Icon(
                      Icons.person,
                      color: Apptheme.iconColor,
                      size: 24,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
