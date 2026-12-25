import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user/constants/image_constants.dart';
import 'package:user/models/businessLayer/global.dart' as global;
import 'package:user/models/models.dart';
import 'package:user/screens/screens.dart';
import 'package:user/widgets/loader.dart';

class SplashScreen extends BaseRoute {
  SplashScreen(
      {super.analytics, super.observer, super.routeName = 'SplashScreen'});
  @override
  _SplashScreenState createState() => new _SplashScreenState();
}

class _SplashScreenState extends BaseRouteState {
  bool isLoading = true;

  GlobalKey<ScaffoldState>? _scaffoldKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xfffffff1),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.20),
            Image.asset(
              ImageConstants.SPLASH_LOGO,
              height: MediaQuery.of(context).size.height * 0.25,
            ),
            Expanded(child: SizedBox()),
            Container(
              height: MediaQuery.of(context).size.height * 0.50,
              decoration: BoxDecoration(
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: AssetImage(ImageConstants.SPLASH),
                ),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/icon.png',
                    width: 100,
                    height: 100,
                  ),
                  SizedBox(height: 20),
                  Loader(color: Color(0xff537954)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void clearSp() async {
    final sp = await SharedPreferences.getInstance();
    await sp.clear();
  }

  @override
  void initState() {
    super.initState();
    // clearSp();
    WidgetsBinding.instance.addObserver(this);

    _init();
  }

  _getAppInfo() async {
    try {
      bool isConnected = await br.checkConnectivity();
      if (isConnected) {
        await apiHelper.getAppInfo(null).then((result) async {
          if (result != null) {
            if (result.status == "1") {
              global.appInfo = result.data;
            } else {
              hideLoader();
              showSnackBar(
                  key: _scaffoldKey, snackBarMessage: '${result.message}');
            }
          }
        });
      } else {
        showNetworkErrorSnackBar(_scaffoldKey);
      }
    } catch (e) {
      print("Exception - splash_screen.dart - _getAppInfo():" + e.toString());
    }
  }

  _getAppNotice() async {
    try {
      bool isConnected = await br.checkConnectivity();
      if (isConnected) {
        await apiHelper.getAppNotice().then((result) async {
          if (result != null) {
            if (result.status == "1") {
              global.appNotice = result.data;
            }
          }
        });
      } else {
        showNetworkErrorSnackBar(_scaffoldKey);
      }
    } catch (e) {
      print("Exception - splash_screen.dart - _getAppNotice():" + e.toString());
    }
  }

  _getGoogleMapApiKey() async {
    try {
      bool isConnected = await br.checkConnectivity();
      if (isConnected) {
        await apiHelper.getGoogleMapApiKey().then((result) async {
          if (result != null) {
            if (result.status == "1") {
              global.googleMap = result.data;
            } else {
              hideLoader();
              global.googleMap = null;
            }
          }
        });
      } else {
        showNetworkErrorSnackBar(_scaffoldKey);
      }
    } catch (e) {
      print("Exception - splash_screen.dart - _getGoogleMapApiKey():" +
          e.toString());
    }
  }

  _getMapBoxApiKey() async {
    try {
      bool isConnected = await br.checkConnectivity();
      if (isConnected) {
        await apiHelper.getMapBoxApiKey().then((result) {
          if (result != null) {
            if (result.status == "1") {
              global.mapBox = result.data;

              setState(() {});
            }
          }
        });
      } else {
        showNetworkErrorSnackBar(_scaffoldKey);
      }
    } catch (e) {
      print("Exception - splash_screen.dart - _getMapBoxApiKey():" +
          e.toString());
    }
  }

  _getMapByFlag() async {
    try {
      bool isConnected = await br.checkConnectivity();
      if (isConnected) {
        await apiHelper.getMapByFlag().then((result) async {
          if (result != null) {
            if (result.status == "1") {
              global.mapby = result.data;
            } else {
              hideLoader();
              global.mapby = null;
            }
          }
        });
      } else {
        showNetworkErrorSnackBar(_scaffoldKey);
      }
    } catch (e) {
      print("Exception - splash_screen.dart - _getMapByFlag():" + e.toString());
    }
  }

  void _init() async {
    await br.getSharedPreferences();
    final List<dynamic> _ = await Future.wait([
      _getAppInfo(),
      _getMapByFlag(),
      _getGoogleMapApiKey(),
      _getMapBoxApiKey(),
      _getAppNotice(),
    ]);

    global.appDeviceId = await FirebaseMessaging.instance.getToken();

    if (global.sp?.getString('currentUser') == null) {
      PermissionStatus permissionStatus = await Permission.phone.status;
      if (!permissionStatus.isGranted) {
        permissionStatus = await Permission.phone.request();
      }
    }

    bool isConnected = await br.checkConnectivity();

    if (isConnected) {
      if (global.sp?.getString('currentUser') != null) {
        global.currentUser = CurrentUser.fromJson(
            json.decode(global.sp!.getString("currentUser")!));
        if (global.sp?.getString('lastloc') != null) {
          List<String> _tlist = global.sp!.getString('lastloc')!.split("|");
          global.lat = double.parse(_tlist[0]);
          global.lng = double.parse(_tlist[1]);
          final List<dynamic> _ = await Future.wait([
            getAddressFromLatLng(),
            getNearByStore(),
          ]);

          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => HomeScreen(
                    analytics: widget.analytics,
                    observer: widget.observer,
                  )));
        } else {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => HomeScreen(
                    analytics: widget.analytics,
                    observer: widget.observer,
                  )));
        }
      } else {
        Get.to(() => IntroScreen(
              analytics: widget.analytics,
              observer: widget.observer,
            ));
      }
    } else {
      showNetworkErrorSnackBar(_scaffoldKey);
    }
  }
}
