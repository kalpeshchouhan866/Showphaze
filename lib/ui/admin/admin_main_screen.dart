import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/home/admin_home_screen.dart';
import 'package:showphaze/ui/admin/message/admin_message_screen.dart';
import 'package:showphaze/ui/admin/profile/admin_profile_screen.dart';

import '../../widgets/common_bottom_bar.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _selectedIndex = 0;

  static List<Widget> _widgetOptions = <Widget>[
    const AdminHomeScreen(),
    AdminMessageScreen(),
    AdminProfileScreen(),
    Container()
  ];

  void _onItemTapped(int index) {
    if (index == 3) {
      Get.toNamed(Routes.messageSettingsScreen);
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // key: _scaffoldKey,
      // endDrawer: Drawer(
      //     child: Container(
      //       height: double.infinity,
      //       decoration: BoxDecoration(
      //         image: DecorationImage(
      //           image: const AssetImage("assets/images/ic_loginbg.png"),
      //           fit: BoxFit.cover,
      //           colorFilter: ColorFilter.mode(
      //             Colors.black.withOpacity(0.7),
      //             BlendMode.darken,
      //           ),
      //         ),
      //       ),
      //     )
      // ),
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
    );
  }
}
