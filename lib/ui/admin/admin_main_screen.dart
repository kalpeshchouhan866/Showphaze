import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/admin_home_screen.dart';
import 'package:showphaze/ui/admin/message/admin_message_screen.dart';
import 'package:showphaze/ui/admin/profile/admin_profile_screen.dart';
import 'package:showphaze/ui/admin/users/user_screen.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/custom_drawer_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:sizer/sizer.dart';

import '../../widgets/common_bottom_bar.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {

  OnboardingController onboardingController = Get.put(OnboardingController());
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const AdminHomeScreen(),
    const AdminMessageScreen(),
    const AdminProfileScreen(),
    const UsersScreen()
  ];

  void _onItemTapped(int index) {
    if (index == 3) {
      _scaffoldKey.currentState?.openDrawer();
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }


  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  int _selectedIndexs = -1;
  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
          child: Container(
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage("assets/images/ic_loginbg.png"),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.7),
                  BlendMode.darken,
                ),
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 4.h,
                ),
                Image(
                  image: const AssetImage("assets/images/ic_splash_logo.png"),
                  height: 5.h,
                ),
                SizedBox(
                  height: 4.h,
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: 3,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                        child: CustomDrawerBtn(
                          onTap: () {
                            setState(() {
                              _selectedIndexs = index;
                              Get.back();
                            });
                            if (index == 0) {
                              Get.toNamed(Routes.adminPositions);
                            } else if (index == 1) {
                              Get.toNamed(Routes.adminContractor);
                            } else if (index == 2) {
                            Get.toNamed(Routes.adminUsersScreen);
                            }
                          },
                          title: index == 0 ? "Positions" : index == 1 ? "Contractors" : "Users",
                          isSelected: _selectedIndexs == index,
                          icon: index == 0
                              ? 'assets/images/positions_icon.png'
                              : index == 1
                              ? 'assets/images/contractors_icon.png'
                              : 'assets/images/users_icon.png',
                        ),
                      );
                    },
                  ),
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child:  CustomStrokeBtn(
                        onTap: () {
                          onboardingController.logOutApi();
                          Get.find<Storage>().clearData();
                          Get.offAllNamed(Routes.loginOptionScreen);
                        },
                        title: "LOGOUT"),
                  ),
                ),
              ],
            ),
          )
      ),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage("assets/images/ic_loginbg.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),
        // child: Navigator(
        //   onGenerateRoute: (RouteSettings settings) {
        //     WidgetBuilder builder;
        //     switch (_selectedIndex) {
        //       case 0:
        //         builder = (BuildContext _) => const AdminHomeScreen();
        //         break;
        //       case 1:
        //         builder = (BuildContext _) => Container();
        //         break;
        //       case 2:
        //         builder = (BuildContext _) => Container();
        //         break;
        //       default:
        //         builder = (BuildContext _) => Container();
        //     }
        //     return MaterialPageRoute(builder: builder);
        //   },
        // ),
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    ));
  }
}




